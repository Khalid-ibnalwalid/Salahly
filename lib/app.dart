import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:salahly/core/models/enums.dart';
import 'package:salahly/features/technician/presentation/screens/technician_shell.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/cubit/auth_state.dart';
import 'features/auth/presentation/screens/splash_screen.dart';
import 'features/auth/presentation/screens/complete_profile_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/otp_screen.dart';


class SalahlyApp extends StatelessWidget {
  const SalahlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider(
      create: (_) => AuthRepository(),
      child: BlocProvider(
        create: (ctx) => AuthCubit(ctx.read<AuthRepository>())..checkSession(),
        child: MaterialApp(
          title: 'صلحلي',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          locale: const Locale('ar', 'EG'),
          supportedLocales: const [Locale('ar', 'EG')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const AuthGate(),
        ),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthState>(
      buildWhen: (_, s) => s is! AuthFailure && s is! AuthLoading,
      builder: (context, s) => switch (s) {
        Unauthenticated() => const LoginScreen(),
        CodeSent(:final phone) => OtpScreen(phone: phone),
        NeedsProfile() => const CompleteProfileScreen(),
        Authenticated(:final user) => user.role == UserRole.technician
    ? TechnicianShell(key: ValueKey(user.uid), user: user)
    : _HomePlaceholder('أهلاً ${user.name} (${user.role.name})'),
        _ => const SplashScreen(),
      },
    );
  }
}

class _HomePlaceholder extends StatelessWidget {
  const _HomePlaceholder(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => context.read<AuthCubit>().signOut(),
              child: const Text('تسجيل الخروج'),
            ),
          ],
        ),
      ),
    );
  }
}