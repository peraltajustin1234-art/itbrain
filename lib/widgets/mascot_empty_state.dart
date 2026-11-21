import 'package:flutter/material.dart';

import 'spider_mascot.dart';

/// The spider with a title and a hint. Use it for empty lists.
class MascotEmptyState extends StatelessWidget {
  final String title;
  final String? message;
  final SpiderMood mood;
  final double mascotSize;

  const MascotEmptyState({
    super.key,
    required this.title,
    this.message,
    this.mood = SpiderMood.happy,
    this.mascotSize = 120,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SpiderMascot(size: mascotSize, mood: mood),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF131C26),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 4),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF717782),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
