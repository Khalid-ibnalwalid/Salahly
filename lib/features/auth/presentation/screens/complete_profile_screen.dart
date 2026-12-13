import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salahly/core/models/enums.dart';
import 'package:salahly/core/models/service_labels.dart';
import 'package:salahly/core/theme/app_colors.dart';
import 'package:salahly/core/widgets/auth_hero.dart';
import 'package:salahly/core/widgets/common.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});
  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _name = TextEditingController();
  UserRole _role = UserRole.customer;
  final Set<ServiceType> _specs = {};

  bool get _ok =>
      _name.text.trim().length >= 2 &&
      (_role == UserRole.customer || _specs.isNotEmpty);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    context.read<AuthCubit>().completeProfile(
          name: _name.text.trim(),
          role: _role,
          specialties: _role == UserRole.technician ? _specs.toList() : const [],
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, s) {
          if (s is AuthFailure) showError(context, s.message);
        },
        builder: (context, s) {
          final loading = s is AuthLoading;
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              children: [
                const AuthHero(
                  height: 200,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('كمّل بياناتك',
                          style: TextStyle(
                              fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white)),
                      Text('خطوة أخيرة وتبدأ تستخدم التطبيق',
                          style: TextStyle(fontSize: 14, color: AppColors.mist)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('الاسم بالكامل',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _name,
                        textInputAction: TextInputAction.done,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(hintText: 'محمود السيد'),
                      ),
                      const SizedBox(height: 24),
                      const Text('أنت…',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _RoleCard(
                              title: 'عميل',
                              subtitle: 'محتاج فني',
                              icon: Icons.person_outline_rounded,
                              selected: _role == UserRole.customer,
                              onTap: () => setState(() => _role = UserRole.customer),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _RoleCard(
                              title: 'فني',
                              subtitle: 'بقدم خدماتي',
                              icon: Icons.build_outlined,
                              selected: _role == UserRole.technician,
                              onTap: () => setState(() => _role = UserRole.technician),
                            ),
                          ),
                        ],
                      ),
                      if (_role == UserRole.technician) ...[
                        const SizedBox(height: 24),
                        const Text('تخصصك (اختار واحد أو أكتر)',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: ServiceType.values.map((t) {
                            final sel = _specs.contains(t);
                            return GestureDetector(
                              onTap: () => setState(() => sel ? _specs.remove(t) : _specs.add(t)),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: sel ? AppColors.teal : Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(color: sel ? AppColors.teal : AppColors.line),
                                ),
                                child: Text(t.label,
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: sel ? Colors.white : AppColors.ink)),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                      const SizedBox(height: 32),
                      PrimaryButton(
                        label: 'ابدأ الآن',
                        loading: loading,
                        onPressed: _ok ? _submit : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String title, subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? AppColors.teal : AppColors.line,
            width: selected ? 2.5 : 1.5,
          ),
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 23,
              backgroundColor: selected ? AppColors.teal : AppColors.tealSoft,
              child: Icon(icon, color: selected ? Colors.white : AppColors.teal),
            ),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
          ],
        ),
      ),
    );
  }
}