// lib/widgets/app_back_button.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: GestureDetector(
        onTap: () => Navigator.pop(context),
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
              )
            ],
          ),
          child: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.black,
            size: 20,
          ),
        ),
      ),
    );
  }
}
