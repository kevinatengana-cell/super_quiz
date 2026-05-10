// lib/screens/specialiste_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/brutalist_card.dart';
import '../widgets/app_back_button.dart';
import '../models/question.dart';
import 'quiz_screen.dart';
import '../services/data_service.dart';

class SpecialisteScreen extends StatelessWidget {
  const SpecialisteScreen({super.key});

  static final List<_CategoryEntry> _categories = [
    _CategoryEntry(
      id: 'Histoire', // ← doit correspondre au champ "domain" dans le JSON
      name: 'Histoire',
      emoji: '🏛️',
      description: 'Empires, figures, révolutions',
      color: const Color(0xFFF9A825),
    ),
    _CategoryEntry(
      id: 'Sport',
      name: 'Sport',
      emoji: '⚽',
      description: 'Football, athlétisme & plus',
      color: const Color(0xFF66BB6A),
    ),
    _CategoryEntry(
      id: 'Sciences',
      name: 'Sciences',
      emoji: '🔬',
      description: 'Nature, espace, technologie',
      color: const Color(0xFF42A5F5),
    ),
    _CategoryEntry(
      id: 'Culture',
      name: 'Culture',
      emoji: '🎵',
      description: 'Musique, gastronomie, arts',
      color: const Color(0xFFCE93D8),
    ),
    _CategoryEntry(
      id: 'Géographie',
      name: 'Géographie',
      emoji: '🗺️',
      description: 'Capitales, fleuves, reliefs',
      color: const Color(0xFF80DEEA),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(), // ✅ FIX : bon nom
        title: const Text('🎓  Spécialiste'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BrutalistCard(
                color: AppColors.specialiste,
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Text('🧠', style: TextStyle(fontSize: 36)),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Choisis un domaine et prouve que tu es vraiment un expert !',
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
                'Domaines disponibles',
                style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.black),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.95,
                  ),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    return _CategoryCard(
                      category: cat,
                      onTap: cat.isLocked
                          ? () => _showLockedDialog(context, cat)
                          : () => _startCategory(context, cat),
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

  void _startCategory(BuildContext context, _CategoryEntry cat) async {
    final questions = await DataService.loadQuestions(
      modeFilter: 'specialiste',
      categoryFilter: cat.id, // ← correspond au "domain" dans le JSON
    );

    if (context.mounted) {
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (_, animation, __) => QuizScreen(
            questions: questions,
            mode: QuizMode.specialiste,
            contextLabel: cat.name,
            accentColor: cat.color,
          ),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 250),
        ),
      );
    }
  }

  void _showLockedDialog(BuildContext context, _CategoryEntry cat) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.borderRadius),
          side: const BorderSide(color: AppColors.black, width: 3),
        ),
        title: Text('🔒 ${cat.name} verrouillé'),
        content: Text(
          'Gagne des Coins en jouant pour débloquer cette catégorie !',
          style: GoogleFonts.poppins(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:
                const Text('OK', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatefulWidget {
  final _CategoryEntry category;
  final VoidCallback onTap;
  const _CategoryCard({required this.category, required this.onTap});
  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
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
            _pressed ? offset : 0, _pressed ? offset : 0, 0),
        decoration: BoxDecoration(
          color: widget.category.isLocked
              ? AppColors.greyLight
              : widget.category.color,
          borderRadius: BorderRadius.circular(AppTheme.borderRadius),
          border:
              Border.all(color: AppColors.black, width: AppTheme.strokeWidth),
          boxShadow: [
            BoxShadow(
                color: AppColors.black,
                offset: Offset(offset, offset),
                blurRadius: 0)
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.category.emoji,
                    style: const TextStyle(fontSize: 36)),
                if (widget.category.isLocked)
                  const Icon(Icons.lock_rounded,
                      color: AppColors.black, size: 20),
              ],
            ),
            const Spacer(),
            Text(
              widget.category.name,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 18,
                color: widget.category.isLocked
                    ? AppColors.black.withOpacity(0.4)
                    : AppColors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(widget.category.description,
                style: TextStyle(
                    fontSize: 11,
                    color: AppColors.black.withOpacity(0.55),
                    fontWeight: FontWeight.w500),
                maxLines: 2),
            const SizedBox(height: 8),
            const Text('Prêt à tester ?',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.black)),
          ],
        ),
      ),
    );
  }
}

class _CategoryEntry {
  final String id;
  final String name;
  final String emoji;
  final String description;
  final Color color;
  final bool isLocked;
  const _CategoryEntry({
    required this.id,
    required this.name,
    required this.emoji,
    required this.description,
    required this.color,
    this.isLocked = false,
  });
}
