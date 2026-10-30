import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/progress_service.dart';
import 'board_screen.dart';
import 'my_matches_list.dart';
import 'solo_screen.dart';

const avatarIcons = [
  Icons.computer,
  Icons.memory,
  Icons.router,
  Icons.security,
  Icons.storage,
  Icons.code,
];

const badgeNames = {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ITBrain'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Log out',
            onPressed: () => AuthService().signOut(),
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
          final points = (p['points'] as num? ?? 0).toInt();
          final level = 1 + xp ~/ 100;
          final avatar =
              (p['avatar'] as num? ?? 0).toInt().clamp(0, avatarIcons.length - 1);
          final badges = List<String>.from(p['badges'] ?? []);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 36,
                  child: Icon(avatarIcons[avatar], size: 36),
                ),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                children: [
                  for (var i = 0; i < avatarIcons.length; i++)
                    IconButton(
                      icon: Icon(avatarIcons[i]),
                      color: i == avatar
                          ? Theme.of(context).colorScheme.primary
                          : null,
                      onPressed: () => _userDoc.update({'avatar': i}),
                    ),
                ],
              ),
              Center(
                child: Text('${p['name']}',
                    style: Theme.of(context).textTheme.headlineSmall),
              ),
              Center(child: Text('Level $level')),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: (xp % 100) / 100),
              const SizedBox(height: 8),
              Center(child: Text('$xp XP  |  $points points')),
              Center(
                child: Text(
                    'Wins ${p['wins'] ?? 0}  |  Losses ${p['losses'] ?? 0}'),
              ),
              const SizedBox(height: 16),
              Text('Achievements',
                  style: Theme.of(context).textTheme.titleMedium),
              Wrap(
                spacing: 8,
                children: [
                  for (final e in badgeNames.entries)
                    Chip(
                      avatar: Icon(
                        badges.contains(e.key)
                            ? Icons.emoji_events
                            : Icons.lock_outline,
                        size: 18,
                      ),
                      label: Text(e.value),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Your matches',
                  style: Theme.of(context).textTheme.titleMedium),
              const MyMatchesList(),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SoloScreen()),
                ),
                child: const Text('Solo practice'),
              ),
              const SizedBox(height: 8),
              FilledButton.tonal(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const BoardScreen()),
                ),
                child: const Text('Challenge board'),
              ),
            ],
          );
        },
      ),
    );
  }
}