import 'package:equatable/equatable.dart';
import 'package:fokusin_app1/models/user_model.dart';

sealed class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {
  @override
  List<Object?> get props => [];
}

final class AuthLoading extends AuthState {
  @override
  List<Object?> get props => [];
}

final class AuthUnauthenticated extends AuthState {
  @override
  List<Object?> get props => [];
}

final class AuthGoogleLoading extends AuthState {
  @override
  List<Object?> get props => [];
}

final class RegistrationSuccess extends AuthState {
  @override
  List<Object?> get props => [];
}

final class Authenticated extends AuthState {
  final UserModel user;
  Authenticated(this.user);

  @override
  List<Object?> get props => [user];
}

final class AuthFailure extends AuthState {
  final String error;
  AuthFailure(this.error);

  @override
  List<Object?> get props => [error];
}

final class ProfileUpdateLoading extends AuthState {
  final UserModel user; // simpan user lama agar UI tidak blank
  ProfileUpdateLoading(this.user);

  @override
  List<Object?> get props => [user];
}

final class ProfileUpdateSuccess extends AuthState {
  final UserModel user;
  ProfileUpdateSuccess(this.user);

  @override
  List<Object?> get props => [user];
}

final class ProfileUpdateFailure extends AuthState {
  final UserModel user; // kembalikan user lama
  final String error;
  ProfileUpdateFailure(this.user, this.error);

  @override
  List<Object?> get props => [user, error];
}
