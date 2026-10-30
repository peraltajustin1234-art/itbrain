import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/challenge_service.dart';
import '../services/question_service.dart';
import 'match_screen.dart';

/// The challenge board: post a challenge, or tap Fight on someone else's.
class BoardScreen extends StatelessWidget {
  const BoardScreen({super.key});

  void _say(BuildContext context, Object e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
    );
  }

  Future<void> _create(BuildContext context) async {
    final categories = await QuestionService.categories();
    if (!context.mounted) return;
    final picked = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Choose a category'),
        children: [
          for (final c in categories)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, c),
              child: Text(c),
            ),
        ],
      ),
    );
    if (picked == null) return;
    try {
      await ChallengeService.create(picked);
    } catch (e) {
      if (context.mounted) _say(context, e);
    }
  }

  Future<void> _fight(BuildContext context, String challengeId) async {
    try {
      final matchId = await ChallengeService.accept(challengeId);
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MatchScreen(matchId: matchId)),
        );
      }
    } catch (e) {
      if (context.mounted) _say(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('Challenge board')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context),
        icon: const Icon(Icons.add),
        label: const Text('Post challenge'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('challenges')
            .where('status', isEqualTo: 'open')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load challenges'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          // Sorting in Dart avoids needing a Firestore composite index.
          final now = DateTime.now().millisecondsSinceEpoch;
          int ms(QueryDocumentSnapshot<Map<String, dynamic>> d) =>
              (d.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ??
              now;
          final docs = snapshot.data!.docs.toList()
            ..sort((a, b) => ms(b).compareTo(ms(a))); // newest first
          if (docs.isEmpty) {
            return const Center(child: Text('No open challenges. Post one!'));
          }
          return ListView(
            children: [
              for (final d in docs)
                ListTile(
                  title: Text('${d.data()['category']}'),
                  subtitle: Text('by ${d.data()['creatorName']}'),
                  trailing: d.data()['creatorId'] == me
                      ? TextButton(
                          onPressed: () => ChallengeService.cancel(d.id),
                          child: const Text('Cancel'),
                        )
                      : FilledButton(
                          onPressed: () => _fight(context, d.id),
                          child: const Text('Fight'),
                        ),
                ),
            ],
          );
        },
      ),
    );
  }
}