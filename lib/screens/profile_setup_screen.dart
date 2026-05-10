// lib/screens/profile_setup_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/brutalist_card.dart';
import '../services/profile_service.dart';
import 'home_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSave() async {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entre ton nom pour commencer !')),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Sélection d'une couleur aléatoire parmi une palette néo-brutaliste
    final colors = [
      const Color(0xFF9B5DE5).value, // Purple
      const Color(0xFFF15BB5).value, // Pink
      const Color(0xFF00BBF9).value, // Blue
      const Color(0xFF00F5D4).value, // Teal
      const Color(0xFFFEE440).value, // Yellow
      const Color(0xFFFF9F1C).value, // Orange
      const Color(0xFFFF4D4D).value, // Red
    ];
    final randomColor = (colors..shuffle()).first;

    await ProfileService.setUsername(name);
    await ProfileService.setUserColorValue(randomColor);
    
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('👋', style: TextStyle(fontSize: 50)),
              const SizedBox(height: 20),
              Text(
                'Bienvenue dans\nSuper Quiz !',
                style: GoogleFonts.poppins(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: AppColors.black,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Comment devons-nous t\'appeler ?',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: AppColors.black.withOpacity(0.6),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 40),
              
              // Input Field in Brutalist Style
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.black, width: 3),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.black,
                      offset: Offset(4, 4),
                      blurRadius: 0,
                    )
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.black,
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Ton pseudo...',
                  ),
                  onSubmitted: (_) => _onSave(),
                ),
              ),
              
              const SizedBox(height: 40),
              
              if (_isLoading)
                const Center(child: CircularProgressIndicator(color: AppColors.black))
              else
                BrutalistButton(
                  label: 'COMMENCER',
                  color: AppColors.specialiste,
                  onTap: _onSave,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
