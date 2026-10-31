import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/match_service.dart';
import 'chat_sheet.dart';
import 'my_turn_view.dart';

/// A turn-based battle. It listens to the match document live, so both
/// players always see the same state.
class MatchScreen extends StatefulWidget {
  final String matchId;
  const MatchScreen({super.key, required this.matchId});

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  final String _me = FirebaseAuth.instance.currentUser!.uid;

  Future<void> _confirmForfeit() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Forfeit this match?'),
        content: const Text('Your opponent wins and you get no rewards.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep playing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Forfeit'),
          ),
        ],
      ),
    );
    if (ok == true) await MatchService.forfeit(widget.matchId);
  }

  Widget _playerScore(
      String p, Map<String, dynamic> names, Map<String, dynamic> scores) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                '${names[p]}',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF131C26),
                ),
              ),
            ),
            if (p == _me) ...[
              const SizedBox(width: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCEBFB),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'YOU',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${scores[p]}',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: p == _me
                ? theme.colorScheme.primary
                : const Color(0xFF131C26),
          ),
        ),
      ],
    );
  }

  Widget _scoreboard(Map<String, dynamic> m, Map<String, dynamic> names,
      Map<String, dynamic> scores, List<String> players) {
    final total = (m['totalTurns'] as num).toInt();
    final turn = (m['turn'] as num).toInt();
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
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
          Row(
            children: [
              Expanded(child: _playerScore(players[0], names, scores)),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F8FE),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE3EAF3)),
                ),
                child: const Text(
                  'VS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF717782),
                  ),
                ),
              ),
              Expanded(child: _playerScore(players[1], names, scores)),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F8FE),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE3EAF3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.hub, size: 14, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Text(
                  m['status'] == 'active'
                      ? 'Round ${turn ~/ 2 + 1} of ${total ~/ 2}  •  ${m['category']}'
                      : 'Match finished',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF5B6470),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _finished(Map<String, dynamic> m, Map<String, dynamic> names) {
    final winner = m['winnerId'] as String?;
    final forfeitedByMe = m['forfeitedBy'] == _me;
    final headline = winner == null
        ? 'It is a tie!'
        : winner == _me
            ? 'You won!'
            : '${names[winner]} won.';
    final reward = forfeitedByMe
        ? 'No rewards for a forfeit'
        : winner == null
            ? '+30 XP    +25 points'
            : winner == _me
                ? '+50 XP    +50 points'
                : '+20 XP    +10 points';
    final theme = Theme.of(context);

    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE3EAF3)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x145A9FE8),
              blurRadius: 24,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFDCEBFB),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.emoji_events,
                size: 40,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              headline,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF131C26),
              ),
            ),
            if (m['forfeitedBy'] != null) ...[
              const SizedBox(height: 4),
              Text(
                forfeitedByMe ? 'You forfeited.' : 'Your opponent forfeited.',
                style: const TextStyle(color: Color(0xFF717782), fontSize: 14),
              ),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFDCEBFB),
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(
                reward,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF131C26),
                  foregroundColor: Colors.white,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('Back',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // The key makes Flutter start a fresh view for every new turn.
  Widget _myTurn(Map<String, dynamic> m) => MyTurnView(
        key: ValueKey('${m['turn']}-${m['phase']}'),
        matchId: widget.matchId,
        match: m,
      );

  @override
  Widget build(BuildContext context) {
    final ref =
        FirebaseFirestore.instance.collection('matches').doc(widget.matchId);
     return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: ref.snapshots(),
      builder: (context, snapshot) {
        final m = snapshot.data?.data();
        if (m == null) {
          return const Scaffold(
              backgroundColor: Color(0xFFF4F8FE),
              body: Center(child: CircularProgressIndicator()));
        }
        final names = Map<String, dynamic>.from(m['names']);
        final scores = Map<String, dynamic>.from(m['scores']);
        final players = List<String>.from(m['players']);
        final opponent = players.firstWhere((p) => p != _me);
        final active = m['status'] == 'active';
        final myTurn = active && m['currentTurn'] == _me;

        return Scaffold(
          backgroundColor: const Color(0xFFF4F8FE),
          appBar: AppBar(
            title: Text('vs ${names[opponent]}'),
            actions: [
              IconButton(
                icon: const Icon(Icons.chat_bubble_outline),
                tooltip: 'Chat',
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => ChatSheet(
                    matchId: widget.matchId,
                    myName: '${names[_me]}',
                  ),
                ),
              ),
              if (active)
                TextButton(
                  onPressed: _confirmForfeit,
                  child: const Text(
                    'Forfeit',
                    style: TextStyle(
                        color: Color(0xFFBA1A1A), fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _scoreboard(m, names, scores, players),
                const SizedBox(height: 16),
                Expanded(
                  child: !active
                      ? _finished(m, names)
                      : myTurn
                          ? _myTurn(m)
                          : Center(
                              child: Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(24),
                                  border: Border.all(
                                      color: const Color(0xFFE3EAF3)),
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
                                      padding: const EdgeInsets.all(24),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDCEBFB),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.wifi_protected_setup,
                                        size: 36,
                                        color: Color(0xFF5A9FE8),
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    const Text(
                                      'Waiting for opponent...',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF131C26),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      m['phase'] == 'pick'
                                          ? '${names[opponent]} is choosing a question for you...'
                                          : '${names[opponent]} is answering your question...',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF717782),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                                color: Color(0xFF5A9FE8),
                                                shape: BoxShape.circle)),
                                        const SizedBox(width: 6),
                                        Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                                color: Color(0xFF5A9FE8),
                                                shape: BoxShape.circle)),
                                        const SizedBox(width: 6),
                                        Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                                color: Color(0xFF5A9FE8),
                                                shape: BoxShape.circle)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}