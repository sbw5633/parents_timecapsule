import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_providers.dart';
import '../providers/test_auth_providers.dart';
import '../widgets/app_shell.dart';
import 'auth_screen.dart';
import 'onboarding_screen.dart';
import 'waiting_screen.dart';

/// 홈 화면은 현재 상태에 따라 적절한 서브 화면으로 분기하는 "허브" 역할을 합니다.
///
/// - 로그인 전: [AuthScreen]
/// - 로그인 O + 가족 없음 + 대기 아님: [OnboardingScreen]
/// - 로그인 O + 가족 없음 + 대기 중: [WaitingScreen]
/// - 가족이 있는 경우: [AppShell] (하단 플로팅 네비 + 대시보드/타임라인/기록/채팅/갤러리)
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authAsync = ref.watch(effectiveAuthStateProvider);
    final familyAsync = ref.watch(effectiveFamilyProvider);
    final pendingAsync = ref.watch(pendingInvitationProvider);

    // 1. 인증 상태가 로딩 중이면 스플래시 느낌의 로딩 화면을 보여줍니다.
    if (authAsync.isLoading) {
      return const _SplashLoading();
    }

    final user = authAsync.value;

    // 2. 로그인하지 않은 상태라면 AuthScreen으로 이동
    if (user == null) {
      return const AuthScreen();
    }

    // 3. 가족 정보와 초대 대기 상태를 활용해 분기합니다.
    final family = familyAsync.value;
    final isPending = pendingAsync.value ?? false;

    if (family == null && isPending) {
      return const WaitingScreen();
    }

    if (family == null && !isPending) {
      return const OnboardingScreen();
    }

    // 4. 가족이 있는 경우: 플로팅 네비 + 5개 탭이 있는 AppShell
    if (family != null) {
      return AppShell(family: family);
    }

    return const Scaffold(
      body: Center(child: Text('예상하지 못한 상태입니다. 잠시 후 다시 시도해 주세요.')),
    );
  }
}

/// 초기 로딩 스플래시 화면
class _SplashLoading extends StatelessWidget {
  const _SplashLoading();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFFFD1DC),
              Color(0xFFE0F2F1),
            ],
          ),
        ),
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }
}




