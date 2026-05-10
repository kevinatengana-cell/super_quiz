// lib/widgets/brutalist_card.dart
// Composants visuels réutilisables — style Neo-Brutaliste Jovial.
// Toute l'UI est construite à partir de ces briques.

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Carte avec bordure noire épaisse et ombre portée dure.
class BrutalistCard extends StatelessWidget {
  final Widget child;
  final Color color;
  final double borderRadius;
  final EdgeInsets padding;
  final double shadowOffset;
  final VoidCallback? onTap;

  const BrutalistCard({
    super.key,
    required this.child,
    this.color = AppColors.white,
    this.borderRadius = AppTheme.borderRadius,
    this.padding = const EdgeInsets.all(20),
    this.shadowOffset = AppTheme.shadowOffset,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: AppColors.black,
            width: AppTheme.strokeWidth,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black,
              offset: Offset(shadowOffset, shadowOffset),
              blurRadius: 0,
            ),
          ],
        ),
        padding: padding,
        child: child,
      ),
    );
  }
}

/// Bouton Neo-Brutaliste avec animation d'enfoncement au tap.
class BrutalistButton extends StatefulWidget {
  final String label;
  final Color color;
  final VoidCallback? onTap;
  final double borderRadius;
  final TextStyle? textStyle;
  final Widget? icon;
  final bool isFullWidth;

  const BrutalistButton({
    super.key,
    required this.label,
    this.color = AppColors.superQuiz,
    this.onTap,
    this.borderRadius = 14,
    this.textStyle,
    this.icon,
    this.isFullWidth = true,
  });

  @override
  State<BrutalistButton> createState() => _BrutalistButtonState();
}

class _BrutalistButtonState extends State<BrutalistButton>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final offsetVal = _pressed ? 0.0 : AppTheme.shadowOffset;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOut,
        width: widget.isFullWidth ? double.infinity : null,
        transform: Matrix4.translationValues(
          _pressed ? offsetVal : 0,
          _pressed ? offsetVal : 0,
          0,
        ),
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(
            color: AppColors.black,
            width: AppTheme.strokeWidth,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black,
              offset: Offset(offsetVal, offsetVal),
              blurRadius: 0,
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          mainAxisSize: widget.isFullWidth
              ? MainAxisSize.max
              : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (widget.icon != null) ...[
              widget.icon!,
              const SizedBox(width: 10),
            ],
            Text(
              widget.label,
              style:
                  widget.textStyle ??
                  const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppColors.black,
                    letterSpacing: 0.5,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Carte de mode de jeu — grande, colorée, avec emoji.
class ModeCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final String emoji;
  final Color color;
  final VoidCallback onTap;

  const ModeCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.color,
    required this.onTap,
  });

  @override
  State<ModeCard> createState() => _ModeCardState();
}

class _ModeCardState extends State<ModeCard>
    with SingleTickerProviderStateMixin {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final offsetVal = _pressed ? 0.0 : AppTheme.shadowOffset;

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
          _pressed ? offsetVal : 0,
          _pressed ? offsetVal : 0,
          0,
        ),
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(AppTheme.borderRadius),
          border: Border.all(
            color: AppColors.black,
            width: AppTheme.strokeWidth,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.black,
              offset: Offset(offsetVal, offsetVal),
              blurRadius: 0,
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.black, width: 2),
              ),
              alignment: Alignment.center,
              child: Text(widget.emoji, style: const TextStyle(fontSize: 32)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                      color: AppColors.black,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.black.withOpacity(0.65),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_rounded,
              color: AppColors.black,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

/// Bouton de réponse pour l'écran quiz.
class AnswerButton extends StatelessWidget {
  final String label;
  final AnswerState state;
  final VoidCallback? onTap;

  const AnswerButton({
    super.key,
    required this.label,
    this.state = AnswerState.idle,
    this.onTap,
  });

  Color get _color {
    switch (state) {
      case AnswerState.idle:
        return AppColors.white;
      case AnswerState.correct:
        return AppColors.correct;
      case AnswerState.wrong:
        return AppColors.wrong;
      case AnswerState.revealed:
        return AppColors.greyLight;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: state == AnswerState.idle ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: _color,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.black, width: 2.5),
          boxShadow: state == AnswerState.idle
              ? [
                  const BoxShadow(
                    color: AppColors.black,
                    offset: Offset(3, 3),
                    blurRadius: 0,
                  ),
                ]
              : [],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: state == AnswerState.wrong
                      ? AppColors.white
                      : AppColors.black,
                ),
              ),
            ),
            if (state == AnswerState.correct)
              const Icon(Icons.check_circle_rounded, color: AppColors.white),
            if (state == AnswerState.wrong)
              const Icon(Icons.cancel_rounded, color: AppColors.white),
          ],
        ),
      ),
    );
  }
}

enum AnswerState { idle, correct, wrong, revealed }

/// Barre de progression Neo-Brutaliste.
class BrutalistProgressBar extends StatelessWidget {
  final int current;
  final int total;
  final Color color;

  const BrutalistProgressBar({
    super.key,
    required this.current,
    required this.total,
    this.color = AppColors.superQuiz,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final progress = current / total;
        return Container(
          height: 20,
          decoration: BoxDecoration(
            color: AppColors.greyLight,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.black, width: 2),
          ),
          child: Stack(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOut,
                width: constraints.maxWidth * progress,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Badge score / coins en haut de l'écran quiz.
class ScoreBadge extends StatelessWidget {
  final int score;
  final Color color;

  const ScoreBadge({
    super.key,
    required this.score,
    this.color = AppColors.superQuiz,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.black, width: 2.5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.black,
            offset: Offset(3, 3),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('⭐', style: TextStyle(fontSize: 16)),
          const SizedBox(width: 6),
          Text(
            '$score pts',
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 15,
              color: AppColors.black,
            ),
          ),
        ],
      ),
    );
  }
}
