import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/challenge_service.dart';
import '../services/question_service.dart';
import '../theme/app_colors.dart';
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
        Navigator.push<void>(
          context,
          MaterialPageRoute<void>(builder: (_) => MatchScreen(matchId: matchId)),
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
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Challenge board')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context),
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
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
            padding: const EdgeInsets.all(20),
            children: [
              for (final d in docs)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x145A9FE8),
                          blurRadius: 20,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Builder(
                                builder: (context) {
                                  final cat = '${d.data()['category']}';
                                  final catColor = AppColors.category(cat);
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: catColor.withValues(alpha: 0.18),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      cat,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: catColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'by ${d.data()['creatorName']}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.navy,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        d.data()['creatorId'] == me
                            ? OutlinedButton(
                                onPressed: () =>
                                    ChallengeService.cancel(d.id),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.navy,
                                  minimumSize: const Size(64, 48),
                                  side: const BorderSide(
                                      color: AppColors.border, width: 1.5),
                                  shape: const StadiumBorder(),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 12),
                                ),
                                child: const Text(
                                  'Cancel',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      height: 1.25),
                                ),
                              )
                            : FilledButton(
                                onPressed: () => _fight(context, d.id),
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.navy,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(64, 48),
                                  shape: const StadiumBorder(),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 24, vertical: 12),
                                ),
                                child: const Text(
                                  'Fight',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      height: 1.25),
                                ),
                              ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}