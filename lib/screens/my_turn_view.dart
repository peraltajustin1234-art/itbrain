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
      if (mounted) setState(() => _question = q);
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
    if (_picked == null) return null;
    if (i == _question!.answerIndex) return Colors.green.shade200;
    if (i == _picked) return Colors.red.shade200;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (_isPick) return _buildPick(context);
    return _buildAnswer(context);
  }

  Widget _buildPick(BuildContext context) {
    if (_offered.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    return ListView(
      children: [
        Text('Pick the question $_opponentName has to answer',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        const Text('They get 15 seconds, so choose wisely.'),
        const SizedBox(height: 8),
        for (final o in _offered)
          Card(
            child: ListTile(
              title: Text(o.text),
              trailing: const Icon(Icons.chevron_right),
              onTap: _busy ? null : () => _pick(o),
            ),
          ),
        if (_failed)
          const Text(
              'Could not send your pick. Check your connection and tap again.',
              style: TextStyle(color: Colors.red)),
      ],
    );
  }

  Widget _buildAnswer(BuildContext context) {
    final q = _question;
    if (q == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!_started) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$_opponentName picked a question for you',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('Category: ${q.category}'),
            Text('You get $timeLimit seconds after you press Start.'),
            const SizedBox(height: 16),
            FilledButton(onPressed: _start, child: const Text('Start')),
          ],
        ),
      );
    }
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
