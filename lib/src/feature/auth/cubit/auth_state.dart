sealed class AuthState {}

final class AuthInitial extends AuthState {}

final class AuthLoading extends AuthState {}

final class ChooseImage extends AuthState {}

final class AuthSuccess extends AuthState {
  AuthSuccess(this.message);
  final String message;
}

final class AuthFailure extends AuthState {
  AuthFailure(this.message);
  final String message;
}
