import 'package:cloud_firestore/cloud_firestore.dart';
import 'enums.dart';

class UserModel {
  final String uid;
  final String name;
  final String phone;
  final UserRole role;
  final String? photoUrl;
  final String? fcmToken;
  final DateTime? createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.role,
    this.photoUrl,
    this.fcmToken,
    this.createdAt,
  });

  factory UserModel.fromMap(String uid, Map<String, dynamic> m) => UserModel(
        uid: uid,
        name: m['name'] ?? '',
        phone: m['phone'] ?? '',
        role: UserRole.values.byName(m['role']),
        photoUrl: m['photoUrl'],
        fcmToken: m['fcmToken'],
        createdAt: (m['createdAt'] as Timestamp?)?.toDate(),
      );

  /// للاستخدام عند الإنشاء فقط. الدور مايتغيرش بعد كده (الـ Rules بتمنع).
  Map<String, dynamic> toCreateMap() => {
        'name': name,
        'phone': phone,
        'role': role.name,
        'photoUrl': photoUrl,
        'fcmToken': fcmToken,
        'createdAt': FieldValue.serverTimestamp(),
      };
}