import 'package:equatable/equatable.dart';
import 'package:fokusin_app1/models/user_model.dart';

sealed class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

final class CheckAuthStatus extends AuthEvent {
  @override
  List<Object?> get props => [];
}

final class GoogleLoginRequested extends AuthEvent {
  @override
  List<Object?> get props => [];
}

final class LoginSubmitted extends AuthEvent {
  final String email;
  final String password;
  LoginSubmitted({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

final class RegisterSubmitted extends AuthEvent {
  final String name;
  final String email;
  final String password;
  RegisterSubmitted({
    required this.name,
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [name, email, password];
}

final class LogoutRequested extends AuthEvent {
  @override
  List<Object?> get props => [];
}

/// Update nama dan/atau avatar ke backend, lalu perbarui state Authenticated
final class UpdateProfileRequested extends AuthEvent {
  final String? name;
  final String? avatarUrl;

  UpdateProfileRequested({this.name, this.avatarUrl});

  @override
  List<Object?> get props => [name, avatarUrl];
}

final class UserUpdated extends AuthEvent {
  final UserModel user;

  UserUpdated(this.user);

  @override
  List<Object?> get props => [user];
}
