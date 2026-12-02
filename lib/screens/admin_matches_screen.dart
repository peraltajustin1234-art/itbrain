import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/admin_service.dart';
import '../theme/app_colors.dart';
import '../widgets/mascot_empty_state.dart';
import 'admin_widgets.dart';

/// Active matches, with a button to end one that is stuck.
class AdminMatchesScreen extends StatefulWidget {
  const AdminMatchesScreen({super.key});

  @override
  State<AdminMatchesScreen> createState() => _AdminMatchesScreenState();
}

class _AdminMatchesScreenState extends State<AdminMatchesScreen> {
  final Stream<QuerySnapshot<Map<String, dynamic>>> _stream = FirebaseFirestore
      .instance
      .collection('matches')
      .where('status', isEqualTo: 'active')
      .limit(50)
      .snapshots();

  Future<void> _forceEnd(String matchId) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('End this match?'),
        content: const Text('It ends as a tie. No rewards are given.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('End match'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await AdminService.forceEndMatch(matchId);
      messenger.showSnackBar(const SnackBar(content: Text('Match ended')));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not end the match.')),
      );
    }
  }

  Widget _card(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    final names = Map<String, dynamic>.from(m['names'] as Map? ?? const {});
    final players = List<String>.from(m['players'] as List? ?? const []);
    final title = players.map((p) => '${names[p] ?? 'Player'}').join('  vs  ');
    final turn = (m['turn'] as num? ?? 0).toInt();
    final total = (m['totalTurns'] as num? ?? 6).toInt();
    final updated = (m['updatedAt'] as Timestamp?)?.toDate();
    final idle = updated != null && DateTime.now().difference(updated).inHours >= 1;
    final whose = '${names[m['currentTurn']] ?? '?'}';
    final phase = m['phase'] == 'answer' ? 'answering' : 'choosing a question';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: adminCardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
                  ),
                ),
                if (idle) const AdminTag(text: 'IDLE', color: AppColors.amber),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${m['category'] ?? ''}  •  Turn ${turn + 1} of $total',
              style: const TextStyle(fontSize: 13, color: AppColors.gray),
            ),
            const SizedBox(height: 2),
            Text(
              '$whose is $phase  •  updated ${timeAgo(updated)}',
              style: const TextStyle(fontSize: 13, color: AppColors.gray),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton(
                onPressed: () => _forceEnd(d.id),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.coral,
                  side: const BorderSide(color: AppColors.coral),
                ),
                child: const Text('Force end'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Matches')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load matches'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs.toList();
          if (docs.isEmpty) {
            return const MascotEmptyState(
              title: 'No active matches',
              message: 'Nothing to manage right now.',
              mascotSize: 110,
            );
          }
          final now = DateTime.now().millisecondsSinceEpoch;
          int ms(QueryDocumentSnapshot<Map<String, dynamic>> d) =>
              (d.data()['updatedAt'] as Timestamp?)?.millisecondsSinceEpoch ?? now;
          docs.sort((a, b) => ms(b).compareTo(ms(a))); // newest first
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [for (final d in docs) _card(d)],
          );
        },
      ),
    );
  }
}
