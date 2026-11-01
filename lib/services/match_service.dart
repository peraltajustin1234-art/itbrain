import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/question.dart';
import 'period.dart';

/// Game rules for a battle. A turn has two steps:
/// 1. the picker chooses which question the opponent must answer (choose)
/// 2. the opponent answers it against the clock (submitTurn)
class MatchService {
  static final _db = FirebaseFirestore.instance;

  /// Picks 3 random question IDs, avoiding ones already used.
  static List<String> pick(List<Question> pool, List<String> used) {
    var choices = pool.where((q) => !used.contains(q.id)).toList();
    if (choices.length < 3) choices = List.of(pool);
    choices.shuffle();
    return choices.take(3).map((q) => q.id).toList();
  }

  /// Duel points a player earns when the match ends. winner == null is a tie.
  static int _duelPoints(String uid, String? winner) {
    if (winner == null) return 25;
    return winner == uid ? 50 : 10;
  }

  /// What a player earns when the match ends.
  static Map<String, dynamic> _reward(String uid, String? winner) {
    final pts = _duelPoints(uid, winner);
    if (winner == null) {
      return {
        'xp': FieldValue.increment(30),
        'points': FieldValue.increment(pts),
        'duelPoints': FieldValue.increment(pts),
      };
    }
    if (winner == uid) {
      return {
        'xp': FieldValue.increment(50),
        'points': FieldValue.increment(pts),
        'duelPoints': FieldValue.increment(pts),
        'wins': FieldValue.increment(1),
        'badges': FieldValue.arrayUnion(['first_win']),
      };
    }
    return {
      'xp': FieldValue.increment(20),
      'points': FieldValue.increment(pts),
      'duelPoints': FieldValue.increment(pts),
      'losses': FieldValue.increment(1),
    };
  }

  /// Adds duel points to this week's and this month's boards:
  /// boards/{weekKey}/players/{uid} and boards/{monthKey}/players/{uid}.
  static void _addToBoards(Transaction tx, String uid,
      Map<String, dynamic>? profile, int pts, bool won) {
    final data = {
      'name': profile?['name'] ?? 'Player',
      'avatar': profile?['avatar'] ?? 0,
      'points': FieldValue.increment(pts),
      'wins': FieldValue.increment(won ? 1 : 0),
    };
    for (final key in [weekKey(), monthKey()]) {
      final ref =
          _db.collection('boards').doc(key).collection('players').doc(uid);
      tx.set(ref, data, SetOptions(merge: true));
    }
  }

  /// Step 1: the picker chooses the question the opponent will answer.
  static Future<void> choose({
    required String matchId,
    required int expectedTurn,
    required String questionId,
  }) async {
    final me = FirebaseAuth.instance.currentUser!.uid;
    final ref = _db.collection('matches').doc(matchId);

    await _db.runTransaction((tx) async {
      final m = (await tx.get(ref)).data()!;
      if (m['status'] != 'active' ||
          m['phase'] != 'pick' ||
          m['currentTurn'] != me ||
          (m['turn'] as num).toInt() != expectedTurn ||
          !List<String>.from(m['offered']).contains(questionId)) {
        return;
      }
      final players = List<String>.from(m['players']);
      tx.update(ref, {
        'phase': 'answer',
        'chosenId': questionId,
        'currentTurn': players.firstWhere((p) => p != me), // opponent answers
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Step 2: the opponent's answer. Points go to the player who answered.
  /// It only counts if it really is this player's turn to answer, so a
  /// double tap or a slow connection cannot score a turn twice.
  static Future<void> submitTurn({
    required String matchId,
    required int expectedTurn,
    required bool correct,
    required int points,
    required List<Question> pool,
  }) async {
    final me = FirebaseAuth.instance.currentUser!.uid;
    final ref = _db.collection('matches').doc(matchId);

    await _db.runTransaction((tx) async {
      final m = (await tx.get(ref)).data()!;
      if (m['status'] != 'active' ||
          m['phase'] != 'answer' ||
          m['currentTurn'] != me ||
          (m['turn'] as num).toInt() != expectedTurn) {
        return;
      }

      final questionId = m['chosenId'] as String;
      final players = List<String>.from(m['players']);
      final scores = Map<String, dynamic>.from(m['scores']);
      scores[me] = (scores[me] as num).toInt() + points;
      final used = [...List<String>.from(m['used']), questionId];
      final history = [
        ...(m['history'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map)),
        {
          'turn': expectedTurn,
          'uid': me,
          'questionId': questionId,
          'correct': correct,
          'points': points,
        },
      ];
      final nextTurn = expectedTurn + 1;

      final updates = <String, dynamic>{
        'scores': scores,
        'history': history,
        'used': used,
        'turn': nextTurn,
        'chosenId': null,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (nextTurn >= (m['totalTurns'] as num).toInt()) {
        // Last answer: finish the match and pay the rewards.
        final a = players[0], b = players[1];
        final sa = (scores[a] as num).toInt();
        final sb = (scores[b] as num).toInt();
        final String? winner = sa == sb ? null : (sa > sb ? a : b);
        updates['status'] = 'finished';
        updates['winnerId'] = winner;
        updates['offered'] = <String>[];

        // All reads must happen before the first write in a transaction.
        final profiles = <String, Map<String, dynamic>?>{};
        for (final uid in players) {
          profiles[uid] =
              (await tx.get(_db.collection('users').doc(uid))).data();
        }
        for (final uid in players) {
          tx.update(_db.collection('users').doc(uid), _reward(uid, winner));
          _addToBoards(tx, uid, profiles[uid], _duelPoints(uid, winner),
              uid == winner);
        }
      } else {
        // Now the player who just answered picks a question for the other.
        updates['phase'] = 'pick';
        updates['currentTurn'] = me;
        updates['offered'] = pick(pool, used);
      }
      tx.update(ref, updates);
    });
  }

  /// Deletes all chat messages of a finished match.
  static Future<void> clearChat(String matchId) async {
    try {
      final snap = await _db
          .collection('matches')
          .doc(matchId)
          .collection('messages')
          .get();
      final docs = snap.docs;
      // A batch can hold at most 500 writes, so delete in chunks of 400.
      for (var i = 0; i < docs.length; i += 400) {
        final batch = _db.batch();
        for (final d in docs.skip(i).take(400)) {
          batch.delete(d.reference);
        }
        await batch.commit();
      }
    } catch (_) {
      // Not critical: the match is over either way.
    }
  }

  /// A player gives up. The opponent wins.
  static Future<void> forfeit(String matchId) async {
    final me = FirebaseAuth.instance.currentUser!.uid;
    final ref = _db.collection('matches').doc(matchId);
    await _db.runTransaction((tx) async {
      final m = (await tx.get(ref)).data()!;
      if (m['status'] != 'active') return;
      final winner =
          List<String>.from(m['players']).firstWhere((p) => p != me);
      final winnerProfile =
          (await tx.get(_db.collection('users').doc(winner))).data();
      tx.update(ref, {
        'status': 'finished',
        'winnerId': winner,
        'forfeitedBy': me,
        'offered': <String>[],
        'updatedAt': FieldValue.serverTimestamp(),
      });
      tx.update(_db.collection('users').doc(winner), _reward(winner, winner));
      _addToBoards(tx, winner, winnerProfile, _duelPoints(winner, winner), true);
      tx.update(_db.collection('users').doc(me),
          {'losses': FieldValue.increment(1)});
    });
  }
}