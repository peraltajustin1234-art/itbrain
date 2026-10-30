import 'dart:async';

import 'package:flutter/material.dart';

import '../models/question.dart';
import '../services/match_service.dart';
import '../services/question_service.dart';
import '../services/scoring.dart';

/// Your turn in a match: pick one of 3 questions, answer against the clock,
/// then send the turn.
class MyTurnView extends StatefulWidget {
  final String matchId;
  final Map<String, dynamic> match;
  const MyTurnView({super.key, required this.matchId, required this.match});

  @override
  State<MyTurnView> createState() => _MyTurnViewState();
}

class _MyTurnViewState extends State<MyTurnView> {
  static const timeLimit = 15;
  List<Question> _offered = [];
  Question? _chosen;
  int _secondsLeft = timeLimit;
  int? _picked; // null = not answered, -1 = time ran out
  bool _failed = false; // true when sending the turn failed
  bool _correct = false;
  int _points = 0;
  Timer? _timer;

  int get _turn => (widget.match['turn'] as num).toInt();

  @override
  void initState() {
    super.initState();
    _loadOffered();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadOffered() async {
    final ids = List<String>.from(widget.match['offered']);
    final list = <Question>[];
    for (final id in ids) {
      list.add(await QuestionService.byId(id));
    }
    if (mounted) setState(() => _offered = list);
  }

  void _choose(Question q) {
    setState(() {
      _chosen = q;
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
    if (_picked != null || _chosen == null) return;
    _timer?.cancel();
    _correct = choice == _chosen!.answerIndex;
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
          await QuestionService.byCategory(widget.match['category'] as String);
      await MatchService.submitTurn(
        matchId: widget.matchId,
        expectedTurn: _turn,
        questionId: _chosen!.id,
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
    if (_picked == null) return null;
    if (i == _chosen!.answerIndex) return Colors.green.shade200;
    if (i == _picked) return Colors.red.shade200;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final q = _chosen;
    if (q == null) {
      // Step 1: choose one of the three questions.
      if (_offered.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      return ListView(
        children: [
          Text('Your turn: pick a question',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final o in _offered)
            Card(
              child: ListTile(
                title: Text(o.text),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _choose(o),
              ),
            ),
        ],
      );
    }
    // Step 2: answer it against the clock.
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(value: _secondsLeft / timeLimit),
          Text('$_secondsLeft s', textAlign: TextAlign.end),
          const SizedBox(height: 12),
          Text(q.text, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          for (var i = 0; i < q.options.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FilledButton.tonal(
                style: FilledButton.styleFrom(backgroundColor: _color(i)),
                onPressed: _picked == null ? () => _answer(i) : null,
                child: Text(q.options[i]),
              ),
            ),
          if (_failed) ...[
            const Text('Could not send your answer. Check your connection.',
                style: TextStyle(color: Colors.red)),
            TextButton(onPressed: _submit, child: const Text('Try again')),
          ],
        ],
      ),
    );
  }
}