import 'package:flutter/material.dart';

/// 화면 중앙에 짧게 떠 있는 토스트 형태의 알림을 보여주는 헬퍼입니다.
///
/// - OverlayEntry를 사용해 현재 화면 위에 반투명한 라운드 박스를 표시합니다.
/// - [duration] 동안 표시된 뒤 자동으로 사라집니다.
Future<void> showCenterToast(
  BuildContext context,
  String message, {
  Duration duration = const Duration(seconds: 2),
}) async {
  final overlay = Overlay.of(context);

  final overlayEntry = OverlayEntry(
    builder: (context) {
      return IgnorePointer(
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.75),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  overlay.insert(overlayEntry);
  await Future.delayed(duration);
  overlayEntry.remove();
}

