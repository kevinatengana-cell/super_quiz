// lib/screens/escale_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/brutalist_card.dart';
import '../widgets/app_back_button.dart';
import '../models/question.dart';
import 'quiz_screen.dart';
import '../services/data_service.dart';

class EscaleScreen extends StatelessWidget {
  const EscaleScreen({super.key});

  static final List<_EscaleEntry> _escales = [
    _EscaleEntry(
      id: 'cameroun', // ← ID minuscule, correspond au JSON
      name: 'Cameroun',
      emoji: '🇨🇲',
      tagline: 'Afrique en miniature',
      color: const Color(0xFF4FC3F7),
    ),
    _EscaleEntry(
      id: 'senegal',
      name: 'Sénégal',
      emoji: '🇸🇳',
      tagline: 'La Teranga',
      color: const Color(0xFFFFD600),
    ),
    _EscaleEntry(
      id: 'cote_ivoire',
      name: "Côte d'Ivoire",
      emoji: '🇨🇮',
      tagline: 'Pays des Éléphants',
      color: const Color(0xFFFF8A65),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(), // ✅ nom public
        title: const Text('✈️  Escales'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BrutalistCard(
                color: AppColors.escale,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Text('🗺️', style: TextStyle(fontSize: 36)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Choisis ta destination et teste tes connaissances sur ce pays !',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Destinations disponibles',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView.separated(
                  itemCount: _escales.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final escale = _escales[index];
                    return _EscaleCard(
                      escale: escale,
                      onTap: () => _startEscale(context, escale),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _startEscale(BuildContext context, _EscaleEntry escale) async {
    // ✅ FIX : on passe escale.id (ex. "cameroun"), pas escale.name ("Cameroun")
    final questions = await DataService.loadQuestions(
      modeFilter: 'escale',
      countryFilter: escale.id,
    );

    if (questions.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '✈️ Bientôt disponible : pas encore de questions pour ${escale.name}',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            backgroundColor: AppColors.black,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      }
      return;
    }

    if (context.mounted) {
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, animation, __) => QuizScreen(
            questions: questions,
            mode: QuizMode.escale,
            contextLabel: escale.name,
            accentColor: escale.color,
          ),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 250),
        ),
      );
    }
  }
}

// ── Carte Escale ─────────────────────────────────────────────────────────────

class _EscaleCard extends StatefulWidget {
  final _EscaleEntry escale;
  final VoidCallback onTap;
  const _EscaleCard({required this.escale, required this.onTap});

  @override
  State<_EscaleCard> createState() => _EscaleCardState();
}

class _EscaleCardState extends State<_EscaleCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final offset = _pressed ? 0.0 : AppTheme.shadowOffset;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        transform: Matrix4.translationValues(
          _pressed ? offset : 0,
          _pressed ? offset : 0,
          0,
        ),
        decoration: BoxDecoration(
          color: widget.escale.color,
          borderRadius: BorderRadius.circular(AppTheme.borderRadius),
          border:
              Border.all(color: AppColors.black, width: AppTheme.strokeWidth),
          boxShadow: [
            BoxShadow(
                color: AppColors.black,
                offset: Offset(offset, offset),
                blurRadius: 0),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.4),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.black, width: 2),
              ),
              alignment: Alignment.center,
              child: Text(widget.escale.emoji,
                  style: const TextStyle(fontSize: 28)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.escale.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                          color: AppColors.black)),
                  Text(widget.escale.tagline,
                      style: TextStyle(
                          fontSize: 13,
                          color: AppColors.black.withOpacity(0.65),
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 6),
                  const Row(children: [_InfoChip(label: 'Explorer')]),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_rounded, color: AppColors.black),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  const _InfoChip({required this.label});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.black, width: 1.5),
      ),
      child: Text(label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

// ✅ AppBackButton déplacé vers lib/widgets/app_back_button.dart


class _EscaleEntry {
  final String id;
  final String name;
  final String emoji;
  final String tagline;
  final Color color;
  const _EscaleEntry({
    required this.id,
    required this.name,
    required this.emoji,
    required this.tagline,
    required this.color,
  });
}
