import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Achievements are IDs stored in the player's `badges` list.
/// arrayUnion adds an ID only once, so awarding twice is harmless.
class BadgeService {
  static Future<void> award(List<String> ids) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null || ids.isEmpty) return;
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({'badges': FieldValue.arrayUnion(ids)});
    } catch (_) {
      // Offline: the badge is simply earned next time.
    }
  }
}