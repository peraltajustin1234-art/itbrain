import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../widgets/mascot_empty_state.dart';
import '../widgets/spider_mascot.dart';
import 'admin_announcement_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_matches_screen.dart';
import 'admin_users_screen.dart';
import 'admin_widgets.dart';

/// The admin hub. Only players with isAdmin == true get past the door.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Admin panel')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream:
            FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final isAdmin = snapshot.data!.data()?['isAdmin'] == true;
          if (!isAdmin) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const MascotEmptyState(
                    title: 'Access denied',
                    message: 'This area is for admins only.',
                    mood: SpiderMood.sad,
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Back'),
                  ),
                ],
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _AdminTile(
                icon: Icons.dashboard_outlined,
                color: AppColors.blue,
                title: 'Dashboard',
                subtitle: 'Counts and top players',
                page: const AdminDashboardScreen(),
              ),
              _AdminTile(
                icon: Icons.people_outline,
                color: AppColors.amber,
                title: 'Users',
                subtitle: 'Search players, ban and unban',
                page: const AdminUsersScreen(),
              ),
              _AdminTile(
                icon: Icons.sports_esports_outlined,
                color: AppColors.lavender,
                title: 'Matches',
                subtitle: 'Active matches and force end',
                page: const AdminMatchesScreen(),
              ),
              _AdminTile(
                icon: Icons.campaign_outlined,
                color: AppColors.mint,
                title: 'Announcement',
                subtitle: 'A message at the top of every lobby',
                page: const AdminAnnouncementScreen(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AdminTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Widget page;

  const _AdminTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.page,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.push<void>(
          context,
          MaterialPageRoute<void>(builder: (_) => page),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: adminCardDecoration(),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.gray,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.gray),
            ],
          ),
        ),
      ),
    );
  }
}
