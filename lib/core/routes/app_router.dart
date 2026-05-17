import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sample/core/presentation/splash_screen.dart';
import 'package:sample/features/auth/logic/auth_controller.dart';
import 'package:sample/features/auth/presentation/screens/screens.dart';
import 'package:sample/features/home/presentation/screens/home_screen.dart';

class AppRouter {
  final AuthController authController;

  AppRouter(this.authController);

  late final GoRouter router = GoRouter(
    initialLocation: '/',
    refreshListenable: authController,
    redirect: (BuildContext context, GoRouterState state) {
      // While Firebase is still initializing, stay on splash — don't redirect yet
      final authState = authController.state;
      if (authState == AuthState.initial || authState == AuthState.loading) {
        return state.matchedLocation == '/splash' ? null : '/splash';
      }

      final bool isLoggedIn = authController.isLoggedIn;
      final bool isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/signup' ||
          state.matchedLocation == '/forgot-password';

      // Not logged in and not on an auth screen → go to login
      if (!isLoggedIn && !isAuthRoute) {
        return '/login';
      }

      // Already logged in but landed on an auth screen → go to home
      if (isLoggedIn && (isAuthRoute || state.matchedLocation == '/splash')) {
        return '/';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
    ],
  );
}
