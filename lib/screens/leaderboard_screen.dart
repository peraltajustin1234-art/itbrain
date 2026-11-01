import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'lobby_screen.dart' show avatarIcons;

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF4F8FE),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: const Text(
            'Leaderboard',
            style: TextStyle(
              color: Color(0xFF131C26),
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          iconTheme: const IconThemeData(color: Color(0xFF131C26)),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Container(
                height: 44,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF4FF),
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(color: const Color(0xFFE3EAF3)),
                ),
                child: TabBar(
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  indicator: BoxDecoration(
                    color: const Color(0xFF131C26),
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: const Color(0xFF717782),
                  labelStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                  unselectedLabelStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  tabs: const [
                    Tab(text: 'Solo points'),
                    Tab(text: 'Match points'),
                  ],
                ),
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _Board(
              query: FirebaseFirestore.instance
                  .collection('users')
                  .orderBy('soloPoints', descending: true)
                  .limit(10),
              field: 'soloPoints',
              caption: 'Points earned in solo practice',
              emptyText: 'No points yet. Play a round to get on the board!',
            ),
            _Board(
              query: FirebaseFirestore.instance
                  .collection('users')
                  .orderBy('duelPoints', descending: true)
                  .limit(10),
              field: 'duelPoints',
              caption: 'Points earned in duels: win 50, tie 25, loss 10',
              emptyText: 'No match points yet. Win a duel to get on the board!',
            ),
          ],
        ),
      ),
    );
  }
}

class _Board extends StatelessWidget {
  final Query<Map<String, dynamic>> query;
  final String field;
  final String caption;
  final String emptyText;

  const _Board({
    required this.query,
    required this.field,
    required this.caption,
    required this.emptyText,
  });

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser!.uid;
    final theme = Theme.of(context);

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Could not load the leaderboard',
              style: TextStyle(color: Color(0xFF717782), fontWeight: FontWeight.w500),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        // Filter out players whose points are 0 or missing
        final docs = snapshot.data!.docs.where((d) {
          final pts = (d.data()[field] as num? ?? 0).toInt();
          return pts > 0;
        }).toList();

        if (docs.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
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
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        color: Color(0xFFDCEBFB),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.emoji_events,
                        size: 40,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No points yet?',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF131C26),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      emptyText,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF717782),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final bool showPodium = docs.length >= 3;
        final topThree = showPodium
            ? docs.take(3).toList()
            : <QueryDocumentSnapshot<Map<String, dynamic>>>[];
        final remainingDocs = showPodium ? docs.skip(3).toList() : docs;

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: Text(
                caption,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF717782),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (showPodium) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 2nd Place (Left)
                  Expanded(child: _buildPodiumItem(context, topThree[1], 2, currentUid)),
                  const SizedBox(width: 8),
                  // 1st Place (Center)
                  Expanded(child: _buildPodiumItem(context, topThree[0], 1, currentUid)),
                  const SizedBox(width: 8),
                  // 3rd Place (Right)
                  Expanded(child: _buildPodiumItem(context, topThree[2], 3, currentUid)),
                ],
              ),
              const SizedBox(height: 24),
            ],
            for (int i = 0; i < remainingDocs.length; i++)
              _buildRankRow(
                context,
                remainingDocs[i],
                showPodium ? i + 4 : i + 1,
                currentUid,
              ),
          ],
        );
      },
    );
  }

  Widget _buildPodiumItem(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
    int rank,
    String currentUid,
  ) {
    final data = doc.data();
    final isMe = doc.id == currentUid;
    final name = data['name'] ?? 'Player';
    final xp = (data['xp'] as num? ?? 0).toInt();
    final pts = (data[field] as num? ?? 0).toInt();
    final level = 1 + xp ~/ 100;
    final avatarIndex = (data['avatar'] as num? ?? 0).toInt().clamp(0, avatarIcons.length - 1);

    final isFirst = rank == 1;

    return Container(
      padding: EdgeInsets.symmetric(vertical: isFirst ? 20 : 16, horizontal: 12),
      decoration: BoxDecoration(
        color: isMe ? const Color(0xFFEEF4FF) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isMe ? themeColor(context) : const Color(0xFFE3EAF3),
          width: isMe ? 1.5 : 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x145A9FE8),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.topRight,
            children: [
              Container(
                padding: EdgeInsets.all(isFirst ? 4 : 3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: themeColor(context).withValues(alpha: 0.4),
                    width: 2,
                  ),
                ),
                child: CircleAvatar(
                  radius: isFirst ? 28 : 22,
                  backgroundColor: const Color(0xFFDCEBFB),
                  child: Icon(
                    avatarIcons[avatarIndex],
                    size: isFirst ? 28 : 22,
                    color: themeColor(context),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: rank == 1
                      ? const Color(0xFF4CAF82)
                      : const Color(0xFF717782),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '#$rank',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  name,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF131C26),
                  ),
                ),
              ),
            ],
          ),
          if (isMe) ...[
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: themeColor(context),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                'YOU',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
          const SizedBox(height: 4),
          Text(
            'Lv $level',
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF717782),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$pts',
            style: TextStyle(
              fontSize: isFirst ? 18 : 16,
              fontWeight: FontWeight.bold,
              color: themeColor(context),
            ),
          ),
          const Text(
            'pts',
            style: TextStyle(
              fontSize: 10,
              color: Color(0xFF717782),
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRankRow(
    BuildContext context,
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
    int rank,
    String currentUid,
  ) {
    final data = doc.data();
    final isMe = doc.id == currentUid;
    final name = data['name'] ?? 'Player';
    final xp = (data['xp'] as num? ?? 0).toInt();
    final pts = (data[field] as num? ?? 0).toInt();
    final level = 1 + xp ~/ 100;
    final avatarIndex = (data['avatar'] as num? ?? 0).toInt().clamp(0, avatarIcons.length - 1);
    final wins = (data['wins'] as num? ?? 0).toInt();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFFEEF4FF) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isMe ? themeColor(context) : const Color(0xFFE3EAF3),
            width: isMe ? 1.5 : 1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x145A9FE8),
              blurRadius: 16,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '$rank',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF717782),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: themeColor(context).withValues(alpha: 0.3),
                  width: 2,
                ),
              ),
              child: CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFFDCEBFB),
                child: Icon(
                  avatarIcons[avatarIndex],
                  size: 20,
                  color: themeColor(context),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF131C26),
                          ),
                        ),
                      ),
                      if (isMe) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: themeColor(context),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'YOU',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDCEBFB),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Lv $level',
                          style: TextStyle(
                            color: themeColor(context),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$wins wins',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF717782),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$pts',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: themeColor(context),
                  ),
                ),
                const Text(
                  'pts',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF717782),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color themeColor(BuildContext context) {
    return Theme.of(context).colorScheme.primary;
  }
}