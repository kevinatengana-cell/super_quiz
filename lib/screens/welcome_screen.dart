// lib/screens/welcome_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/brutalist_card.dart';
import 'home_screen.dart';
import 'profile_setup_screen.dart';
import '../services/profile_service.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _floatingAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _floatingAnim = Tween<double>(begin: 0, end: 15).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Stack(
          children: [
            // Floating background shapes for extra "wow"
            Positioned(
              top: -50,
              right: -50,
              child: _buildDecorativeCircle(AppColors.superQuiz, 150),
            ),
            Positioned(
              bottom: 100,
              left: -30,
              child: _buildDecorativeCircle(AppColors.escale, 100),
            ),
            Positioned(
              top: 200,
              left: 40,
              child: _buildDecorativeCircle(
                  AppColors.specialiste.withOpacity(0.3), 60),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),

                  // Animated Logo/Icon
                  AnimatedBuilder(
                    animation: _floatingAnim,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(0, -_floatingAnim.value),
                        child: child,
                      );
                    },
                    child: Hero(
                      tag: 'app_logo',
                      child: const BrutalistCard(
                        color: AppColors.white,
                        padding: EdgeInsets.all(30),
                        borderRadius: 30,
                        shadowOffset: 12,
                        child: Text(
                          '🌍',
                          style: TextStyle(fontSize: 80),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 60),

                  // Title
                  Text(
                    'SUPER',
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: AppColors.black.withOpacity(0.6),
                      letterSpacing: 8,
                    ),
                  ),
                  Text(
                    'QUIZ',
                    style: GoogleFonts.poppins(
                      fontSize: 84,
                      fontWeight: FontWeight.w900,
                      color: AppColors.black,
                      height: 0.8,
                      letterSpacing: -4,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Tagline
                  BrutalistCard(
                    color: AppColors.navy,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    borderRadius: 12,
                    shadowOffset: 4,
                    child: Text(
                      'DEVENEZ INCOLLABLE!',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.white,
                        letterSpacing: 1,
                      ),
                    ),
                  ),

                  const Spacer(),

                  // Main Action
                  BrutalistButton(
                    label: 'C\'EST PARTI !',
                    color: AppColors.superQuiz,
                    onTap: () => _navigateToHome(context),
                    textStyle: GoogleFonts.poppins(
                      fontWeight: FontWeight.w900,
                      fontSize: 22,
                      color: AppColors.black,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Footer info
                  Text(
                    'Édition 2024',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black.withOpacity(0.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDecorativeCircle(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.black, width: 2),
      ),
    );
  }

  void _navigateToHome(BuildContext context) async {
    final username = await ProfileService.getUsername();
    
    if (!context.mounted) return;

    final Widget nextScreen = (username == null || username.isEmpty)
        ? const ProfileSetupScreen()
        : const HomeScreen();

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => nextScreen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.9, end: 1.0).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
              ),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }
}
