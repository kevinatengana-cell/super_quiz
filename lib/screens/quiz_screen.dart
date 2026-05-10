// lib/screens/quiz_screen.dart
// Écran de jeu principal — partagé par les 3 modes.
// Scalable : ajouter un mode ne nécessite que de passer les bons paramètres.

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/brutalist_card.dart';
import '../models/question.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  final List<Question> questions;
  final QuizMode mode;
  final String contextLabel;
  final Color accentColor;

  const QuizScreen({
    super.key,
    required this.questions,
    required this.mode,
    required this.contextLabel,
    required this.accentColor,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen>
    with SingleTickerProviderStateMixin {
  late List<Question> _shuffled;
  int _currentIndex = 0;
  int _score = 0;
  int _correctCount = 0;
  int? _selectedIndex; // null = pas encore répondu
  bool _showExplanation = false;
  bool _answered = false;
  Timer? _nextTimer;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  static const Duration _nextDelay = Duration(milliseconds: 1800);

  @override
  void initState() {
    super.initState();
    _shuffled = [...widget.questions]..shuffle();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = Tween(begin: 0.0, end: 1.0).animate(_shakeController);
  }

  @override
  void dispose() {
    _nextTimer?.cancel();
    _shakeController.dispose();
    super.dispose();
  }

  Question get _current => _shuffled[_currentIndex];
  int get _total => _shuffled.length;

  void _onAnswer(int index) {
    if (_answered) return;

    setState(() {
      _selectedIndex = index;
      _answered = true;
    });

    final isCorrect = _current.isCorrect(index);

    if (isCorrect) {
      setState(() {
        _score += _current.points;
        _correctCount++;
      });
    } else {
      _shakeController.forward(from: 0);
    }

    // Afficher l'explication brièvement puis passer
    _nextTimer = Timer(const Duration(milliseconds: 600), () {
      if (mounted) setState(() => _showExplanation = true);
    });

    _nextTimer = Timer(_nextDelay, _goNext);
  }

  void _goNext() {
    _nextTimer?.cancel();
    if (_currentIndex < _total - 1) {
      setState(() {
        _currentIndex++;
        _selectedIndex = null;
        _answered = false;
        _showExplanation = false;
      });
    } else {
      _goToResults();
    }
  }

  void _goToResults() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => ResultScreen(
          result: QuizResult(
            score: _score,
            totalQuestions: _total,
            correctAnswers: _correctCount,
            mode: widget.mode,
            contextLabel: widget.contextLabel,
          ),
          accentColor: widget.accentColor,
        ),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }


  AnswerState _stateFor(int index) {
    if (!_answered) return AnswerState.idle;
    if (index == _current.correctIndex) return AnswerState.correct;
    if (index == _selectedIndex) return AnswerState.wrong;
    return AnswerState.revealed;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: _buildBackButton(),
        title: Text(widget.contextLabel),
        actions: [ScoreBadge(score: _score, color: widget.accentColor)],
        actionsPadding: const EdgeInsets.only(right: 16),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 8),
              // Progression
              Row(
                children: [
                  Text(
                    '${_currentIndex + 1} / $_total',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: BrutalistProgressBar(
                      current: _currentIndex + 1,
                      total: _total,
                      color: widget.accentColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Carte Question
              _buildQuestionCard(),
              const SizedBox(height: 16),

              // Boutons réponses
              ..._buildAnswerButtons(),

              const SizedBox(height: 16),

              // Explication
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _showExplanation
                    ? _buildExplanationCard()
                    : const SizedBox(height: 0),
              ),

              const Spacer(),

              // Bouton Passer (visible après réponse)
              if (_answered)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: BrutalistButton(
                    label: _currentIndex < _total - 1
                        ? 'Question suivante →'
                        : 'Voir les résultats 🏆',
                    color: widget.accentColor,
                    onTap: _goNext,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionCard() {
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        final shake = _answered && _selectedIndex != _current.correctIndex
            ? 4 *
                  (_shakeAnimation.value > 0.5
                      ? 1 - _shakeAnimation.value
                      : _shakeAnimation.value)
            : 0.0;
        return Transform.translate(offset: Offset(shake * 8, 0), child: child);
      },
      child: BrutalistCard(
        color: widget.accentColor.withOpacity(0.15),
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _DifficultyBadge(difficulty: _current.difficulty),
                const SizedBox(width: 8),
                _CategoryTag(label: _current.category),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              _current.text,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w800,
                fontSize: 18,
                color: AppColors.black,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildAnswerButtons() {
    return List.generate(_current.choices.length, (i) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: AnswerButton(
          label: _current.choices[i],
          state: _stateFor(i),
          onTap: () => _onAnswer(i),
        ),
      );
    });
  }

  Widget _buildExplanationCard() {
    return BrutalistCard(
      key: const ValueKey('explanation'),
      color: AppColors.navy,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('💡', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _current.explanation,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.white,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackButton() {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: GestureDetector(
        onTap: () => _showQuitDialog(),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.white,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.black, width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: AppColors.black,
                offset: Offset(2, 2),
                blurRadius: 0,
              ),
            ],
          ),
          child: const Icon(
            Icons.close_rounded,
            color: AppColors.black,
            size: 20,
          ),
        ),
      ),
    );
  }

  void _showQuitDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.borderRadius),
          side: const BorderSide(color: AppColors.black, width: 3),
        ),
        title: const Text(
          'Quitter la partie ?',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        content: const Text('Ton score sera perdu.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continuer'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text(
              'Quitter',
              style: TextStyle(color: AppColors.wrong),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Widgets accessoires ──

class _DifficultyBadge extends StatelessWidget {
  final Difficulty difficulty;
  const _DifficultyBadge({required this.difficulty});

  String get _label {
    switch (difficulty) {
      case Difficulty.easy:
        return '🟢 Facile';
      case Difficulty.medium:
        return '🟡 Moyen';
      case Difficulty.hard:
        return '🔴 Difficile';
    }
  }

  Color get _color {
    switch (difficulty) {
      case Difficulty.easy:
        return const Color(0xFFE8F5E9);
      case Difficulty.medium:
        return const Color(0xFFFFFDE7);
      case Difficulty.hard:
        return const Color(0xFFFFEBEE);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.black, width: 1.5),
      ),
      child: Text(
        _label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _CategoryTag extends StatelessWidget {
  final String label;
  const _CategoryTag({required this.label});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.greyLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.black, width: 1.5),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
