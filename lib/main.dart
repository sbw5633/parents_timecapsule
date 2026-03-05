import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/router.dart';

/// 앱의 진입점(entry point)입니다.
///
/// - Firebase / Kakao SDK 등의 비동기 초기화를 수행합니다.
/// - 초기화 동안에는 감성적인 Splash 화면을 먼저 보여 주어
///   메인 UI 스레드가 막힌 것처럼 느껴지지 않도록 합니다.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    const ProviderScope(
      child: RootApp(),
    ),
  );
}

/// Firebase / Kakao SDK 초기화를 담당하는 루트 위젯입니다.
///
/// - 초기화가 끝나기 전까지는 Splash 화면을 보여 주고,
///   완료 후에는 실제 [MainApp]을 렌더링합니다.
class RootApp extends StatefulWidget {
  const RootApp({super.key});

  @override
  State<RootApp> createState() => _RootAppState();
}

class _RootAppState extends State<RootApp> {
  late final Future<void> _initFuture = _initializeCore();

  Future<void> _initializeCore() async {
    // 에뮬레이터 네트워크가 간헐적으로 끊길 때는
    // 먼저 Chrome 등 브라우저를 열어 google.com 접속이 정상적인지 확인해 보세요.
    //
    // - 브라우저에서도 열리지 않는다면 에뮬레이터 자체 네트워크 문제일 수 있습니다.

    await Firebase.initializeApp();

    KakaoSdk.init(
      nativeAppKey: AppConstants.kakaoNativeAppKey,
    );

    return;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          // 초기화 중일 때는 Splash 화면을 보여줍니다.
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            home: const _SplashScreen(),
          );
        }

        return const MainApp();
      },
    );
  }
}

/// 실제 앱 본문(MaterialApp.router)을 담당하는 위젯입니다.
class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: '엄빠의 타임캡슐',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}

/// 초기화 동안 보여줄 감성적인 Splash 화면입니다.
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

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
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '엄빠의 타임캡슐',
                style: const TextStyle(
                  fontFamily: 'NanumPenScriptLocal',
                  fontSize: 40,
                  fontWeight: FontWeight.w600,
                  color: Colors.brown,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '오늘의 마음을 천천히 불러오는 중이에요...',
                style: const TextStyle(
                  fontFamily: 'NotoSansKRLocal',
                  fontSize: 13,
                  color: Colors.brown,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              const CircularProgressIndicator(strokeWidth: 2),
            ],
          ),
        ),
      ),
    );
  }
}

