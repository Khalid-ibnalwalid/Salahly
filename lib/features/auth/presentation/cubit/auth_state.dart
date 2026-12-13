import 'package:salahly/core/models/user_model.dart';

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState { const AuthInitial(); }
class AuthLoading extends AuthState { const AuthLoading(); }
class Unauthenticated extends AuthState { const Unauthenticated(); }

class CodeSent extends AuthState {
  final String phone;
  const CodeSent(this.phone);
}

class NeedsProfile extends AuthState {
  final String uid;
  final String phone;
  const NeedsProfile(this.uid, this.phone);
}

class Authenticated extends AuthState {
  final UserModel user;
  const Authenticated(this.user);
}

class AuthFailure extends AuthState {
  final String message;
  const AuthFailure(this.message);
}