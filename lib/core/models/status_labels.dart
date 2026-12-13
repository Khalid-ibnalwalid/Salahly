import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'enums.dart';

extension RequestStatusX on RequestStatus {
  String get techLabel => switch (this) {
        RequestStatus.pending => 'جديد',
        RequestStatus.offered => 'في انتظار العميل',
        RequestStatus.onTheWay => 'في الطريق',
        RequestStatus.arrived => 'وصلت',
        RequestStatus.inProgress => 'جاري',
        RequestStatus.completed => 'مكتمل',
        RequestStatus.cancelled => 'ملغي',
      };

  (Color bg, Color fg) get chipColors => switch (this) {
        RequestStatus.completed => (const Color(0xFFDFF3EA), AppColors.green),
        RequestStatus.cancelled => (const Color(0xFFECEFEF), AppColors.grey),
        _ => (AppColors.coralSoft, AppColors.coral),
      };
}