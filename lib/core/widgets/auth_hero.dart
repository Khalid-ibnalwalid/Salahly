import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AuthHero extends StatelessWidget {
  const AuthHero({super.key, required this.height, required this.child});
  final double height;
  final Widget child;

  Widget _circle(double d, {bool ring = false}) => Container(
        width: d,
        height: d,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ring ? null : Colors.white.withValues(alpha: .08),
          border: ring
              ? Border.all(color: Colors.white.withValues(alpha: .22), width: 1.5)
              : null,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(52)),
      child: Container(
        height: height,
        width: double.infinity,
        color: AppColors.teal,
        child: Stack(
          children: [
            Positioned(top: -120, left: -60, child: _circle(300)),
            Positioned(bottom: -80, right: -60, child: _circle(200)),
            Positioned(top: -210, right: -150, child: _circle(420, ring: true)),
            Positioned.fill(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 16, 28, 24),
                  child: child,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}