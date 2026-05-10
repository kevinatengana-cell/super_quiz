// lib/screens/result_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/brutalist_card.dart';
import '../models/question.dart';
import 'home_screen.dart';

import '../services/profile_service.dart';

class ResultScreen extends StatefulWidget {
  final QuizResult result;
  final Color accentColor;

  const ResultScreen({
    super.key,
    required this.result,
    required this.accentColor,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnim = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _controller.forward();

    // Sauvegarde automatique du résultat
    ProfileService.saveQuizResult(widget.result);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;
    final pct = (result.percentage * 100).round();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            children: [
              // En-tête
              Text(
                'Résultat',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black.withOpacity(0.5),
                ),
              ),
              const SizedBox(height: 24),

              // Trophée animé
              ScaleTransition(
                scale: _scaleAnim,
                child: BrutalistCard(
                  color: widget.accentColor,
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    children: [
                      Text(result.grade, style: const TextStyle(fontSize: 72)),
                      const SizedBox(height: 8),
                      Text(
                        '$pct%',
                        style: GoogleFonts.poppins(
                          fontSize: 48,
                          fontWeight: FontWeight.w900,
                          color: AppColors.black,
                        ),
                      ),
                      Text(
                        _getVerdict(pct),
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Stats
              Row(
                children: [
                  _StatBox(
                    label: 'Score',
                    value: '${result.score}',
                    emoji: '⭐',
                    color: widget.accentColor,
                  ),
                  const SizedBox(width: 12),
                  _StatBox(
                    label: 'Mode',
                    value: _modeLabel(result.mode),
                    emoji: '🎮',
                    color: AppColors.greyLight,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              BrutalistCard(
                color: AppColors.navy,
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _MiniStat(
                      label: 'Questions',
                      value: '${result.totalQuestions}',
                    ),
                    _divider(),
                    _MiniStat(
                      label: 'Coins gagnés',
                      value: '+${result.score ~/ 10} 🪙',
                    ),
                    _divider(),
                    _MiniStat(label: 'XP', value: '+${result.score ~/ 5} ⚡'),
                  ],
                ),
              ),
              const Spacer(),

              // Actions
              BrutalistButton(
                label: 'Rejouer',
                color: widget.accentColor,
                onTap: () => Navigator.pop(context),
                icon: const Text('🔁', style: TextStyle(fontSize: 16)),
              ),
              const SizedBox(height: 12),
              BrutalistButton(
                label: 'Accueil',
                color: AppColors.white,
                onTap: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeScreen()),
                  (_) => false,
                ),
                icon: const Text('🏠', style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getVerdict(int pct) {
    if (pct >= 80) return 'Expert !';
    if (pct >= 60) return 'Très bien !';
    if (pct >= 40) return 'Pas mal !';
    return 'Continue à apprendre !';
  }

  String _modeLabel(QuizMode mode) {
    switch (mode) {
      case QuizMode.superQuiz:
        return 'Super Quiz';
      case QuizMode.escale:
        return 'Escale';
      case QuizMode.specialiste:
        return 'Spécialiste';
    }
  }

  Widget _divider() => Container(
    width: 1.5,
    height: 28,
    color: AppColors.white.withOpacity(0.2),
  );
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final String emoji;
  final Color color;
  const _StatBox({
    required this.label,
    required this.value,
    required this.emoji,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: BrutalistCard(
        color: color,
        padding: const EdgeInsets.all(16),
        shadowOffset: 3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 6),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.black.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            color: AppColors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 10,
            color: AppColors.white.withOpacity(0.5),
          ),
        ),
      ],
    );
  }
}
