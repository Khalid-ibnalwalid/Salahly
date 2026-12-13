import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:salahly/core/models/enums.dart';
import 'package:salahly/core/models/technician_model.dart';
import 'package:salahly/core/models/user_model.dart';

class AuthRepository {
  AuthRepository({FirebaseAuth? auth, FirebaseFirestore? db})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  User? get currentUser => _auth.currentUser;

  Future<UserModel?> fetchProfile(String uid) async {
    final snap = await _db.doc('users/$uid').get();
    if (!snap.exists) return null;
    return UserModel.fromMap(uid, snap.data()!);
  }

  Future<void> verifyPhone({
    required String phone,
    int? resendToken,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(PhoneAuthCredential credential) onAutoVerified,
    required void Function(FirebaseAuthException e) onFailed,
  }) {
    return _auth.verifyPhoneNumber(
      phoneNumber: phone,
      forceResendingToken: resendToken,
      timeout: const Duration(seconds: 60),
      verificationCompleted: onAutoVerified,
      verificationFailed: onFailed,
      codeSent: onCodeSent,
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  Future<UserCredential> signInWithCode(String verificationId, String code) {
    final cred = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: code,
    );
    return _auth.signInWithCredential(cred);
  }

  Future<UserCredential> signInWithCredential(PhoneAuthCredential c) =>
      _auth.signInWithCredential(c);

  Future<UserModel> createProfile({
    required String uid,
    required String name,
    required String phone,
    required UserRole role,
    List<ServiceType> specialties = const [],
  }) async {
    final user = UserModel(uid: uid, name: name, phone: phone, role: role);

    // لازم الكتابتين ورا بعض مش في batch: قاعدة technicians بتقرا users
    // بـ get() وده بيشوف الحالة قبل الـ batch، فمش هيلاقي الدور.
    await _db.doc('users/$uid').set(user.toCreateMap());

    if (role == UserRole.technician) {
      final tech = TechnicianModel(uid: uid, specialties: specialties);
      await _db.doc('technicians/$uid').set(tech.toCreateMap());
    }
    return user;
  }

  Future<void> signOut() => _auth.signOut();
}