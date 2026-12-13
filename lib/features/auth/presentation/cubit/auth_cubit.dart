import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salahly/core/models/enums.dart';
import 'package:salahly/core/utils/phone.dart';
import '../../data/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repo) : super(const AuthInitial());

  final AuthRepository _repo;
  String? _verificationId;
  int? _resendToken;
  String _phone = '';

  void _safeEmit(AuthState s) {
    if (!isClosed) emit(s);
  }
  void backToLogin() => _safeEmit(const Unauthenticated());

  Future<void> checkSession() async {
  _safeEmit(const AuthLoading());
  // أقل مدة تفضل فيها الـ Splash ظاهرة
  final minSplash = Future.delayed(const Duration(milliseconds: 2200));

  final user = _repo.currentUser;
  final AuthState next =
      user == null ? const Unauthenticated() : await _stateFor(user);

  await minSplash;
  _safeEmit(next);
  // لو حصل خطأ وإحنا بنفحص الجلسة، ما نفضلش عالقين على الـ Splash
  if (next is AuthFailure) _safeEmit(const Unauthenticated());
}

Future<AuthState> _stateFor(User user) async {
  try {
    final profile = await _repo.fetchProfile(user.uid);
    return profile == null
        ? NeedsProfile(user.uid, user.phoneNumber ?? _phone)
        : Authenticated(profile);
  } catch (e) {
    return AuthFailure(_message(e));
  }
}

Future<void> _routeAfterSignIn(User user) async =>
    _safeEmit(await _stateFor(user));
  Future<void> sendCode(String input, {bool resend = false}) async {
    _phone = normalizeEgyptPhone(input);
    _safeEmit(const AuthLoading());
    try {
      await _repo.verifyPhone(
        phone: _phone,
        resendToken: resend ? _resendToken : null,
        onCodeSent: (id, token) {
          _verificationId = id;
          _resendToken = token;
          _safeEmit(CodeSent(_phone));
        },
        onAutoVerified: (cred) async {
          try {
            final r = await _repo.signInWithCredential(cred);
            await _routeAfterSignIn(r.user!);
          } catch (e) {
            _safeEmit(AuthFailure(_message(e)));
          }
        },
        onFailed: (e) => _safeEmit(AuthFailure(_message(e))),
      );
    } catch (e) {
      _safeEmit(AuthFailure(_message(e)));
    }
  }

  Future<void> verifyCode(String code) async {
    final id = _verificationId;
    if (id == null) return _safeEmit(const AuthFailure('اطلب الكود الأول'));
    _safeEmit(const AuthLoading());
    try {
      final r = await _repo.signInWithCode(id, code);
      await _routeAfterSignIn(r.user!);
    } catch (e) {
      _safeEmit(AuthFailure(_message(e)));
    }
  }

  Future<void> completeProfile({
    required String name,
    required UserRole role,
    List<ServiceType> specialties = const [],
  }) async {
    final user = _repo.currentUser;
    if (user == null) return _safeEmit(const Unauthenticated());
    _safeEmit(const AuthLoading());
    try {
      final profile = await _repo.createProfile(
        uid: user.uid,
        name: name,
        phone: user.phoneNumber ?? _phone,
        role: role,
        specialties: specialties,
      );
      _safeEmit(Authenticated(profile));
    } catch (e) {
      _safeEmit(AuthFailure(_message(e)));
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    _safeEmit(const Unauthenticated());
  }

  String _message(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-phone-number':
          return 'رقم الموبايل غير صحيح';
        case 'invalid-verification-code':
          return 'الكود غير صحيح';
        case 'session-expired':
          return 'انتهت صلاحية الكود، اطلب كود جديد';
        case 'too-many-requests':
          return 'محاولات كتير، حاول بعد شوية';
        case 'network-request-failed':
          return 'تأكد من الاتصال بالإنترنت';
      }
    }
    if (e is FirebaseException && e.code == 'permission-denied') {
      return 'مفيش صلاحية لتنفيذ العملية دي';
    }
    return 'حصل خطأ، حاول تاني';
  }
}