import 'dart:async';

import 'package:flutter/material.dart';

import '../models/question.dart';
import '../services/question_service.dart';
import '../services/scoring.dart';
import '../theme/app_colors.dart';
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
            _questions = list.take(10).map((q) => q.shuffled()).toList();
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
    Navigator.pushReplacement<void, void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          score: _score,
          correct: _correctCount,
          total: _questions.length,
        ),
      ),
    );
  }

  Color? _color(int i, Question q) {
    if (_picked == null) return Colors.white;
    if (i == q.answerIndex) return AppColors.mint;
    if (i == _picked) return AppColors.coral;
    return Colors.white;
  }

  Color? _borderColor(int i, Question q) {
    if (_picked == null) return AppColors.border;
    if (i == q.answerIndex) return AppColors.mint;
    if (i == _picked) return AppColors.coral;
    return AppColors.border;
  }

  Color? _textColor(int i, Question q) {
    if (_picked != null && (i == q.answerIndex || i == _picked)) {
      return Colors.white;
    }
    return AppColors.navy;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_questions.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(),
        body: const Center(child: Text('No questions in this category yet')),
      );
    }
    final q = _questions[_index];
    const optionLetters = ['A', 'B', 'C', 'D'];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.category),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.pale,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '${_index + 1} / ${_questions.length}',
                  style: const TextStyle(
                    color: AppColors.blue,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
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
                    color: AppColors.gray,
                    letterSpacing: 0.5,
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 16, color: AppColors.blue),
                    const SizedBox(width: 4),
                    Text(
                      '$_secondsLeft s',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.blue,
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
                backgroundColor: AppColors.border,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _secondsLeft <= 4
                      ? AppColors.coral
                      : (_secondsLeft <= 8 ? AppColors.amber : AppColors.mint),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              q.text,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.navy,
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
                      color: _color(i, q),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _borderColor(i, q)!,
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
                                : AppColors.pale,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              i < optionLetters.length ? optionLetters[i] : '${i + 1}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _picked != null && (i == q.answerIndex || i == _picked)
                                    ? Colors.white
                                    : AppColors.blue,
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
                              height: 1.25,
                              color: _textColor(i, q),
                            ),
                          ),
                        ),
                        if (_picked != null) ...[
                          const SizedBox(width: 8),
                          if (i == q.answerIndex)
                            const ContainerIconBadge(
                              icon: Icons.check,
                              color: Colors.white,
                              bg: Colors.transparent,
                            )
                          else if (i == _picked)
                            const ContainerIconBadge(
                              icon: Icons.close,
                              color: Colors.white,
                              bg: Colors.transparent,
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ContainerIconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bg;

  const ContainerIconBadge({
    super.key,
    required this.icon,
    required this.color,
    required this.bg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 18, color: color),
    );
  }
}