// lib/models/question.dart

enum QuizMode { superQuiz, escale, specialiste }

enum Difficulty { easy, medium, hard }

class Question {
  final String id;
  final String text;
  final List<String> choices;
  final int correctIndex;
  final String explanation;
  final Difficulty difficulty;
  final String category;
  final String? countryId;
  final String region; // "afrique" ou "monde"
  final String? factStatement;

  const Question({
    required this.id,
    required this.text,
    required this.choices,
    required this.correctIndex,
    required this.explanation,
    required this.difficulty,
    required this.category,
    this.countryId,
    required this.region,
    this.factStatement,
  });

  bool isCorrect(int answerIndex) => answerIndex == correctIndex;

  int get points => switch (difficulty) {
        Difficulty.easy => 10,
        Difficulty.medium => 20,
        Difficulty.hard => 30,
      };

  factory Question.fromJson(
    Map<String, dynamic> json, {
    String? countryId,
    String? region,
    String? factStatement,
    String? category,
  }) {
    return Question(
      id: json['id'].toString(),
      text: json['question'] as String,
      choices: List<String>.from(json['choices'] as List),
      correctIndex: json['correctIndex'] as int,
      explanation: json['explanation'] as String,
      difficulty: _parseDifficulty(json['difficulty'] as int? ?? 1),
      category: category ?? json['category'] as String? ?? 'Général',
      countryId: countryId,
      region: region ?? json['region'] as String? ?? 'monde',
      factStatement: factStatement,
    );
  }

  static Difficulty _parseDifficulty(int level) => switch (level) {
        1 => Difficulty.easy,
        2 => Difficulty.medium,
        _ => Difficulty.hard,
      };
}

class QuizResult {
  final int score;
  final int totalQuestions;
  final int correctAnswers;
  final QuizMode mode;
  final String? contextLabel;

  const QuizResult({
    required this.score,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.mode,
    this.contextLabel,
  });

  double get percentage =>
      totalQuestions == 0 ? 0 : correctAnswers / totalQuestions;

  String get grade => switch (percentage) {
        >= 0.8 => '🏆',
        >= 0.6 => '⭐',
        >= 0.4 => '👍',
        _ => '💪',
      };
}
