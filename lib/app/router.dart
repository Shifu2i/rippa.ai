import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/session/presentation/screens/calibration_screen.dart';
import '../features/session/presentation/screens/recording_screen.dart';
import '../features/analytics/presentation/screens/analytics_screen.dart';

part 'router.g.dart';

@riverpod
GoRouter router(RouterRef ref) {
  return GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const Scaffold(
          body: Center(child: Text('Sign Up Screen (Placeholder)')),
        ),
      ),
      GoRoute(
        path: '/calibration/:sessionId',
        name: 'calibration',
        builder: (context, state) => CalibrationScreen(
          sessionId: state.pathParameters['sessionId']!,
        ),
      ),
      GoRoute(
        path: '/recording',
        name: 'recording',
        builder: (context, state) => const RecordingScreen(),
      ),
      GoRoute(
        path: '/analytics/:sessionId',
        name: 'analytics',
        builder: (context, state) => AnalyticsScreen(
          sessionId: state.pathParameters['sessionId']!,
        ),
      ),
    ],
  );
}
