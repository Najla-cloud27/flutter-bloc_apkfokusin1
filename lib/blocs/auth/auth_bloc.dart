import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:fokusin_app1/blocs/auth/auth_event.dart';
import 'package:fokusin_app1/blocs/auth/auth_state.dart';
import 'package:fokusin_app1/data/repositories/auth_repository.dart';
import 'package:fokusin_app1/models/user_model.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId:
        '1099114450837-4cjslsb55jg83gmtoa4rcjmicka4i97i.apps.googleusercontent.com',
    scopes: ['email'],
  );

  AuthRepository get repository => _authRepository;

  AuthBloc(this._authRepository) : super(AuthInitial()) {
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<GoogleLoginRequested>(_onGoogleLogin);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<RegisterSubmitted>(_onRegisterSubmitted);
    on<LogoutRequested>(_onLogoutRequested);
    on<UpdateProfileRequested>(_onUpdateProfile);
    on<UserUpdated>((event, emit) {
      emit(Authenticated(event.user));
    });
  }

  Future<void> _onCheckAuthStatus(
    CheckAuthStatus event,
    Emitter<AuthState> emit,
  ) async {
    final isLoggedIn = await _authRepository.isLoggedIn();
    if (isLoggedIn) {
      final user = await _authRepository.getCurrentUser();
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(AuthUnauthenticated());
      }
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onGoogleLogin(
    GoogleLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthGoogleLoading());
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        emit(AuthUnauthenticated());
        return;
      }

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        emit(AuthFailure('Gagal mendapatkan token Google'));
        return;
      }

      try {
        final result = await _authRepository.googleLogin(idToken);
        final userData = result['user'] as Map<String, dynamic>;
        final user = UserModel.fromJson(userData);
        emit(Authenticated(user));
      } catch (_) {
        emit(
          AuthFailure(
            'Login Google gagal. Pastikan backend sudah support Google Auth.',
          ),
        );
      }
    } catch (e) {
      if (e.toString().contains('canceled') ||
          e.toString().contains('CANCELED')) {
        emit(AuthUnauthenticated());
      } else {
        emit(AuthFailure(e.toString()));
      }
    }
  }

  Future<void> _onLoginSubmitted(
    LoginSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final result = await _authRepository.login(event.email, event.password);
      final userData = result['user'] as Map<String, dynamic>;
      final user = UserModel.fromJson(userData);
      emit(Authenticated(user));
    } catch (e) {
      emit(AuthFailure(_parseError(e)));
    }
  }

  Future<void> _onRegisterSubmitted(
    RegisterSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await _authRepository.register(event.name, event.email, event.password);
      emit(RegistrationSuccess());
    } catch (e) {
      emit(AuthFailure(_parseError(e)));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    await _authRepository.logout();
    emit(AuthUnauthenticated());
  }

  Future<void> _onUpdateProfile(
    UpdateProfileRequested event,
    Emitter<AuthState> emit,
  ) async {
    // Capture currentUser BEFORE emitting any new state
    UserModel? currentUser;
    if (state is Authenticated) {
      currentUser = (state as Authenticated).user;
    } else if (state is ProfileUpdateLoading) {
      currentUser = (state as ProfileUpdateLoading).user;
    } else if (state is ProfileUpdateSuccess) {
      currentUser = (state as ProfileUpdateSuccess).user;
    } else if (state is ProfileUpdateFailure) {
      currentUser = (state as ProfileUpdateFailure).user;
    }

    if (currentUser == null) {
      // Coba fetch dari cache sebagai fallback
      final cached = await _authRepository.getCurrentUser();
      if (cached == null) return;
      currentUser = cached;
    }

    // Simpan referensi lokal agar tidak hilang setelah emit
    final userSnapshot = currentUser;

    emit(ProfileUpdateLoading(userSnapshot));
    try {
      final updated = await _authRepository.updateProfile(
        name: event.name,
        avatar: event.avatarUrl,
      );
      // Pastikan email tidak hilang — gunakan email dari user lama jika kosong
      final finalUser = updated.email.isEmpty
          ? updated.copyWith(email: userSnapshot.email)
          : updated;
      emit(ProfileUpdateSuccess(finalUser));
      emit(Authenticated(finalUser));
    } catch (e) {
      emit(ProfileUpdateFailure(userSnapshot, _parseError(e)));
      emit(Authenticated(userSnapshot));
    }
  }

  String _parseError(Object e) {
    // Coba ambil pesan dari DioException
    if (e.toString().contains('DioException') ||
        e.toString().contains('DioError')) {
      final str = e.toString();
      // Cari message dari response backend
      if (str.contains('"message"')) {
        final regex = RegExp(r'"message"\s*:\s*"([^"]+)"');
        final match = regex.firstMatch(str);
        if (match != null) return match.group(1) ?? 'Terjadi kesalahan';
      }
      if (str.contains('SocketException') || str.contains('connection')) {
        return 'Tidak dapat terhubung ke server';
      }
    }
    if (e is Exception) {
      final s = e.toString().replaceAll('Exception: ', '');
      if (s.length < 100) return s;
    }
    return 'Terjadi kesalahan, coba lagi';
  }
}
