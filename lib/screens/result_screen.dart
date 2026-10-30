import 'package:flutter/material.dart';

import '../services/badge_service.dart';
import '../services/progress_service.dart';

/// Shown after a solo round. Solo pays XP = correct x 10, points = score / 10.
class ResultScreen extends StatefulWidget {
  final int score, correct, total;
  const ResultScreen({
    super.key,
    required this.score,
    required this.correct,
    required this.total,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late final int xp = widget.correct * 10;
  late final int points = widget.score ~/ 10;
  String _status = 'Saving...';

  @override
  void initState() {
    super.initState();
    _save();
  }

  Future<void> _save() async {
    final synced = await ProgressService.saveSolo(xp: xp, points: points);
    if (synced) {
      await BadgeService.award([
        'first_solo',
        if (widget.total > 0 && widget.correct == widget.total) 'perfect',
      ]);
    }
    if (!mounted) return;
    setState(() => _status = synced
        ? 'Saved to your profile'
        : 'Saved on this device. It will sync when you are back online.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Result')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${widget.correct} / ${widget.total} correct',
                  style: Theme.of(context).textTheme.headlineMedium),
              Text('Score ${widget.score}'),
              const SizedBox(height: 8),
              Text('+$xp XP    +$points points'),
              const SizedBox(height: 16),
              Text(_status, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                child: const Text('Back to lobby'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}