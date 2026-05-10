// lib/services/data_service.dart
import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import '../models/question.dart';

class DataService {
  static List<Question>? _allQuestionsCache;

  // ── Chargement & parsing du JSON ─────────────────────────────────────────

  static Future<List<Question>> _getAllQuestions() async {
    if (_allQuestionsCache != null) return _allQuestionsCache!;

    try {
      final String response =
          await rootBundle.loadString('assets/data/questions.json');
      final data = json.decode(response);
      final List<Question> flattened = [];

      for (final country in data['countries']) {
        for (final domain in country['domains']) {
          for (final fact in domain['facts']) {
            for (final qJson in fact['questions']) {
              flattened.add(Question.fromJson(
                qJson,
                countryId: country['id'] as String,
                region: country['region'] as String,
                factStatement: fact['statement'] as String?,
                category: domain['name'] as String,
              ));
            }
          }
        }
      }

      _allQuestionsCache = flattened;
      return flattened;
    } catch (e) {
      print("Erreur chargement JSON: $e");
      return [];
    }
  }

  // ── Helpers ratio 25 / 75 ────────────────────────────────────────────────

  /// Tire aléatoirement un nombre d'africaines autour de 25% du total.
  /// Pour 6 → donne 1 ou 2  |  Pour 5 → donne 1 ou 2  |  Pour 4 → donne 1
  static int _pickAfricanCount(int total) {
    final low = (total * 0.25).floor();
    final high = (total * 0.25).ceil();
    if (low == high) return low;
    return low + Random().nextInt(high - low + 1);
  }

  /// Sélectionne [count] questions d'un [pool] pour une [difficulty] donnée,
  /// en respectant le ratio 25 % afrique / 75 % monde.
  static List<Question> _selectByDifficultyAndRegion(
    List<Question> pool,
    Difficulty difficulty,
    int count,
  ) {
    final africaines = pool
        .where((q) => q.difficulty == difficulty && q.region == 'afrique')
        .toList()
      ..shuffle();

    final monde = pool
        .where((q) => q.difficulty == difficulty && q.region == 'monde')
        .toList()
      ..shuffle();

    final africanCount = _pickAfricanCount(count);
    final nonAfricanCount = count - africanCount;

    final List<Question> result = [
      ...africaines.take(africanCount),
      ...monde.take(nonAfricanCount),
    ];

    // Fallback : si une région manque de questions, on complète avec l'autre
    if (result.length < count) {
      final already = result.map((q) => q.id).toSet();
      final fallback = [...africaines, ...monde]
          .where((q) => !already.contains(q.id))
          .take(count - result.length);
      result.addAll(fallback);
    }

    return result;
  }

  // ── Méthode unifiée (utilisée par les écrans) ────────────────────────────

  static Future<List<Question>> loadQuestions({
    required String modeFilter,
    String? countryFilter,
    String? categoryFilter,
  }) async {
    switch (modeFilter) {
      case 'escale':
        return loadEscale(countryFilter ?? '');
      case 'specialiste':
        return loadSpecialiste(categoryFilter ?? '');
      default:
        return loadSuperQuiz();
    }
  }

  // ── MODE SUPER QUIZ ──────────────────────────────────────────────────────
  // 6 faciles + 5 moyennes + 4 difficiles, ratio 25/75 Afrique/Monde
  // sur chaque niveau de difficulté indépendamment.

  static Future<List<Question>> loadSuperQuiz() async {
    final all = await _getAllQuestions();

    final List<Question> quiz = [
      ..._selectByDifficultyAndRegion(all, Difficulty.easy, 6),
      ..._selectByDifficultyAndRegion(all, Difficulty.medium, 5),
      ..._selectByDifficultyAndRegion(all, Difficulty.hard, 4),
    ];

    return quiz..shuffle();
  }

  /// Alias utilisé dans HomeScreen
  static Future<List<Question>> loadSuperQuizBalanced() => loadSuperQuiz();

  // ── MODE ESCALE ──────────────────────────────────────────────────────────
  // Questions d'un seul pays (pas de ratio 25/75 — 1 pays = 1 région).
  // Distribution : 6 faciles + 5 moyennes + 4 difficiles.

  static Future<List<Question>> loadEscale(String countryId) async {
    final all = await _getAllQuestions();
    final pool =
        all.where((q) => q.countryId == countryId.toLowerCase()).toList();

    const counts = {
      Difficulty.easy: 6,
      Difficulty.medium: 5,
      Difficulty.hard: 4,
    };

    final List<Question> quiz = [];
    for (final entry in counts.entries) {
      final byDiff = pool.where((q) => q.difficulty == entry.key).toList()
        ..shuffle();
      quiz.addAll(byDiff.take(entry.value));
    }

    return quiz..shuffle();
  }

  // ── MODE SPÉCIALISTE ─────────────────────────────────────────────────────
  // Questions d'une seule catégorie, ratio 25/75 appliqué par difficulté.
  // Distribution : 6 faciles + 5 moyennes + 4 difficiles.

  static Future<List<Question>> loadSpecialiste(String category) async {
    final all = await _getAllQuestions();
    final pool = all
        .where((q) => q.category.toLowerCase() == category.toLowerCase())
        .toList();

    final List<Question> quiz = [
      ..._selectByDifficultyAndRegion(pool, Difficulty.easy, 6),
      ..._selectByDifficultyAndRegion(pool, Difficulty.medium, 5),
      ..._selectByDifficultyAndRegion(pool, Difficulty.hard, 4),
    ];

    return quiz..shuffle();
  }
}
