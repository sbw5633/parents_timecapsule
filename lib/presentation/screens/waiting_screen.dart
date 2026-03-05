import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_providers.dart';

/// 가입 승인 대기 화면입니다.
///
/// - 리더가 초대/가입 요청을 승인하기 전까지
///   "승인을 기다리는 중"이라는 메시지를 보여줍니다.
class WaitingScreen extends ConsumerWidget {
  const WaitingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingAsync = ref.watch(pendingInvitationProvider);
    final familyAsync = ref.watch(currentFamilyProvider);
    final theme = Theme.of(context);

    // 가족이 생기고, 더 이상 pending 상태가 아니면
    // 단순히 "가족이 연결되었어요" 라는 문구를 보여주도록 합니다.
    final hasFamily = familyAsync.asData?.value != null;
    final isPending = pendingAsync.asData?.value ?? true;

    String message;
    if (hasFamily && !isPending) {
      message = '가족이 연결되었어요!\n이제 가족 타임캡슐을 함께 써볼까요?';
    } else {
      message = '리더의 승인을 기다리고 있어요.\n'
          '승인이 완료되면 자동으로 가족과 연결됩니다.';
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
              constraints: const BoxConstraints(maxWidth: 420),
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
                children: [
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 64,
                    width: 64,
                    child: CircularProgressIndicator(
                      strokeWidth: 4,
                      color: Colors.brown.shade400,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    '잠시만요...',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: Colors.brown.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.brown.shade400,
                      height: 1.4,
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

