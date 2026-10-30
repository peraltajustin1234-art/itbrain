import 'dart:async';

import 'package:flutter/material.dart';

import '../models/question.dart';
import '../services/question_service.dart';
import '../services/scoring.dart';
import 'result_screen.dart';

/// Step 2 of solo practice: up to 10 questions, 15 seconds each.
class QuizScreen extends StatefulWidget {
  final String category;
  const QuizScreen({super.key, required this.category});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const timeLimit = 15;
  List<Question> _questions = [];
  int _index = 0;
  int _score = 0;
  int _correctCount = 0;
  int _secondsLeft = timeLimit;
  int? _picked; // null = not answered yet, -1 = time ran out
  Timer? _timer;
  bool _loading = true;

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
    final list = await QuestionService.byCategory(widget.category);
    list.shuffle();
    if (!mounted) return;
    setState(() {
      _questions = list.take(10).toList();
      _loading = false;
    });
    if (_questions.isNotEmpty) _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() {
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
    if (_picked != null) return;
    _timer?.cancel();
    final correct = choice == _questions[_index].answerIndex;
    setState(() {
      _picked = choice;
      if (correct) {
        _correctCount++;
        _score += scoreAnswer(
          correct: true,
          secondsLeft: _secondsLeft,
          timeLimit: timeLimit,
        );
      }
    });
    Future.delayed(const Duration(seconds: 1), _next);
  }

  void _next() {
    if (!mounted) return;
    if (_index + 1 >= _questions.length) {
      _finish();
    } else {
      setState(() => _index++);
      _startTimer();
    }
  }

  void _finish() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          score: _score,
          correct: _correctCount,
          total: _questions.length,
        ),
      ),
    );
  }

  Color? _color(int i, Question q) {
    if (_picked == null) return null;
    if (i == q.answerIndex) return Colors.green.shade200;
    if (i == _picked) return Colors.red.shade200;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('No questions in this category yet')),
      );
    }
    final q = _questions[_index];
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.category}  ${_index + 1}/${_questions.length}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(value: _secondsLeft / timeLimit),
            Text('$_secondsLeft s', textAlign: TextAlign.end),
            const SizedBox(height: 16),
            Text(q.text, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            for (var i = 0; i < q.options.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FilledButton.tonal(
                  style: FilledButton.styleFrom(backgroundColor: _color(i, q)),
                  onPressed: _picked == null ? () => _answer(i) : null,
                  child: Text(q.options[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}