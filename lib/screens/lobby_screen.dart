import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/progress_service.dart';
import 'board_screen.dart';
import 'leaderboard_screen.dart';
import 'my_matches_list.dart';
import 'solo_screen.dart';
import '../widgets/spider_mascot.dart';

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
            final theme = Theme.of(context);
            return AlertDialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Color(0xFFE3EAF3)),
              ),
              title: const Text(
                'Choose avatar',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF131C26),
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
                          ? theme.colorScheme.primary
                          : const Color(0xFF717782),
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
      backgroundColor: const Color(0xFFF4F8FE),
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
              side: const BorderSide(color: Color(0xFFE3EAF3)),
            ),
            constraints: const BoxConstraints(minWidth: 170),
            onSelected: (value) {
              if (value == 'avatar') {
                _showAvatarDialog(context, _currentAvatar);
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
                      color: Color(0xFF131C26),
                    ),
                    SizedBox(width: 12),
                    Text(
                      'Choose avatar',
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
                      color: Color(0xFFBA1A1A),
                    ),
                    SizedBox(width: 12),
                    Text(
                      'Log out',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFBA1A1A),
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
          final xp = (p['xp'] as num? ?? 0).toInt();
          final wins = (p['wins'] as num? ?? 0).toInt();
          final losses = (p['losses'] as num? ?? 0).toInt();
          final duelPoints = (p['duelPoints'] as num? ?? 0).toInt();
          final soloPoints = (p['soloPoints'] as num? ?? 0).toInt();
          final level = 1 + xp ~/ 100;
          final avatar =
              (p['avatar'] as num? ?? 0).toInt().clamp(0, avatarIcons.length - 1);
          _currentAvatar = avatar;
          final badges = List<String>.from(p['badges'] as List? ?? const <String>[]);

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Center(child: SpiderMascot(size: 110)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE3EAF3)),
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
                          color: theme.colorScheme.primary.withValues(alpha: 0.4),
                          width: 3,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 36,
                        backgroundColor: const Color(0xFFDCEBFB),
                        child: Icon(avatarIcons[avatar], size: 36, color: theme.colorScheme.primary),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${p['name']}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF131C26),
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
                            color: const Color(0xFFDCEBFB),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Level $level',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          '$xp XP',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: const Color(0xFF5B6470),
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
                        backgroundColor: const Color(0xFFE3EAF3),
                        valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildStatCard(context, 'Wins', '$wins', Icons.emoji_events)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildStatCard(context, 'Losses', '$losses', Icons.close)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(context, 'Solo points',
                              '$soloPoints', Icons.person),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildStatCard(context, 'Match points',
                              '$duelPoints', Icons.sports_esports),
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
                  color: const Color(0xFF131C26),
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
                  color: const Color(0xFF131C26),
                ),
              ),
              const SizedBox(height: 12),
              const MyMatchesList(),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const SoloScreen()),
                ),
                child: const Text('Solo practice'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const BoardScreen()),
                ),
                child: const Text('Challenge board'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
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

  Widget _buildStatCard(BuildContext context, String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F8FE),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3EAF3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFDCEBFB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Color(0xFF5B6470), fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF131C26)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementChip(BuildContext context, String label, bool unlocked) {
    return Chip(
      backgroundColor: unlocked ? const Color(0xFFDCEBFB) : const Color(0xFFE3EAF3),
      side: BorderSide(
        color: unlocked ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.3) : const Color(0xFFC1C7D2),
        width: 1,
      ),
      avatar: Icon(
        unlocked ? Icons.emoji_events : Icons.lock_outline,
        size: 18,
        color: unlocked ? Theme.of(context).colorScheme.primary : const Color(0xFF717782),
      ),
      label: Text(
        label,
        style: TextStyle(
          color: unlocked ? const Color(0xFF131C26) : const Color(0xFF717782),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
