import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/question.dart';

/// Loads the question bank from assets/questions.json (works offline).
class QuestionService {
  static List<Question>? _cache;

  static Future<List<Question>> loadAll() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/questions.json');
    final list = jsonDecode(raw) as List;
    _cache = list
        .map((e) => Question.fromJson(e as Map<String, dynamic>))
        .toList();
    return _cache!;
  }

  static Future<List<String>> categories() async {
    final all = await loadAll();
    return all.map((q) => q.category).toSet().toList()..sort();
  }

  static Future<List<Question>> byCategory(String category) async {
    final all = await loadAll();
    return all.where((q) => q.category == category).toList();
  }

  static Future<Question> byId(String id) async {
    final all = await loadAll();
    return all.firstWhere((q) => q.id == id);
  }
}