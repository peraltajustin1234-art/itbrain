class Question {
  final String id;
  final String category;
  final String text;
  final List<String> options;
  final int answerIndex;

  const Question({
    required this.id,
    required this.category,
    required this.text,
    required this.options,
    required this.answerIndex,
  });

  factory Question.fromJson(Map<String, dynamic> json) => Question(
        id: json['id'] as String,
        category: json['category'] as String,
        text: json['question'] as String,
        options: List<String>.from(json['options'] as List),
        answerIndex: json['answerIndex'] as int,
      );

  Question shuffled() {
    final order = List<int>.generate(options.length, (i) => i)..shuffle();
    return Question(
      id: id,
      category: category,
      text: text,
      options: [for (final i in order) options[i]],
      answerIndex: order.indexOf(answerIndex),
    );
  }
}