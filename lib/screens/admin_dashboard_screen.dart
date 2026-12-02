import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/admin_service.dart';
import '../theme/app_colors.dart';
import 'admin_widgets.dart';

class _Stats {
  final List<int> counts;
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> top;
  _Stats(this.counts, this.top);
}

/// Simple numbers about the app. Counts are cheap: Firestore counts them
/// without sending the documents.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late Future<_Stats> _future = _load();

  Future<_Stats> _load() async {
    final db = FirebaseFirestore.instance;
    final counts = await Future.wait<int>([
      AdminService.count(db.collection('users')),
      AdminService.count(db.collection('users').where('isAdmin', isEqualTo: true)),
      AdminService.count(db.collection('users').where('banned', isEqualTo: true)),
      AdminService.count(
          db.collection('matches').where('status', isEqualTo: 'active')),
      AdminService.count(
          db.collection('matches').where('status', isEqualTo: 'finished')),
      AdminService.count(
          db.collection('challenges').where('status', isEqualTo: 'open')),
    ]);
    final top = await db
        .collection('users')
        .orderBy('duelPoints', descending: true)
        .limit(5)
        .get();
    return _Stats(counts, top.docs);
  }

  Widget _statCard(String label, int value, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: adminCardDecoration(),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 22, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.gray,
                ),
              ),
            ),
            Text(
              '$value',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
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
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() => _future = _load()),
          ),
        ],
      ),
      body: FutureBuilder<_Stats>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load the dashboard'),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () => setState(() => _future = _load()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          final c = snapshot.data!.counts;
          final top = snapshot.data!.top
              .where((d) => ((d.data()['duelPoints'] as num?) ?? 0) > 0)
              .toList();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _statCard('Players', c[0], Icons.people_outline, AppColors.blue),
              _statCard('Admins', c[1], Icons.admin_panel_settings_outlined,
                  AppColors.lavender),
              _statCard('Banned players', c[2], Icons.block, AppColors.coral),
              _statCard('Active matches', c[3], Icons.sports_esports_outlined,
                  AppColors.mint),
              _statCard('Finished matches stored', c[4], Icons.flag_outlined,
                  AppColors.gray),
              _statCard('Open challenges', c[5], Icons.campaign_outlined,
                  AppColors.amber),
              const SizedBox(height: 14),
              const Text(
                'Top players (match points)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 10),
              if (top.isEmpty)
                const Text(
                  'No match points yet.',
                  style: TextStyle(color: AppColors.gray),
                ),
              for (var i = 0; i < top.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: adminCardDecoration(),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 28,
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.gray,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            '${top[i].data()['name'] ?? 'Player'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        Text(
                          '${((top[i].data()['duelPoints'] as num?) ?? 0).toInt()} pts',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.blue,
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
