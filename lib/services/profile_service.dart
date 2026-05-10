// lib/services/profile_service.dart
import 'package:shared_preferences/shared_preferences.dart';
import '../models/question.dart';

class ProfileService {
  static const String _keyGames = 'stats_games_played';
  static const String _keyCoins = 'stats_coins';
  static const String _keyXP = 'stats_xp';
  static const String _keyUsername = 'user_name';
  static const String _keyUserColor = 'user_color';

  /// Récupère le nom d'utilisateur.
  static Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUsername);
  }

  /// Enregistre le nom d'utilisateur.
  static Future<void> setUsername(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUsername, name);
  }

  /// Récupère la couleur de l'utilisateur (format hex).
  static Future<int?> getUserColorValue() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyUserColor);
  }

  /// Enregistre la couleur de l'utilisateur.
  static Future<void> setUserColorValue(int colorValue) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyUserColor, colorValue);
  }

  /// Enregistre les résultats d'une partie et met à jour le profil.
  static Future<void> saveQuizResult(QuizResult result) async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Incrémenter le nombre de parties
    int games = prefs.getInt(_keyGames) ?? 0;
    await prefs.setInt(_keyGames, games + 1);

    // 2. Calculer et ajouter les pièces (1 pièce par 10 points)
    int currentCoins = prefs.getInt(_keyCoins) ?? 0;
    int earnedCoins = result.score ~/ 10;
    await prefs.setInt(_keyCoins, currentCoins + earnedCoins);

    // 3. Calculer et ajouter l'XP (1 XP par 5 points)
    int currentXP = prefs.getInt(_keyXP) ?? 0;
    int earnedXP = result.score ~/ 5;
    await prefs.setInt(_keyXP, currentXP + earnedXP);
  }

  /// Récupère toutes les statistiques du profil.
  static Future<Map<String, int>> getStats() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'games': prefs.getInt(_keyGames) ?? 0,
      'coins': prefs.getInt(_keyCoins) ?? 0,
      'xp': prefs.getInt(_keyXP) ?? 0,
    };
  }

  /// Réinitialise la progression (utile pour le debug).
  static Future<void> resetStats() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
