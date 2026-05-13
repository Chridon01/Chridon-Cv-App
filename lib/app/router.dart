import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/home_screen.dart';
import '../screens/case_study_screen.dart';

/// App-wide router. `/projects/:slug` deep-links into a case study;
/// `/` returns to the home screen / projects tab.
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      pageBuilder: (context, state) => const NoTransitionPage(
        child: HomeScreen(),
      ),
    ),
    GoRoute(
      path: '/projects/:slug',
      pageBuilder: (context, state) {
        final slug = state.pathParameters['slug'] ?? '';
        return CustomTransitionPage(
          key: state.pageKey,
          child: CaseStudyScreen(slug: slug),
          transitionDuration: const Duration(milliseconds: 320),
          reverseTransitionDuration: const Duration(milliseconds: 220),
          transitionsBuilder: (_, animation, __, child) => FadeTransition(
            opacity: CurvedAnimation(
                parent: animation, curve: Curves.easeOutCubic),
            child: child,
          ),
        );
      },
    ),
  ],
);
