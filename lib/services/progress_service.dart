import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saves solo-practice results. They are written on the device first and
/// sent to Firebase when possible, so offline practice never loses progress.
class ProgressService {
  static const _key = 'pending_results';

  /// Saves the result on the device, then tries to send it to Firebase.
  /// Returns true if it reached Firebase, false if it is still waiting.
  static Future<bool> saveSolo({required int xp, required int points}) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final prefs = await SharedPreferences.getInstance();
    final pending = prefs.getStringList(_key) ?? [];
    pending.add(jsonEncode({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'uid': uid,
      'xp': xp,
      'points': points,
    }));
    await prefs.setStringList(_key, pending);
    return syncPending();
  }

  /// Sends every waiting result of the logged-in player.
  /// Returns true when none are left waiting.
  static Future<bool> syncPending() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return true;
    final prefs = await SharedPreferences.getInstance();
    final pending = prefs.getStringList(_key) ?? [];
    final waiting = <String>[];
    var mineWaiting = false;
    for (final item in pending) {
      final r = jsonDecode(item) as Map<String, dynamic>;
      if (r['uid'] != user.uid) {
        waiting.add(item); // belongs to another account
        continue;
      }
      if (!await _send(r)) {
        waiting.add(item);
        mineWaiting = true;
      }
    }
    await prefs.setStringList(_key, waiting);
    return !mineWaiting;
  }

  static Future<bool> _send(Map<String, dynamic> r) async {
    final db = FirebaseFirestore.instance;
    final userRef = db.collection('users').doc(r['uid'] as String);
    final resultRef = userRef.collection('results').doc(r['id'] as String);
    try {
      await db.runTransaction((tx) async {
        final done = await tx.get(resultRef);
        if (done.exists) return; // already counted, never add twice
        tx.set(resultRef, {
          'xp': r['xp'],
          'points': r['points'],
          'at': FieldValue.serverTimestamp(),
        });
        tx.update(userRef, {
          'xp': FieldValue.increment(r['xp'] as int),
          'points': FieldValue.increment(r['points'] as int),
          'soloPoints': FieldValue.increment(r['points'] as int),
        });
      }, timeout: const Duration(seconds: 5));
      return true;
    } catch (_) {
      return false; // probably offline, try again later
    }
  }
}