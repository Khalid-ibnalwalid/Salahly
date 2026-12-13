import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

class TechnicianModel {
  final String uid;
  final List<ServiceType> specialties;
  final bool isOnline;
  final GeoPoint? location;
  final String? geohash;
  final num ratingAvg;
  final int ratingCount;
  final int completedJobs;
  final int yearsExperience;
  final String? activeRequestId;

  const TechnicianModel({
    required this.uid,
    required this.specialties,
    this.isOnline = false,
    this.location,
    this.geohash,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.completedJobs = 0,
    this.yearsExperience = 0,
    this.activeRequestId,
  });

  factory TechnicianModel.fromMap(String uid, Map<String, dynamic> m) =>
      TechnicianModel(
        uid: uid,
        specialties: (m['specialties'] as List? ?? [])
            .map((e) => ServiceType.values.byName(e as String))
            .toList(),
        isOnline: m['isOnline'] ?? false,
        location: m['location'] as GeoPoint?,
        geohash: m['geohash'],
        ratingAvg: m['ratingAvg'] ?? 0,
        ratingCount: m['ratingCount'] ?? 0,
        completedJobs: m['completedJobs'] ?? 0,
        yearsExperience: m['yearsExperience'] ?? 0,
        activeRequestId: m['activeRequestId'],
      );

  /// التقييم والإحصائيات لازم تبدأ بصفر (الـ Rules بتتحقق).
  Map<String, dynamic> toCreateMap() => {
        'specialties': specialties.map((e) => e.name).toList(),
        'isOnline': false,
        'location': null,
        'geohash': null,
        'ratingAvg': 0,
        'ratingCount': 0,
        'completedJobs': 0,
        'yearsExperience': yearsExperience,
        'activeRequestId': null,
      };
}