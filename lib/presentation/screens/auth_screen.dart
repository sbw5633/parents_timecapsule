import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/usecases/auth_usecases.dart';
import '../providers/auth_providers.dart';
import '../providers/test_auth_providers.dart';
import '../widgets/center_toast.dart';

/// 이메일/비밀번호 기반 로그인 & 회원가입 화면입니다.
///
/// - 심플한 2탭 폼 구조로 로그인/회원가입을 전환합니다.
/// - Firebase Auth와 도메인 유스케이스를 통해 실제 인증을 처리합니다.
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _displayNameController = TextEditingController();

  bool _isLogin = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  /// 폼 검증 후 로그인 또는 회원가입을 수행하는 메서드입니다.
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    final authRepo = ref.read(authRepositoryProvider);

    try {
      if (_isLogin) {
        // 로그인 유스케이스 실행
        await SignInWithEmail(authRepo)(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
      } else {
        // 회원가입 유스케이스 실행
        await SignUpWithEmail(authRepo)(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
          displayName: _displayNameController.text.trim().isEmpty
              ? null
              : _displayNameController.text.trim(),
        );
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isLogin ? '로그인에 성공했어요.' : '회원가입이 완료되었어요.'),
          ),
        );
      }
    } on Exception catch (e) {
      if (!mounted) return;
      final message = _mapErrorToMessage(e);
      await showCenterToast(context, message);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        // 파스텔 핑크/민트 그라디언트 배경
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
              constraints: const BoxConstraints(maxWidth: 480),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.92),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.brown.withOpacity(0.12),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '엄빠의 타임캡슐',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.brown.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '따뜻한 오늘을\n천천히 기록해 볼까요?',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.brown.shade400,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // 로그인 / 회원가입 탭 전환
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ChoiceChip(
                        label: const Text('로그인'),
                        selected: _isLogin,
                        onSelected: (v) {
                          if (!v) return;
                          setState(() => _isLogin = true);
                        },
                      ),
                      const SizedBox(width: 12),
                      ChoiceChip(
                        label: const Text('회원가입'),
                        selected: !_isLogin,
                        onSelected: (v) {
                          if (!v) return;
                          setState(() => _isLogin = false);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: '이메일',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '이메일을 입력해 주세요.';
                            }
                            if (!value.contains('@')) {
                              return '올바른 이메일 형식을 입력해 주세요.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _passwordController,
                          decoration: const InputDecoration(
                            labelText: '비밀번호',
                            border: OutlineInputBorder(),
                          ),
                          obscureText: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '비밀번호를 입력해 주세요.';
                            }
                            if (value.length < 6) {
                              return '비밀번호는 6자 이상이어야 해요.';
                            }
                            return null;
                          },
                        ),
                        if (!_isLogin) ...[
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _displayNameController,
                            decoration: const InputDecoration(
                              labelText: '닉네임 (선택)',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _submit,
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(_isLogin ? '로그인' : '회원가입'),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // 소셜 로그인 영역
                        Column(
                          children: [
                            Text(
                              '또는 소셜 계정으로 간편하게 시작하기',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.brown.shade400,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _SocialLoginButtons(),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // 개발용 테스트 로그인: auth 우회 후 즉시 홈(AppShell) 진입
                  TextButton.icon(
                    onPressed: () {
                      ref.read(testUserOverrideProvider.notifier).state =
                          mockTestUser;
                      ref.read(testFamilyOverrideProvider.notifier).state =
                          mockTestFamily;
                      context.go('/');
                    },
                    icon: const Icon(Icons.build_circle_outlined, size: 18),
                    label: const Text('🛠️ 개발용 테스트 로그인 (즉시 진입)'),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.brown.shade600,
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

/// Google / Apple / Kakao 소셜 로그인 버튼 모음 위젯입니다.
class _SocialLoginButtons extends ConsumerWidget {
  Future<void> _handle(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } on Exception catch (e) {
      final message = _mapErrorToMessage(e);
      await showCenterToast(context, message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authRepo = ref.watch(authRepositoryProvider);

    return Column(
      children: [
        // Google 로그인 버튼
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black87,
              side: BorderSide(color: Colors.grey.shade300),
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            onPressed: () => _handle(context, ref, () async {
              await authRepo.signInWithGoogle();
            }),
            child: const Text('Google 계정으로 계속하기'),
          ),
        ),
        const SizedBox(height: 8),
        // Apple 로그인 버튼
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            onPressed: () => _handle(context, ref, () async {
              await authRepo.signInWithApple();
            }),
            child: const Text('Apple 계정으로 계속하기'),
          ),
        ),
        const SizedBox(height: 8),
        // Kakao 로그인 버튼
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFFFEE500),
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 10),
            ),
            onPressed: () => _handle(context, ref, () async {
              await authRepo.signInWithKakao();
            }),
            child: const Text('카카오로 계속하기'),
          ),
        ),
      ],
    );
  }
}

/// 예외 객체를 사용자 친화적인 한국어 메시지로 변환하는 헬퍼입니다.
String _mapErrorToMessage(Object error) {
  final raw = error.toString().toLowerCase();

  // Kakao 로그인 전용 네트워크 불안정 토큰
  if (raw.contains('network_unstable_for_kakao')) {
    return '네트워크 상태가 불안정하여 로그인 페이지를 불러올 수 없습니다.';
  }

  // 카카오 CustomTabs 관련 URI 에러
  if (raw.contains('no uri was passed') &&
      raw.contains('customtabsactivity')) {
    return '카카오 로그인 설정 확인이 필요합니다';
  }

  // 사용자가 창을 닫거나 취소한 경우
  if (raw.contains('canceled') ||
      raw.contains('cancelled') ||
      raw.contains('user_cancelled') ||
      raw.contains('authorization_denied')) {
    return '로그인이 취소되었습니다.';
  }

  // 네트워크 오류
  if (raw.contains('network') ||
      raw.contains('socketexception') ||
      raw.contains('network-request-failed')) {
    return '인터넷 연결을 확인하고 다시 시도해 주세요.';
  }

  // 그 밖의 예외는 공통 메시지로 처리
  return '로그인 중 문제가 발생했어요. 잠시 후 다시 시도해 주세요.';
}


