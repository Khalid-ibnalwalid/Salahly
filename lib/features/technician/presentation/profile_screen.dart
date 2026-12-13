import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salahly/core/models/enums.dart';
import 'package:salahly/core/models/user_model.dart';
import 'package:salahly/core/theme/app_colors.dart';
import 'package:salahly/core/widgets/auth_hero.dart';
import 'package:salahly/features/auth/presentation/cubit/auth_cubit.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.user});
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final role = user.role == UserRole.technician ? 'فني' : 'عميل';
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        AuthHero(
          height: 236,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.coral,
                    child: Text(user.name.isEmpty ? '؟' : user.name[0],
                        style: const TextStyle(
                            fontSize: 36, fontWeight: FontWeight.w700, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 10),
                Text(user.name,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(user.phone,
                      style: const TextStyle(fontSize: 14, color: AppColors.mist)),
                ),
                Text(role, style: const TextStyle(fontSize: 12, color: AppColors.mist)),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
          child: Column(
            children: [
              const _MenuItem('بياناتي الشخصية', Icons.person_outline_rounded),
              const _MenuItem('الإشعارات', Icons.notifications_none_rounded),
              const _MenuItem('المساعدة والدعم', Icons.help_outline_rounded),
              _MenuItem('تسجيل الخروج', Icons.logout_rounded,
                  danger: true, onTap: () => context.read<AuthCubit>().signOut()),
            ],
          ),
        ),
      ],
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem(this.title, this.icon, {this.danger = false, this.onTap});
  final String title;
  final IconData icon;
  final bool danger;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.red : AppColors.ink;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
                color: AppColors.teal.withValues(alpha: .08),
                blurRadius: 20,
                offset: const Offset(0, 6)),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: danger ? AppColors.coralSoft : AppColors.tealSoft,
              child: Icon(icon, size: 22, color: danger ? AppColors.red : AppColors.teal),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: color)),
            ),
            Icon(Icons.chevron_left_rounded, color: danger ? AppColors.red : AppColors.grey),
          ],
        ),
      ),
    );
  }
}