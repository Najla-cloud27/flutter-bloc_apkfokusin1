import 'package:flutter/material.dart';
import 'package:fokusin_app1/screens/kategori/kelola_kategori_page.dart';
import 'package:fokusin_app1/screens/kategori/list_kategori.dart';
import 'package:go_router/go_router.dart';
import 'package:fokusin_app1/screens/splash/splash_screen.dart';
import 'package:fokusin_app1/screens/splash/splash_cream_screen.dart';
import 'package:fokusin_app1/screens/onboarding/onboarding_screen.dart';
import 'package:fokusin_app1/screens/auth/login_screen.dart';
import 'package:fokusin_app1/screens/auth/register_screen.dart';
import 'package:fokusin_app1/screens/home/home_screen.dart';
import 'package:fokusin_app1/screens/profile/profile_screen.dart';
import 'package:fokusin_app1/screens/progress/progress_screen.dart';
import 'package:fokusin_app1/screens/auth/forgot_password_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',

  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const SplashScreen();
      },
    ),
    GoRoute(
      path: '/splash-cream',
      pageBuilder: (BuildContext context, GoRouterState state) {
        return CustomTransitionPage<void>(
          key: state.pageKey,
          child: const SplashCreamScreen(),
          transitionsBuilder:
              (_, Animation<double> animation, _, Widget child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 500),
        );
      },
    ),
    GoRoute(
      path: '/onboarding',
      pageBuilder: (BuildContext context, GoRouterState state) {
        return CustomTransitionPage<void>(
          key: state.pageKey,
          child: const OnboardingScreen(),
          transitionsBuilder:
              (_, Animation<double> animation, _, Widget child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
      },
    ),
    GoRoute(
      path: '/login',
      pageBuilder: (BuildContext context, GoRouterState state) {
        return CustomTransitionPage<void>(
          key: state.pageKey,
          child: const LoginScreen(),
          transitionsBuilder:
              (_, Animation<double> animation, _, Widget child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
      },
    ),
    GoRoute(
      path: '/register',
      pageBuilder: (BuildContext context, GoRouterState state) {
        return CustomTransitionPage<void>(
          key: state.pageKey,
          child: const RegisterScreen(),
          transitionsBuilder:
              (_, Animation<double> animation, _, Widget child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
      },
    ),
    GoRoute(
      path: '/forgot-password',
      pageBuilder: (BuildContext context, GoRouterState state) {
        return CustomTransitionPage<void>(
          key: state.pageKey,
          child: const ForgotPasswordScreen(),
          transitionsBuilder:
              (_, Animation<double> animation, _, Widget child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
      },
    ),
    GoRoute(
      path: '/home',
      pageBuilder: (BuildContext context, GoRouterState state) {
        return CustomTransitionPage<void>(
          key: state.pageKey,
          child: const HomeScreen(),
          transitionsBuilder:
              (_, Animation<double> animation, _, Widget child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
      },
    ),
    GoRoute(
      path: '/profile',
      pageBuilder: (BuildContext context, GoRouterState state) {
        return CustomTransitionPage<void>(
          key: state.pageKey,
          child: const ProfileScreen(),
          transitionsBuilder:
              (_, Animation<double> animation, _, Widget child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
      },
    ),
    GoRoute(
      path: '/kategori',
      pageBuilder: (BuildContext context, GoRouterState state) {
        return CustomTransitionPage<void>(
          key: state.pageKey,
          child: const KelolaKategoriPage(),
          transitionsBuilder:
              (_, Animation<double> animation, _, Widget child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
      },
    ),
    GoRoute(
      path: '/progress',
      pageBuilder: (BuildContext context, GoRouterState state) {
        return CustomTransitionPage<void>(
          key: state.pageKey,
          child: const ProgressScreen(),
          transitionsBuilder:
              (_, Animation<double> animation, _, Widget child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 400),
        );
      },
    ),
  ],
);
