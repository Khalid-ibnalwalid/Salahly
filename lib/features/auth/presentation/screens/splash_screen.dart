import 'package:flutter/material.dart';
import 'package:salahly/core/theme/app_colors.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.teal,
      body: Stack(
        children: [
          for (final d in [640.0, 480.0, 320.0])
            Center(
              child: Container(
                width: d,
                height: d,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: .12), width: 1.5),
                ),
              ),
            ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Icon(Icons.build_rounded, size: 48, color: AppColors.teal),
                ),
                const SizedBox(height: 28),
                Text('صلحلي',
    style: const TextStyle(
        fontSize: 56, fontWeight: FontWeight.w900, color: Colors.white, height: 1.2)),
                const Text('فني موثوق لحد باب بيتك',
                    style:  TextStyle(fontSize: 17, color: AppColors.mist)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}