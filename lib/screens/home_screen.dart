// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/brutalist_card.dart';
import 'escale_screen.dart';
import 'specialiste_screen.dart';
import 'quiz_screen.dart';
import '../models/question.dart';
import '../services/data_service.dart';
import '../services/profile_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _games = 0;
  int _coins = 0;
  int _xp = 0;
  String _username = '';
  Color _userColor = AppColors.purple;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final stats = await ProfileService.getStats();
    final name = await ProfileService.getUsername();
    final colorVal = await ProfileService.getUserColorValue();
    
    if (mounted) {
      setState(() {
        _games = stats['games'] ?? 0;
        _coins = stats['coins'] ?? 0;
        _xp = stats['xp'] ?? 0;
        _username = name ?? '';
        if (colorVal != null) {
          _userColor = Color(colorVal);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 32),
              _buildStatsRow(),
              const SizedBox(height: 32),
              _buildSectionTitle('Choisir un mode'),
              const SizedBox(height: 16),
              _buildModeCards(context),
              const SizedBox(height: 32),
              _buildBottomBanner(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '🌍 Super',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.black.withOpacity(0.5),
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                'QUIZ',
                style: GoogleFonts.poppins(
                  fontSize: 52,
                  fontWeight: FontWeight.w900,
                  color: AppColors.black,
                  height: 0.9,
                  letterSpacing: -2,
                ),
              ),
            ],
          ),
        ),
        BrutalistCard(
          color: _userColor,
          padding: const EdgeInsets.all(12),
          borderRadius: 16,
          child: Text(
            _username.isNotEmpty ? _username[0].toUpperCase() : '👤',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: AppColors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        _StatChip(
            label: '$_games', sublabel: 'Parties', color: AppColors.superQuiz),
        const SizedBox(width: 12),
        _StatChip(label: '$_coins', sublabel: 'Coins', color: AppColors.escale),
        const SizedBox(width: 12),
        _StatChip(label: '$_xp', sublabel: 'XP', color: AppColors.specialiste),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        color: AppColors.black,
      ),
    );
  }

  Widget _buildModeCards(BuildContext context) {
    return Column(
      children: [
        // ── Super Quiz ──
        ModeCard(
          title: 'Super Quiz',
          subtitle: 'Culture générale · Afrique & Monde',
          emoji: '🏆',
          color: AppColors.superQuiz,
          onTap: () async {
            // Utilisation de la nouvelle méthode équilibrée 10/10/5
            final balancedQuestions = await DataService.loadSuperQuizBalanced();

            if (context.mounted) {
              await Navigator.push(
                context,
                _slideRoute(
                  QuizScreen(
                    questions: balancedQuestions,
                    mode: QuizMode.superQuiz,
                    contextLabel: 'Super Quiz',
                    accentColor: AppColors.superQuiz,
                  ),
                ),
              );
              _loadStats(); // Recharge les stats après le retour du quiz
            }
          },
        ),
        const SizedBox(height: 14),

        // ── Escales ──
        ModeCard(
          title: 'Escales',
          subtitle: 'Voyage pays par pays',
          emoji: '✈️',
          color: AppColors.escale,
          onTap: () async {
            await Navigator.push(context, _slideRoute(const EscaleScreen()));
            _loadStats();
          },
        ),
        const SizedBox(height: 14),

        // ── Spécialiste ──
        ModeCard(
          title: 'Spécialiste',
          subtitle: 'Teste ton expertise par domaine',
          emoji: '🎓',
          color: AppColors.specialiste,
          onTap: () async {
            await Navigator.push(
                context, _slideRoute(const SpecialisteScreen()));
            _loadStats();
          },
        ),
      ],
    );
  }

  Widget _buildBottomBanner() {
    return BrutalistCard(
      color: AppColors.navy,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          const Text('🚀', style: TextStyle(fontSize: 36)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nouveaux défis bientôt !',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: AppColors.white,
                  ),
                ),
                Text(
                  'Rush, Versus & plus encore',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.white.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PageRoute _slideRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, animation, __) => page,
      transitionsBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          ),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String sublabel;
  final Color color;

  const _StatChip({
    required this.label,
    required this.sublabel,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: BrutalistCard(
        color: color,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        shadowOffset: 3,
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 22,
                color: AppColors.black,
              ),
            ),
            Text(
              sublabel,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.black.withOpacity(0.6),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
