import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/match_service.dart';
import '../theme/app_colors.dart';
import 'chat_sheet.dart';
import 'my_turn_view.dart';
import '../widgets/spider_mascot.dart';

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

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _chatSub;
  Timer? _blinkTimer;
  bool _chatOpen = false;
  bool _unread = false; // chat icon stays filled blue until chat is opened
  bool _blinking = false; // true during the 2 second blink
  bool _blinkOn = false;
  bool _firstChatSnapshot = true;
  bool _chatCleared = false;

  @override
  void initState() {
    super.initState();
    _chatSub = FirebaseFirestore.instance
        .collection('matches')
        .doc(widget.matchId)
        .collection('messages')
        .snapshots()
        .listen((snap) {
      if (_firstChatSnapshot) {
        _firstChatSnapshot = false; // ignore messages that already existed
        return;
      }
      final fromOpponent = snap.docChanges.any((c) =>
          c.type == DocumentChangeType.added && c.doc.data()?['uid'] != _me);
      if (fromOpponent && !_chatOpen) _startBlink();
    });
  }

  @override
  void dispose() {
    _chatSub?.cancel();
    _blinkTimer?.cancel();
    super.dispose();
  }

  void _startBlink() {
    _blinkTimer?.cancel();
    var ticks = 0;
    setState(() {
      _unread = true;
      _blinking = true;
      _blinkOn = true;
    });
    _blinkTimer = Timer.periodic(const Duration(milliseconds: 400), (t) {
      ticks++;
      if (!mounted) {
        t.cancel();
        return;
      }
      if (ticks >= 5) {
        // 5 x 400 ms = 2 seconds: stop blinking, stay filled blue
        t.cancel();
        setState(() => _blinking = false);
      } else {
        setState(() => _blinkOn = !_blinkOn);
      }
    });
  }

  void _openChat(String myName) {
    _blinkTimer?.cancel();
    setState(() {
      _chatOpen = true;
      _unread = false;
      _blinking = false;
    });
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ChatSheet(matchId: widget.matchId, myName: myName),
    ).whenComplete(() {
      _chatOpen = false;
    });
  }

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
            child: const Text(
              'Forfeit',
              style: TextStyle(color: AppColors.coral),
            ),
          ),
        ],
      ),
    );
    if (ok == true) await MatchService.forfeit(widget.matchId);
  }

  Widget _playerScore(
      String p, Map<String, dynamic> names, Map<String, dynamic> scores) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                '${names[p]}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
            ),
            if (p == _me) ...[
              const SizedBox(width: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.pale,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'YOU',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.blue,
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
                ? AppColors.blue
                : AppColors.navy,
          ),
        ),
      ],
    );
  }

  Widget _scoreboard(Map<String, dynamic> m, Map<String, dynamic> names,
      Map<String, dynamic> scores, List<String> players) {
    final total = (m['totalTurns'] as num).toInt();
    final turn = (m['turn'] as num).toInt();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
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
                  color: AppColors.lavender.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.lavender.withValues(alpha: 0.4)),
                ),
                child: const Text(
                  'VS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.lavender,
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
              color: AppColors.lavender.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.lavender.withValues(alpha: 0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.hub,
                  size: 14,
                  color: AppColors.category(m['category'] as String? ?? ''),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    m['status'] == 'active'
                        ? 'Round ${turn ~/ 2 + 1} of ${total ~/ 2}  •  ${m['category']}'
                        : 'Match finished',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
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
    final adminEnded = m['adminEnded'] == true;
    final headline = adminEnded
        ? 'Match ended by an admin'
        : winner == null
            ? 'It is a tie!'
            : winner == _me
                ? 'You won!'
                : '${names[winner]} won.';
    final reward = adminEnded
        ? 'No rewards for this match'
        : forfeitedByMe
            ? 'No rewards for a forfeit'
            : winner == null
                ? '+30 XP    +25 match points'
                : winner == _me
                    ? '+50 XP    +50 match points'
                    : '+20 XP    +10 match points';


    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.border),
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
            SpiderMascot(
              size: 120,
              mood: winner == null || winner == _me
                  ? SpiderMood.happy
                  : SpiderMood.sad,
            ),
            const SizedBox(height: 16),
            Text(
              headline,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
              ),
            ),
            if (m['forfeitedBy'] != null) ...[
              const SizedBox(height: 4),
              Text(
                forfeitedByMe ? 'You forfeited.' : 'Your opponent forfeited.',
                style: const TextStyle(color: AppColors.gray, fontSize: 14),
              ),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.pale,
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Text(
                reward,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.blue,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.navy,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('Back',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        height: 1.25)),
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
              backgroundColor: AppColors.background,
              body: Center(child: CircularProgressIndicator()));
        }
        final names = Map<String, dynamic>.from(m['names']);
        final scores = Map<String, dynamic>.from(m['scores']);
        final players = List<String>.from(m['players']);
        final opponent = players.firstWhere((p) => p != _me);
        final active = m['status'] == 'active';
        final myTurn = active && m['currentTurn'] == _me;
        if (!active && !_chatCleared) {
          _chatCleared = true;
          // The match is over: remove its chat messages from the database.
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => MatchService.clearChat(widget.matchId),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text(
              'vs ${names[opponent]}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                tooltip: 'Chat',
                onPressed: () => _openChat('${names[_me]}'),
                icon: Icon(
                  _unread && (!_blinking || _blinkOn)
                      ? Icons.chat_bubble
                      : Icons.chat_bubble_outline,
                  color: _unread && (!_blinking || _blinkOn)
                      ? AppColors.blue
                      : null,
                ),
              ),
              if (active)
                TextButton(
                  onPressed: _confirmForfeit,
                  child: const Text(
                    'Forfeit',
                    style: TextStyle(
                        color: AppColors.coral,
                        fontWeight: FontWeight.bold,
                        height: 1.25),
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
                                      color: AppColors.border),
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
                                    const SpiderMascot(size: 100),
                                    const SizedBox(height: 20),
                                    const Text(
                                      'Waiting for opponent...',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.navy,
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
                                        color: AppColors.gray,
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
                                                color: AppColors.blue,
                                                shape: BoxShape.circle)),
                                        const SizedBox(width: 6),
                                        Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                                color: AppColors.blue,
                                                shape: BoxShape.circle)),
                                        const SizedBox(width: 6),
                                        Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                                color: AppColors.blue,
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