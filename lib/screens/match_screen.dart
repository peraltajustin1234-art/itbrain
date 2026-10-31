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

  Widget _scoreboard(Map<String, dynamic> m, Map<String, dynamic> names,
      Map<String, dynamic> scores, List<String> players) {
    final total = (m['totalTurns'] as num).toInt();
    final turn = (m['turn'] as num).toInt();
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (final p in players)
              Column(
                children: [
                  Text('${names[p]}${p == _me ? ' (you)' : ''}'),
                  Text('${scores[p]}',
                      style: Theme.of(context).textTheme.headlineMedium),
                ],
              ),
          ],
        ),
        Text(m['status'] == 'active'
            ? 'Round ${turn ~/ 2 + 1} of ${total ~/ 2}   |   ${m['category']}'
            : 'Match finished'),
      ],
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
            ? '+30 XP   +25 points'
            : winner == _me
                ? '+50 XP   +50 points'
                : '+20 XP   +10 points';
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(headline, style: Theme.of(context).textTheme.headlineMedium),
          if (m['forfeitedBy'] != null)
            Text(forfeitedByMe ? 'You forfeited.' : 'Your opponent forfeited.'),
          const SizedBox(height: 8),
          Text(reward),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Back'),
          ),
        ],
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
              body: Center(child: CircularProgressIndicator()));
        }
        final names = Map<String, dynamic>.from(m['names']);
        final scores = Map<String, dynamic>.from(m['scores']);
        final players = List<String>.from(m['players']);
        final opponent = players.firstWhere((p) => p != _me);
        final active = m['status'] == 'active';
        final myTurn = active && m['currentTurn'] == _me;
        return Scaffold(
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
                  child: const Text('Forfeit'),
                ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _scoreboard(m, names, scores, players),
                const Divider(),
                Expanded(
                  child: !active
                      ? _finished(m, names)
                      : myTurn
                          ? _myTurn(m)
                          : Center(
                              child: Text(m['phase'] == 'pick'
                                  ? '${names[opponent]} is choosing a question for you...'
                                  : '${names[opponent]} is answering your question...'),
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
