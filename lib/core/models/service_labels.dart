import 'package:flutter/material.dart';
import 'enums.dart';

extension ServiceTypeX on ServiceType {
  String get label => switch (this) {
        ServiceType.electricity => 'كهرباء',
        ServiceType.plumbing => 'سباكة',
        ServiceType.carpentry => 'نجارة',
        ServiceType.appliances => 'أجهزة منزلية',
        ServiceType.ac => 'تكييف وتبريد',
        ServiceType.painting => 'نقاشة',
      };

  IconData get icon => switch (this) {
        ServiceType.electricity => Icons.bolt_rounded,
        ServiceType.plumbing => Icons.water_drop_outlined,
        ServiceType.carpentry => Icons.handyman_outlined,
        ServiceType.appliances => Icons.local_laundry_service_outlined,
        ServiceType.ac => Icons.ac_unit_rounded,
        ServiceType.painting => Icons.format_paint_outlined,
      };
}