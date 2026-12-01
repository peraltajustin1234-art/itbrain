import 'package:cloud_firestore/cloud_firestore.dart';

/// Actions only admins use. Each one throws if it fails, so the screen that
/// calls it can show an error message.
class AdminService {
  static final _db = FirebaseFirestore.instance;

  /// Bans or unbans a player. Banned players only see a "suspended" screen.
  static Future<void> setBanned(String uid, bool banned) {
    return _db.collection('users').doc(uid).update({
      'banned': banned,
      if (banned) 'bannedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Ends a stuck match as a tie. No rewards are paid and no stats change.
  static Future<void> forceEndMatch(String matchId) async {
    final ref = _db.collection('matches').doc(matchId);
    await _db.runTransaction((tx) async {
      final m = (await tx.get(ref)).data();
      if (m == null || m['status'] != 'active') return;
      tx.update(ref, {
        'status': 'finished',
        'winnerId': null,
        'adminEnded': true,
        'offered': <String>[],
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Saves the message that shows at the top of every player's lobby.
  static Future<void> saveAnnouncement(String text, bool enabled) {
    final t = text.trim();
    if (t.length > 140) {
      throw ArgumentError('The announcement is too long');
    }
    return _db.collection('config').doc('announcement').set({
      'text': t,
      'enabled': enabled,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> clearAnnouncement() {
    return _db.collection('config').doc('announcement').set({
      'text': '',
      'enabled': false,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Counts the documents of a query without downloading them.
  static Future<int> count(Query<Map<String, dynamic>> query) async {
    final snap = await query.count().get();
    return snap.count ?? 0;
  }
}
