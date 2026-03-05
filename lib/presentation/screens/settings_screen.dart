import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../domain/usecases/login_usecases.dart';
import '../providers/auth_providers.dart';
import '../providers/test_auth_providers.dart';
import '../widgets/center_toast.dart';

/// 설정 화면입니다.
///
/// - 상단 앱바에서 진입하며, 로그아웃 버튼이 있습니다.
/// - 로그아웃 시 테스트 오버라이드를 초기화하고 /login으로 리다이렉트합니다.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isLoggingOut = false;

  Future<void> _logout() async {
    if (_isLoggingOut) return;
    setState(() => _isLoggingOut = true);

    try {
      // 테스트 로그인 오버라이드 제거
      ref.read(testUserOverrideProvider.notifier).state = null;
      ref.read(testFamilyOverrideProvider.notifier).state = null;
      final authRepo = ref.read(authRepositoryProvider);
      await LogoutUseCase(authRepo)();
      if (!mounted) return;
      context.go('/login');
      await showCenterToast(
        context,
        '따뜻한 타임캡슐을 잠시 닫았어요. 언제든 다시 찾아오세요.',
      );
    } catch (e) {
      if (mounted) {
        await showCenterToast(context, '로그아웃 중 문제가 발생했어요.');
      }
    } finally {
      if (mounted) setState(() => _isLoggingOut = false);
    }
  }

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
        child: SafeArea(
          child: Column(
            children: [
              // 상단 앱바
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => context.pop(),
                    ),
                    Expanded(
                      child: Text(
                        '설정',
                        style: GoogleFonts.nanumPenScript(
                          fontSize: 24,
                          color: Colors.brown.shade800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SettingsSection(
                        title: '계정',
                        children: [
                          ListTile(
                            leading: const Icon(Icons.logout),
                            title: const Text('로그아웃'),
                            subtitle: const Text('다른 계정으로 전환하거나 앱을 종료할 수 있어요.'),
                            onTap: _isLoggingOut ? null : _logout,
                            trailing: _isLoggingOut
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 설정 화면 내 섹션 위젯 (제목 + 리스트)
class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: GoogleFonts.notoSansKr(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.brown.shade700,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.85),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.brown.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(children: children),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
