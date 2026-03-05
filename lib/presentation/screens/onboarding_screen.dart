import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/models.dart';
import '../../domain/usecases/family_usecases.dart';
import '../../domain/usecases/login_usecases.dart';
import '../providers/auth_providers.dart';

/// 아직 가족에 속하지 않은 사용자를 위한 온보딩 화면입니다.
///
/// - "가족 만들기" 버튼과
/// - 초대 코드로 참여할 수 있는 폼을 제공합니다.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _familyNameController = TextEditingController();
  final _inviteCodeController = TextEditingController();
  bool _isCreating = false;
  bool _isJoining = false;
  bool _isLoggingOut = false;

  @override
  void dispose() {
    _familyNameController.dispose();
    _inviteCodeController.dispose();
    super.dispose();
  }

  Future<void> _createFamily(UserEntity user) async {
    if (_familyNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('가족 이름을 입력해 주세요.')),
      );
      return;
    }
    setState(() => _isCreating = true);

    final repo = ref.read(familyRepositoryProvider);
    final usecase = CreateFamily(repo);

    try {
      await usecase(
        name: _familyNameController.text.trim(),
        creator: user,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('가족을 만들었어요!')),
        );
      }
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('가족 생성 중 오류가 발생했어요: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isCreating = false);
    }
  }

  Future<void> _joinFamily(UserEntity user) async {
    if (_inviteCodeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('초대 코드를 입력해 주세요.')),
      );
      return;
    }
    setState(() => _isJoining = true);

    final repo = ref.read(familyRepositoryProvider);
    final usecase = JoinFamilyByCode(repo);

    try {
      await usecase(
        code: _inviteCodeController.text.trim(),
        user: user,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('가입 요청을 보냈어요. 리더의 승인을 기다려 주세요.')),
        );
      }
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('참여 요청 중 오류가 발생했어요: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isJoining = false);
    }
  }

  /// 현재 계정에서 로그아웃하고, 다른 계정으로 다시 로그인할 수 있도록 합니다.
  Future<void> _logout() async {
    setState(() => _isLoggingOut = true);

    final authRepo = ref.read(authRepositoryProvider);
    final logoutUseCase = LogoutUseCase(authRepo);

    try {
      await logoutUseCase();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('로그아웃되었어요. 다른 계정으로 다시 로그인해 주세요.')),
        );
      }
    } on Exception catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('로그아웃 중 오류가 발생했어요: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authStateProvider).value;
    final theme = Theme.of(context);

    if (auth == null) {
      // 인증되지 않은 경우 로그인 화면으로 유도합니다.
      return const Scaffold(
        body: Center(
          child: Text('먼저 로그인해 주세요.'),
        ),
      );
    }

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
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.all(24),
              constraints: const BoxConstraints(maxWidth: 520),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.brown.withOpacity(0.12),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '우리 가족만의\n타임캡슐을 시작해볼까요?',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.brown.shade700,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '가족을 새로 만들거나,\n이미 받은 초대 코드로 참여할 수 있어요.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.brown.shade400,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // 가족 만들기 카드
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF5F7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '가족 만들기',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.brown.shade700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _familyNameController,
                          decoration: const InputDecoration(
                            labelText: '가족 이름',
                            hintText: '예: 홍길동네 첫 타임캡슐',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 44,
                          child: ElevatedButton(
                            onPressed:
                                _isCreating ? null : () => _createFamily(auth),
                            child: _isCreating
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('가족 만들기'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // 초대 코드로 참여 카드
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F6F5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          '초대 코드로 참여하기',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.brown.shade700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _inviteCodeController,
                          decoration: const InputDecoration(
                            labelText: '초대 코드',
                            hintText: '6자리 숫자 코드',
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 44,
                          child: OutlinedButton(
                            onPressed:
                                _isJoining ? null : () => _joinFamily(auth),
                            child: _isJoining
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('참여하기'),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // 계정 전환(로그아웃) 텍스트 버튼
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _isLoggingOut ? null : _logout,
                      child: _isLoggingOut
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              '다른 계정으로 로그인하시겠어요? (로그아웃)',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.brown.shade400,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

