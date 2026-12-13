import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salahly/core/models/user_model.dart';
import 'package:salahly/core/widgets/app_bottom_nav.dart';
import 'package:salahly/features/technician/presentation/profile_screen.dart';
import '../../data/technician_repository.dart';
import '../cubit/technician_home_cubit.dart';
import 'technician_home_screen.dart';

class TechnicianShell extends StatefulWidget {
  const TechnicianShell({super.key, required this.user});
  final UserModel user;

  @override
  State<TechnicianShell> createState() => _TechnicianShellState();
}

class _TechnicianShellState extends State<TechnicianShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TechnicianHomeCubit(TechnicianRepository(), widget.user.uid),
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            TechnicianHomeScreen(user: widget.user),
            const Center(child: Text('الطلب الحالي — قريبًا', style: TextStyle(fontSize: 18))),
            ProfileScreen(user: widget.user),
          ],
        ),
        bottomNavigationBar: AppBottomNav(
          index: _index,
          onTap: (i) => setState(() => _index = i),
          items: const [
            NavItem('الرئيسية', Icons.home_outlined),
            NavItem('الطلب الحالي', Icons.build_outlined),
            NavItem('حسابي', Icons.person_outline_rounded),
          ],
        ),
      ),
    );
  }
}