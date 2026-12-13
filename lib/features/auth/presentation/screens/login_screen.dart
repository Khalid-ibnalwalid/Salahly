import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salahly/core/theme/app_colors.dart';
import 'package:salahly/core/utils/phone.dart';
import 'package:salahly/core/widgets/auth_hero.dart';
import 'package:salahly/core/widgets/common.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _ctrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final phone = normalizeEgyptPhone(_ctrl.text);
    if (!RegExp(r'^\+201[0125]\d{8}$').hasMatch(phone)) {
      setState(() => _error = 'اكتب رقم موبايل مصري صحيح');
      return;
    }
    setState(() => _error = null);
    context.read<AuthCubit>().sendCode(phone);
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
                AuthHero(
                  height: 300,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(Icons.build_rounded, size: 32, color: AppColors.teal),
                      ),
                      const SizedBox(height: 12),
                      const Text('أهلاً بيك في صلحلي',
                          style: TextStyle(
                              fontSize: 28, fontWeight: FontWeight.w800, color: Colors.white)),
                      const Text('سجّل دخولك واطلب فني في دقائق',
                          style: TextStyle(fontSize: 15, color: AppColors.mist)),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('رقم الموبايل',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: TextField(
                          controller: _ctrl,
                          keyboardType: TextInputType.phone,
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]'))],
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                          onSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            hintText: '10 1234 5678',
                            errorText: _error,
                            prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                            prefixIcon: Padding(
                              padding: const EdgeInsets.only(left: 16, right: 12),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Text('+20',
                                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                                  const SizedBox(width: 12),
                                  Container(width: 1, height: 24, color: AppColors.line),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      PrimaryButton(label: 'إرسال كود التأكيد', loading: loading, onPressed: _submit),
                      const SizedBox(height: 20),
                      const Center(
                        child: Text('بالمتابعة أنت توافق على الشروط وسياسة الخصوصية',
                            style: TextStyle(fontSize: 12, color: AppColors.grey)),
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