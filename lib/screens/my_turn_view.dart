import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/question.dart';
import '../services/match_service.dart';
import '../services/question_service.dart';
import '../services/scoring.dart';

/// Your turn in a match. Either you pick a question for your opponent,
/// or you answer the question your opponent picked for you.
class MyTurnView extends StatefulWidget {
  final String matchId;
  final Map<String, dynamic> match;
  const MyTurnView({super.key, required this.matchId, required this.match});

  @override
  State<MyTurnView> createState() => _MyTurnViewState();
}

class _MyTurnViewState extends State<MyTurnView> {
  static const timeLimit = 15;
  final String _me = FirebaseAuth.instance.currentUser!.uid;
  List<Question> _offered = []; // pick phase: the 3 choices
  Question? _question; // answer phase: the question I must answer
  bool _started = false;
  bool _busy = false;
  bool _failed = false;
  bool _correct = false;
  int _points = 0;
  int _secondsLeft = timeLimit;
  int? _picked; // null = not answered, -1 = time ran out
  Timer? _timer;

  Map<String, dynamic> get _m => widget.match;
  bool get _isPick => _m['phase'] != 'answer';
  int get _turn => (_m['turn'] as num).toInt();

  String get _opponentName {
    final names = Map<String, dynamic>.from(_m['names']);
    return '${names.entries.firstWhere((e) => e.key != _me).value}';
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    if (_isPick) {
      final list = <Question>[];
      for (final id in List<String>.from(_m['offered'])) {
        list.add(await QuestionService.byId(id));
      }
      if (mounted) setState(() => _offered = list);
    } else {
            final q = await QuestionService.byId(_m['chosenId'] as String);
      if (mounted) setState(() => _question = q.shuffled());
    }
  }

  // ---- Pick phase: choose what my opponent will answer ----
  Future<void> _pick(Question q) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await MatchService.choose(
        matchId: widget.matchId,
        expectedTurn: _turn,
        questionId: q.id,
      );
      // On success the match stream changes and this view is replaced.
      if (mounted) setState(() => _busy = false);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failed = true;
        });
      }
    }
  }

  // ---- Answer phase: answer the question my opponent chose ----
  void _start() {
    setState(() {
      _started = true;
      _secondsLeft = timeLimit;
      _picked = null;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        _answer(-1); // time is up
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _answer(int choice) {
    if (_picked != null || _question == null) return;
    _timer?.cancel();
    _correct = choice == _question!.answerIndex;
    _points = scoreAnswer(
      correct: _correct,
      secondsLeft: _secondsLeft,
      timeLimit: timeLimit,
    );
    setState(() => _picked = choice);
    // Let the player see the right answer, then send the turn.
    Future.delayed(const Duration(milliseconds: 1500), _submit);
  }

  Future<void> _submit() async {
    if (!mounted) return;
    setState(() => _failed = false);
    try {
      final pool =
          await QuestionService.byCategory(_m['category'] as String);
      await MatchService.submitTurn(
        matchId: widget.matchId,
        expectedTurn: _turn,
        correct: _correct,
        points: _points,
        pool: pool,
      );
      // On success the match stream changes and this view is replaced.
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Color? _color(int i) {
    if (_picked == null) return Colors.white;
    if (i == _question!.answerIndex) return const Color(0xFF4CAF82); // soft green
    if (i == _picked) return const Color(0xFFE57373); // soft red
    return Colors.white;
  }

  Color? _borderColor(int i) {
    if (_picked == null) return const Color(0xFFE3EAF3);
    if (i == _question!.answerIndex) return const Color(0xFF4CAF82);
    if (i == _picked) return const Color(0xFFE57373);
    return const Color(0xFFE3EAF3);
  }

  Color? _textColor(int i) {
    if (_picked != null && (i == _question!.answerIndex || i == _picked)) {
      return Colors.white;
    }
    return const Color(0xFF131C26);
  }

  @override
  Widget build(BuildContext context) {
    if (_isPick) return _buildPick(context);
    return _buildAnswer(context);
  }

  Widget _buildPick(BuildContext context) {
    final theme = Theme.of(context);
    if (_offered.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    

    return ListView(
      children: [
        const SizedBox(height: 8),
        Text(
          'Your turn: pick a question',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF131C26),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Select the challenge you want to pit against your opponent.',
          style: TextStyle(
            fontSize: 14,
            color: const Color(0xFF717782),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 20),
        for (var idx = 0; idx < _offered.length; idx++)
          (() {
            final o = _offered[idx];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Container(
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
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _busy ? null : () => _pick(o),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: const BoxDecoration(
                                color: Color(0xFFDCEBFB),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                idx == 0
                                    ? Icons.language
                                    : idx == 1
                                        ? Icons.lock_outline
                                        : Icons.hub,
                                color: theme.colorScheme.primary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    o.category.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.primary,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    o.text,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF131C26),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF4F8FE),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFFE3EAF3)),
                              ),
                              child: const Icon(
                                Icons.chevron_right,
                                color: Color(0xFF717782),
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          })(),
        if (_failed) ...[
          const SizedBox(height: 8),
          const Text(
            'Could not send your pick. Check your connection and tap again.',
            style: TextStyle(color: Color(0xFFBA1A1A), fontWeight: FontWeight.bold),
          ),
        ],
      ],
    );
  }

  Widget _buildAnswer(BuildContext context) {
    final q = _question;
    final theme = Theme.of(context);
    const optionLetters = ['A', 'B', 'C', 'D'];

    if (q == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!_started) {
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
                decoration: const BoxDecoration(
                  color: Color(0xFFDCEBFB),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.psychology,
                  size: 40,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '$_opponentName picked a question for you',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF131C26),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCEBFB),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  q.category.toUpperCase(),
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'You get $timeLimit seconds after you press Start.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF717782),
                  fontWeight: FontWeight.w500,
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
                  onPressed: _start,
                  child: const Text(
                    'Start',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TIME REMAINING',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF717782),
                  letterSpacing: 0.5,
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.timer_outlined, size: 16, color: Color(0xFF5A9FE8)),
                  const SizedBox(width: 4),
                  Text(
                    '$_secondsLeft s',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(9999),
            child: LinearProgressIndicator(
              value: _secondsLeft / timeLimit,
              minHeight: 8,
              backgroundColor: const Color(0xFFE3EAF3),
              valueColor: AlwaysStoppedAnimation<Color>(
                _secondsLeft <= 3 ? const Color(0xFFE57373) : theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            q.text,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF131C26),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 24),
          for (var i = 0; i < q.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: _picked == null ? () => _answer(i) : null,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: _color(i),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _borderColor(i)!,
                      width: 1.5,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x145A9FE8),
                        blurRadius: 10,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: _picked != null && (i == q.answerIndex || i == _picked)
                              ? Colors.white.withValues(alpha: 0.2)
                              : const Color(0xFFDCEBFB),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            i < optionLetters.length ? optionLetters[i] : '${i + 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _picked != null && (i == q.answerIndex || i == _picked)
                                  ? Colors.white
                                  : theme.colorScheme.primary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          q.options[i],
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: _textColor(i),
                          ),
                        ),
                      ),
                      if (_picked != null) ...[
                        const SizedBox(width: 8),
                        if (i == q.answerIndex)
                          const Icon(Icons.check, size: 18, color: Colors.white)
                        else if (i == _picked)
                          const Icon(Icons.close, size: 18, color: Colors.white),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          if (_failed) ...[
            const SizedBox(height: 12),
            const Text(
              'Could not send your answer. Check your connection.',
              style: TextStyle(color: Color(0xFFBA1A1A), fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _submit,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF131C26),
                side: const BorderSide(color: Color(0xFFE3EAF3), width: 1.5),
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('Try again', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ],
      ),
    );
  }
}