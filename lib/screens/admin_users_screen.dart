import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/admin_service.dart';
import '../theme/app_colors.dart';
import '../widgets/mascot_empty_state.dart';
import 'admin_widgets.dart';
import 'lobby_screen.dart' show avatarIcons;

int _num(Object? v) => (v as num? ?? 0).toInt();

/// Search players and ban or unban them.
class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final String _me = FirebaseAuth.instance.currentUser!.uid;
  final TextEditingController _search = TextEditingController();
  String _query = '';

  final Stream<QuerySnapshot<Map<String, dynamic>>> _stream = FirebaseFirestore
      .instance
      .collection('users')
      .orderBy('name')
      .limit(200)
      .snapshots();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _toggleBan(String uid, String name, bool ban) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ban ? 'Ban $name?' : 'Unban $name?'),
        content: Text(ban
            ? 'They will not be able to use the app until you unban them.'
            : 'They will be able to use the app again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ban ? 'Ban' : 'Unban'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await AdminService.setBanned(uid, ban);
      messenger.showSnackBar(
        SnackBar(content: Text(ban ? '$name was banned' : '$name was unbanned')),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not update. Check your connection.')),
      );
    }
  }

  Widget _row(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final data = d.data();
    final name = '${data['name'] ?? 'Player'}';
    final isAdmin = data['isAdmin'] == true;
    final banned = data['banned'] == true;
    final level = 1 + _num(data['xp']) ~/ 100;
    final avatar = _num(data['avatar']).clamp(0, avatarIcons.length - 1);
    final canModerate = d.id != _me && !isAdmin;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: adminCardDecoration(
          borderColor: banned ? AppColors.coral : null,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: AppColors.pale,
              child: Icon(avatarIcons[avatar], color: AppColors.blue),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
                        ),
                      ),
                      if (isAdmin)
                        const AdminTag(text: 'ADMIN', color: AppColors.lavender),
                      if (banned)
                        const AdminTag(text: 'BANNED', color: AppColors.coral),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Lv $level  •  Solo ${_num(data['soloPoints'])}  •  '
                    'Match ${_num(data['duelPoints'])}  •  '
                    '${_num(data['wins'])}W ${_num(data['losses'])}L',
                    style: const TextStyle(fontSize: 12, color: AppColors.gray),
                  ),
                ],
              ),
            ),
            if (canModerate)
              TextButton(
                onPressed: () => _toggleBan(d.id, name, !banned),
                child: Text(
                  banned ? 'Unban' : 'Ban',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: banned ? AppColors.mint : AppColors.coral,
                  ),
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
      appBar: AppBar(title: const Text('Users')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: TextField(
              controller: _search,
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search by name',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _stream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Could not load users'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs.where((d) {
                  final name = '${d.data()['name'] ?? ''}'.toLowerCase();
                  return _query.isEmpty || name.contains(_query);
                }).toList();
                if (docs.isEmpty) {
                  return const MascotEmptyState(
                    title: 'No players found',
                    message: 'Try a different name.',
                    mascotSize: 100,
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  itemCount: docs.length,
                  itemBuilder: (context, i) => _row(docs[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
