import 'package:flutter/material.dart';

import '../services/question_service.dart';
import 'quiz_screen.dart';

/// Step 1 of solo practice: pick a category.
class SoloScreen extends StatelessWidget {
  const SoloScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Solo practice')),
      body: FutureBuilder<List<String>>(
        future: QuestionService.categories(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load questions'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            children: snapshot.data!
                .map((c) => ListTile(
                      title: Text(c),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => QuizScreen(category: c)),
                      ),
                    ))
                .toList(),
          );
        },
      ),
    );
  }
}