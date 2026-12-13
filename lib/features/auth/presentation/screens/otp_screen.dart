import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salahly/core/theme/app_colors.dart';
import 'package:salahly/core/widgets/auth_hero.dart';
import 'package:salahly/core/widgets/common.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.phone});
  final String phone;
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const _len = 6;
  final _ctrl = TextEditingController();
  final _focus = FocusNode();
  Timer? _timer;
  int _left = 60;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _left = 60;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        _left--;
        if (_left <= 0) t.cancel();
      });
    });
  }

  void _submit() {
    if (_ctrl.text.length == _len) {
      FocusScope.of(context).unfocus();
      context.read<AuthCubit>().verifyCode(_ctrl.text);
    }
  }

  Widget _boxes() {
    final text = _ctrl.text;
    return GestureDetector(
      onTap: () => _focus.requestFocus(),
      child: Stack(
        children: [
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(_len, (i) {
                final active = i == text.length && text.length < _len;
                return Container(
                  width: 48,
                  height: 60,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: active ? AppColors.teal : AppColors.line,
                      width: active ? 2.5 : 1.5,
                    ),
                  ),
                  child: Text(i < text.length ? text[i] : '',
                      style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                );
              }),
            ),
          ),
          // حقل الإدخال الحقيقي مخفي فوق الصناديق
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: _ctrl,
                focusNode: _focus,
                autofocus: true,
                keyboardType: TextInputType.number,
                maxLength: _len,
                enableInteractiveSelection: false,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(counterText: ''),
                onChanged: (v) {
                  setState(() {});
                  if (v.length == _len) _submit();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mm = '00:${_left.toString().padLeft(2, '0')}';
    return Scaffold(
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, s) {
          if (s is CodeSent) setState(_startTimer);
          if (s is AuthFailure) {
            _ctrl.clear();
            setState(() {});
            _focus.requestFocus();
            showError(context, s.message);
          }
        },
        builder: (context, s) {
          final loading = s is AuthLoading;
          return SingleChildScrollView(
            child: Column(
              children: [
                AuthHero(
                  height: 250,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => context.read<AuthCubit>().backToLogin(),
                          child: const Padding(
                            padding: EdgeInsets.all(12),
                            child: Icon(Icons.arrow_back_rounded, color: AppColors.teal),
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('أدخل كود التأكيد',
                              style: TextStyle(
                                  fontSize: 30, fontWeight: FontWeight.w800, color: Colors.white)),
                          Text('بعتنالك كود من 6 أرقام على \u202A${widget.phone}\u202C',
                              style: const TextStyle(fontSize: 14, color: AppColors.mist)),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
                  child: Column(
                    children: [
                      _boxes(),
                      const SizedBox(height: 24),
                      if (_left > 0)
                        Text('إعادة الإرسال بعد $mm',
                            style: const TextStyle(fontSize: 14, color: AppColors.grey))
                      else
                        TextButton(
                          onPressed: loading
                              ? null
                              : () => context.read<AuthCubit>().sendCode(widget.phone, resend: true),
                          child: const Text('إعادة إرسال الكود',
                              style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.teal)),
                        ),
                      const SizedBox(height: 16),
                      PrimaryButton(
                        label: 'تأكيد',
                        loading: loading,
                        onPressed: _ctrl.text.length == _len ? _submit : null,
                      ),
                      if (kDebugMode && const bool.fromEnvironment('USE_EMULATOR')) ...[
                        const SizedBox(height: 20),
                        const Text(
                          'وضع التطوير: الكود بيظهر في terminal الـ Emulators أو في localhost:4000',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, color: AppColors.grey),
                        ),
                      ],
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