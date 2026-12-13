import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salahly/core/models/request_model.dart';
import 'package:salahly/core/models/service_labels.dart';
import 'package:salahly/core/models/status_labels.dart';
import 'package:salahly/core/models/user_model.dart';
import 'package:salahly/core/theme/app_colors.dart';
import 'package:salahly/core/widgets/auth_hero.dart';
import 'package:salahly/core/widgets/common.dart';
import '../cubit/technician_home_cubit.dart';

class TechnicianHomeScreen extends StatelessWidget {
  const TechnicianHomeScreen({super.key, required this.user});
  final UserModel user;

  void _openRequest(BuildContext context, RequestModel r) {
    // شاشة الطلب الوارد هنبنيها في الخطوة الجاية
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('شاشة الطلب الوارد في الخطوة الجاية')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TechnicianHomeCubit, TechnicianHomeState>(
      listenWhen: (p, c) => c.error != null && c.error != p.error,
      listener: (context, s) => showError(context, s.error!),
      builder: (context, s) {
        final tech = s.tech;
        final rating = (tech == null || tech.ratingCount == 0)
            ? '—'
            : tech.ratingAvg.toStringAsFixed(1);
        final jobs = s.todayJobs;

        return ListView(
          padding: EdgeInsets.zero,
          children: [
            SizedBox(
              height: 264,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  AuthHero(
                    height: 232,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _Greeting(user: user),
                        _AvailabilityToggle(
                          online: s.online,
                          onTap: tech == null
                              ? null
                              : () => context.read<TechnicianHomeCubit>().setOnline(!s.online),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 28,
                    right: 28,
                    top: 168,
                    child: Row(
                      children: [
                        Expanded(child: _Stat(value: '${jobs.length}', label: 'طلبات اليوم')),
                        const SizedBox(width: 10),
                        Expanded(child: _Stat(value: rating, label: 'التقييم', highlight: true)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _Stat(
                                value: s.todayEarnings.toStringAsFixed(0), label: 'ج.م أرباح')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (s.loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: CircularProgressIndicator(color: AppColors.teal)),
                    )
                  else ...[
                    if (!s.online)
                      const _InfoCard(
                        icon: Icons.power_settings_new_rounded,
                        title: 'أنت غير متاح حاليًا',
                        subtitle: 'فعّل زر "متاح" عشان تستقبل طلبات جديدة',
                      )
                    else if (s.incoming.isEmpty)
                      const _InfoCard(
                        icon: Icons.radar_rounded,
                        title: 'في انتظار طلبات جديدة',
                        subtitle: 'هتوصلك إشعارات أول ما يظهر طلب قريب منك',
                      )
                    else
                      for (final r in s.incoming)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _IncomingCard(request: r, onTap: () => _openRequest(context, r)),
                        ),
                    const SizedBox(height: 18),
                    const Text('طلبات اليوم',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    if (jobs.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text('مفيش طلبات النهاردة لسه',
                            style: TextStyle(color: AppColors.grey)),
                      )
                    else
                      for (final j in jobs)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _JobCard(request: j),
                        ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.user});
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final first = user.name.trim().split(' ').first;
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: Colors.white,
          child: Text(user.name.isEmpty ? '؟' : user.name[0],
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.teal)),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('أهلاً يا $first',
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
            const Text('استقبل طلبات جديدة قريبة منك',
                style: TextStyle(fontSize: 13, color: AppColors.mist)),
          ],
        ),
      ],
    );
  }
}

class _AvailabilityToggle extends StatelessWidget {
  const _AvailabilityToggle({required this.online, required this.onTap});
  final bool online;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final knob = Container(
      width: 24,
      height: 24,
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
    );
    final label = Text(online ? 'متاح' : 'غير متاح',
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white));
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: online ? AppColors.green : Colors.white.withValues(alpha: .25),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: online
              ? [label, const SizedBox(width: 10), knob]
              : [knob, const SizedBox(width: 10), label],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, this.highlight = false});
  final String value, label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: AppColors.teal.withValues(alpha: .10),
              blurRadius: 20,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: highlight ? AppColors.coral : AppColors.ink)),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title, subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF6F4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.teal.withValues(alpha: .4)),
      ),
      child: Row(
        children: [
          CircleAvatar(
              radius: 26,
              backgroundColor: AppColors.tealSoft,
              child: Icon(icon, color: AppColors.teal)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IncomingCard extends StatelessWidget {
  const _IncomingCard({required this.request, required this.onTap});
  final RequestModel request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.coral.withValues(alpha: .5), width: 1.5),
      ),
      child: Row(
        children: [
          CircleAvatar(
              radius: 23,
              backgroundColor: AppColors.coralSoft,
              child: Icon(request.serviceType.icon, color: AppColors.coral)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('طلب ${request.serviceType.label} جديد',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                Text(request.address.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: AppColors.grey)),
              ],
            ),
          ),
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              decoration: BoxDecoration(
                  color: AppColors.coral, borderRadius: BorderRadius.circular(14)),
              child: const Text('عرض',
                  style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({required this.request});
  final RequestModel request;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = request.status.chipColors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
              backgroundColor: AppColors.tealSoft,
              child: Icon(request.serviceType.icon, size: 22, color: AppColors.teal)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(request.serviceType.label,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                Text('${request.customerName} · ${request.address.text}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: AppColors.grey)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
            child: Text(request.status.techLabel,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg)),
          ),
        ],
      ),
    );
  }
}