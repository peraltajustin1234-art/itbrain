import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'badge_service.dart';
import 'match_service.dart';
import 'question_service.dart';

/// The challenge board: post, cancel and accept challenges.
class ChallengeService {
  static final _db = FirebaseFirestore.instance;

  static Future<void> create(String category) async {
    final me = FirebaseAuth.instance.currentUser!;
    final open = await _db
        .collection('challenges')
        .where('creatorId', isEqualTo: me.uid)
        .where('status', isEqualTo: 'open')
        .get();
    if (open.docs.length >= 3) {
      throw Exception('You already have 3 open challenges');
    }
    final profile = await _db.collection('users').doc(me.uid).get();
    await _db.collection('challenges').add({
      'creatorId': me.uid,
      'creatorName': profile.data()?['name'] ?? 'Player',
      'category': category,
      'status': 'open',
      'createdAt': FieldValue.serverTimestamp(),
    });
    await BadgeService.award(['first_challenge']);
  }

  static Future<void> cancel(String id) =>
      _db.collection('challenges').doc(id).update({'status': 'cancelled'});

  /// Accepts a challenge and returns the new match ID.
  static Future<String> accept(String challengeId) async {
    final me = FirebaseAuth.instance.currentUser!;
    final cRef = _db.collection('challenges').doc(challengeId);
    final c = (await cRef.get()).data();
    if (c == null || c['status'] != 'open') {
      throw Exception('This challenge is no longer available');
    }
    final creator = c['creatorId'] as String;
    if (creator == me.uid) {
      throw Exception('You cannot accept your own challenge');
    }
    final pool = await QuestionService.byCategory(c['category'] as String);
    final offered = MatchService.pick(pool, []);
    final myProfile = (await _db.collection('users').doc(me.uid).get()).data();
    final mRef = _db.collection('matches').doc(); // new match ID

    // One transaction: two people cannot accept the same challenge.
    await _db.runTransaction((tx) async {
      final fresh = await tx.get(cRef);
      if (fresh.data()?['status'] != 'open') {
        throw Exception('Someone else accepted this challenge first');
      }
      tx.update(cRef, {'status': 'accepted', 'matchId': mRef.id});
      tx.set(mRef, {
        'players': [creator, me.uid],
        'names': {
          creator: c['creatorName'] ?? 'Player',
          me.uid: myProfile?['name'] ?? 'Player',
        },
        'category': c['category'],
        'status': 'active',
        'turn': 0,
        'totalTurns': 6,
        'currentTurn': creator,
        'offered': offered,
        'phase': 'pick',
        'chosenId': null,
        'used': <String>[],
        'scores': {creator: 0, me.uid: 0},
        'history': <Map<String, dynamic>>[],
        'winnerId': null,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    return mRef.id;
  }
}
