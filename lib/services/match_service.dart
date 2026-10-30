import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/question.dart';

/// Game rules for a battle: picking questions, scoring turns, rewards, forfeit.
class MatchService {
  static final _db = FirebaseFirestore.instance;

  /// Picks 3 random question IDs, avoiding ones already used.
  static List<String> pick(List<Question> pool, List<String> used) {
    var choices = pool.where((q) => !used.contains(q.id)).toList();
    if (choices.length < 3) choices = List.of(pool);
    choices.shuffle();
    return choices.take(3).map((q) => q.id).toList();
  }

  /// What a player earns when the match ends. winner == null means a tie.
  static Map<String, dynamic> _reward(String uid, String? winner) {
    if (winner == null) {
      return {
        'xp': FieldValue.increment(30),
        'points': FieldValue.increment(25),
      };
    }
    if (winner == uid) {
      return {
        'xp': FieldValue.increment(50),
        'points': FieldValue.increment(50),
        'wins': FieldValue.increment(1),
        'badges': FieldValue.arrayUnion(['first_win']),
      };
    }
    return {
      'xp': FieldValue.increment(20),
      'points': FieldValue.increment(10),
      'losses': FieldValue.increment(1),
    };
  }

  /// Saves one finished turn and moves the match forward. It runs as a
  /// transaction and only counts if it really is this player's turn, so a
  /// double tap or a slow connection cannot score a turn twice.
  static Future<void> submitTurn({
    required String matchId,
    required int expectedTurn,
    required String questionId,
    required bool correct,
    required int points,
    required List<Question> pool,
  }) async {
    final me = FirebaseAuth.instance.currentUser!.uid;
    final ref = _db.collection('matches').doc(matchId);

    await _db.runTransaction((tx) async {
      final m = (await tx.get(ref)).data()!;
      if (m['status'] != 'active' ||
          m['currentTurn'] != me ||
          (m['turn'] as num).toInt() != expectedTurn) {
        return;
      }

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
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (nextTurn >= (m['totalTurns'] as num).toInt()) {
        // Last turn: finish the match and pay the rewards.
        final a = players[0], b = players[1];
        final sa = (scores[a] as num).toInt();
        final sb = (scores[b] as num).toInt();
        final String? winner = sa == sb ? null : (sa > sb ? a : b);
        updates['status'] = 'finished';
        updates['winnerId'] = winner;
        updates['offered'] = <String>[];
        for (final uid in players) {
          tx.update(_db.collection('users').doc(uid), _reward(uid, winner));
        }
      } else {
        updates['currentTurn'] = players.firstWhere((p) => p != me);
        updates['offered'] = pick(pool, used);
      }
      tx.update(ref, updates);
    });
  }

  /// The current player gives up. The opponent wins.
  static Future<void> forfeit(String matchId) async {
    final me = FirebaseAuth.instance.currentUser!.uid;
    final ref = _db.collection('matches').doc(matchId);
    await _db.runTransaction((tx) async {
      final m = (await tx.get(ref)).data()!;
      if (m['status'] != 'active') return;
      final winner =
          List<String>.from(m['players']).firstWhere((p) => p != me);
      tx.update(ref, {
        'status': 'finished',
        'winnerId': winner,
        'forfeitedBy': me,
        'offered': <String>[],
        'updatedAt': FieldValue.serverTimestamp(),
      });
      tx.update(_db.collection('users').doc(winner), _reward(winner, winner));
      tx.update(_db.collection('users').doc(me),
          {'losses': FieldValue.increment(1)});
    });
  }
}