import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/providers/test_auth_providers.dart';
import '../../presentation/screens/auth_screen.dart';
import '../../presentation/screens/family_settings_screen.dart';
import '../../presentation/screens/guide_screen.dart';
import '../../presentation/screens/home_screen.dart';
import '../../presentation/screens/ledger_screen.dart';
import '../../presentation/screens/onboarding_screen.dart';
import '../../presentation/screens/settings_screen.dart';
import '../../presentation/screens/vaccination_screen.dart';

/// 앱 전역에서 사용할 GoRouter 설정을 제공하는 프로바이더입니다.
///
/// - [effectiveAuthStateProvider] / [effectiveFamilyProvider]를 사용해
///   테스트 로그인 시에도 즉시 홈으로 진입할 수 있습니다.
final appRouterProvider = Provider<GoRouter>((ref) {
  final authAsync = ref.watch(effectiveAuthStateProvider);
  final familyAsync = ref.watch(effectiveFamilyProvider);

  return GoRouter(
    debugLogDiagnostics: false,
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        pageBuilder: (context, state) => const MaterialPage(
          child: HomeScreen(),
        ),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => const MaterialPage(
          child: AuthScreen(),
        ),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (context, state) => const MaterialPage(
          child: OnboardingScreen(),
        ),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) => const MaterialPage(
          child: SettingsScreen(),
        ),
      ),
      GoRoute(
        path: '/vaccination',
        pageBuilder: (context, state) => const MaterialPage(
          child: VaccinationScreen(),
        ),
      ),
      GoRoute(
        path: '/ledger',
        pageBuilder: (context, state) => const MaterialPage(
          child: LedgerScreen(),
        ),
      ),
      GoRoute(
        path: '/guide',
        pageBuilder: (context, state) => const MaterialPage(
          child: GuideScreen(),
        ),
      ),
      GoRoute(
        path: '/family-settings',
        pageBuilder: (context, state) => const MaterialPage(
          child: FamilySettingsScreen(),
        ),
      ),
    ],
    redirect: (context, state) {
      final auth = authAsync.value;
      final family = familyAsync.value;

      final isLoggingIn = state.fullPath == '/login';
      final isOnboarding = state.fullPath == '/onboarding';
      final isSettings = state.fullPath == '/settings';

      // 아직 인증 상태를 모르면(로딩 중이면) 리다이렉트하지 않습니다.
      if (authAsync.isLoading) return null;

      // 1. 로그인하지 않은 경우: 설정 제외하고 /login 으로 이동
      if (auth == null) {
        if (isSettings) return '/login';
        return isLoggingIn ? null : '/login';
      }

      // 2. 로그인했고 가족이 없는 경우: 온보딩 화면으로 (설정은 허용)
      if (family == null) {
        if (isSettings) return null;
        return isOnboarding ? null : '/onboarding';
      }

      // 3. 로그인+가족 있는 경우: 로그인/온보딩 경로면 홈으로
      if (state.fullPath == '/login' || state.fullPath == '/onboarding') {
        return '/';
      }

      return null;
    },
  );
});

