import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'match_screen.dart';

/// The lobby list of your active matches, with a "Your turn!" hint.
class MyMatchesList extends StatelessWidget {
  const MyMatchesList({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('matches')
          .where('players', arrayContains: uid)
          .snapshots(),
      builder: (context, snapshot) {
        final docs = (snapshot.data?.docs ?? [])
            .where((d) => d.data()['status'] == 'active')
            .toList();
        if (docs.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('No active matches. Post or accept a challenge!'),
          );
        }
        return Column(
          children: [
            for (final d in docs)
              Card(
                child: ListTile(
                  title: Text(
                    'vs ${Map<String, dynamic>.from(d.data()['names']).entries.firstWhere((e) => e.key != uid).value}'
                    '  (${d.data()['category']})',
                  ),
                  subtitle: Text(d.data()['currentTurn'] == uid
                      ? 'Your turn!'
                      : 'Waiting for your opponent'),
                  trailing: d.data()['currentTurn'] == uid
                      ? const Icon(Icons.notifications_active)
                      : null,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => MatchScreen(matchId: d.id)),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}