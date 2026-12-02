import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/progress_service.dart';
import '../theme/app_colors.dart';
import 'board_screen.dart';
import 'leaderboard_screen.dart';
import 'my_matches_list.dart';
import 'solo_screen.dart';
import '../widgets/spider_mascot.dart';
import 'admin_screen.dart';
import 'admin_widgets.dart';


const List<IconData> avatarIcons = <IconData>[
  Icons.computer,
  Icons.memory,
  Icons.router,
  Icons.security,
  Icons.storage,
  Icons.code,
];

const Map<String, String> badgeNames = <String, String>{
  'first_solo': 'First solo',
  'perfect': 'Perfect round',
  'first_challenge': 'First challenge',
  'first_win': 'First win',
};

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  late final DocumentReference<Map<String, dynamic>> _userDoc;
  Timer? _syncTimer;
  int _currentAvatar = 0;
  bool _isAdmin = false;
  bool _hideAnnouncement = false;


  @override
  void initState() {
    super.initState();
    final uid = FirebaseAuth.instance.currentUser!.uid;
    _userDoc = FirebaseFirestore.instance.collection('users').doc(uid);
    // Send any solo results that were saved while offline.
    ProgressService.syncPending();
    _syncTimer = Timer.periodic(
      const Duration(seconds: 20),
      (_) => ProgressService.syncPending(),
    );
  }

  @override
  void dispose() {
    _syncTimer?.cancel();
    super.dispose();
  }

  void _showAvatarDialog(BuildContext context, int currentAvatar) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: _userDoc.snapshots(),
          builder: (context, snapshot) {
            final p = snapshot.data?.data();
            final selectedAvatar = (p?['avatar'] as num? ?? currentAvatar)
                .toInt()
                .clamp(0, avatarIcons.length - 1);
            return AlertDialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppColors.border),
              ),
              title: const Text(
                'Choose avatar',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              content: Wrap(
                alignment: WrapAlignment.center,
                spacing: 4,
                children: [
                  for (var i = 0; i < avatarIcons.length; i++)
                    IconButton(
                      icon: Icon(avatarIcons[i]),
                      color: i == selectedAvatar
                          ? AppColors.blue
                          : AppColors.gray,
                      onPressed: () {
                        _userDoc.update({'avatar': i});
                        Navigator.pop(dialogContext);
                      },
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('ITBrain'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            position: PopupMenuPosition.under,
            offset: const Offset(0, 8),
            elevation: 4,
            shadowColor: const Color(0x145A9FE8),
            color: Colors.white,
            surfaceTintColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: AppColors.border),
            ),
            constraints: const BoxConstraints(minWidth: 170),
            onSelected: (value) {
              if (value == 'avatar') {
                _showAvatarDialog(context, _currentAvatar);
              } else if (value == 'admin') {
                Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const AdminScreen()),
                );
              } else if (value == 'logout') {
                AuthService().signOut();
              }
            },

            itemBuilder: (context) => [
              const PopupMenuItem<String>(
                value: 'avatar',
                child: Row(
                  children: [
                    Icon(
                      Icons.face_outlined,
                      size: 20,
                      color: AppColors.navy,
                    ),
                    SizedBox(width: 12),
                    Text(
                      'Choose avatar',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.navy,
                      ),
                    ),
                  ],
                ),
              ),
              if (_isAdmin)
                const PopupMenuItem<String>(
                  value: 'admin',
                  child: Row(
                    children: [
                      Icon(
                        Icons.admin_panel_settings_outlined,
                        size: 20,
                        color: Color(0xFF131C26),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Admin panel',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF131C26),
                        ),
                      ),
                    ],
                  ),
                ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(
                      Icons.logout,
                      size: 20,
                      color: AppColors.coral,
                    ),
                    SizedBox(width: 12),
                    Text(
                      'Log out',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.coral,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: _userDoc.snapshots(),
        builder: (context, snapshot) {
          final p = snapshot.data?.data();
          if (p == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (p['banned'] == true) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SpiderMascot(size: 120, mood: SpiderMood.sad),
                    const SizedBox(height: 12),
                    const Text(
                      'Account suspended',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF131C26),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'An admin has suspended this account. Please contact the app owner.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Color(0xFF717782)),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () => AuthService().signOut(),
                      child: const Text('Log out'),
                    ),
                  ],
                ),
              ),
            );
          }
          final xp = (p['xp'] as num? ?? 0).toInt();
          final wins = (p['wins'] as num? ?? 0).toInt();
          final losses = (p['losses'] as num? ?? 0).toInt();
          final duelPoints = (p['duelPoints'] as num? ?? 0).toInt();
          final soloPoints = (p['soloPoints'] as num? ?? 0).toInt();
          final level = 1 + xp ~/ 100;
          final avatar =
              (p['avatar'] as num? ?? 0).toInt().clamp(0, avatarIcons.length - 1);
          _currentAvatar = avatar;
          _isAdmin = p['isAdmin'] == true;
          final badges = List<String>.from(p['badges'] as List? ?? const <String>[]);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('config')
                    .doc('announcement')
                    .snapshots(),
                builder: (context, snap) {
                  final a = snap.data?.data();
                  final text = '${a?['text'] ?? ''}'.trim();
                  if (a == null ||
                      a['enabled'] != true ||
                      text.isEmpty ||
                      _hideAnnouncement) {
                    return const SizedBox.shrink();
                  }
                  return AnnouncementBanner(
                    text: text,
                    onClose: () => setState(() => _hideAnnouncement = true),
                  );
                },
              ),
              const Center(child: SpiderMascot(size: 110)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.hero,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border.withValues(alpha: 0.2)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x145A9FE8),
                      blurRadius: 20,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.pale.withValues(alpha: 0.4),
                          width: 3,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 36,
                        backgroundColor: AppColors.pale,
                        child: Icon(avatarIcons[avatar], size: 36, color: AppColors.navy),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${p['name']}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.pale.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Level $level',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: AppColors.pale,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          '$xp XP',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.amber,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: (xp % 100) / 100,
                        minHeight: 8,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.mint),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildStatCard(context, 'Wins', '$wins', Icons.emoji_events, accent: AppColors.mint)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildStatCard(context, 'Losses', '$losses', Icons.close, accent: AppColors.coral)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(context, 'Solo points',
                              '$soloPoints', Icons.person, accent: AppColors.amber),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildStatCard(context, 'Match points',
                              '$duelPoints', Icons.sports_esports, accent: AppColors.lavender),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Achievements',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in badgeNames.entries)
                    _buildAchievementChip(context, e.value, badges.contains(e.key)),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Your matches',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 12),
              const MyMatchesList(),
              const SizedBox(height: 24),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const SoloScreen()),
                ),
                child: const Text('Solo practice'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.lavender, width: 1.5),
                  foregroundColor: AppColors.navy,
                ),
                onPressed: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const BoardScreen()),
                ),
                child: const Text('Challenge board'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.border, width: 1.5),
                  foregroundColor: AppColors.navy,
                ),
                onPressed: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const LeaderboardScreen()),
                ),
                icon: const Icon(Icons.leaderboard),
                label: const Text('Leaderboard'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String label, String value, IconData icon, {Color? accent}) {
    final accentColor = accent ?? AppColors.blue;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: accentColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.pale,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementChip(BuildContext context, String label, bool unlocked) {
    return Chip(
      backgroundColor: unlocked ? AppColors.mint.withValues(alpha: 0.15) : AppColors.border,
      side: BorderSide(
        color: unlocked ? AppColors.mint.withValues(alpha: 0.4) : AppColors.border,
        width: 1,
      ),
      avatar: Icon(
        unlocked ? Icons.emoji_events : Icons.lock_outline,
        size: 18,
        color: unlocked ? AppColors.mint : AppColors.gray,
      ),
      label: Text(
        label,
        style: TextStyle(
          color: unlocked ? AppColors.navy : AppColors.gray,
          fontWeight: FontWeight.w600,
          height: 1.25,
        ),
      ),
    );
  }
}
