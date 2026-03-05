import 'package:flutter/material.dart';

/// 앱 전체에서 사용할 테마를 모아둔 클래스입니다.
/// 
/// - 따뜻한 파스텔 핑크(#FFD1DC)와 민트(#E0F2F1)를 메인 컬러로 사용합니다.
/// - 타이틀/로고 등은 `Nanum Pen Script`로 손글씨 느낌을,
///   본문/버튼/설명 텍스트는 `Noto Sans KR`로 읽기 편한 폰트를 사용합니다.
class AppTheme {
  // 생성자를 private으로 막아서 인스턴스 생성을 방지합니다.
  AppTheme._();

  /// 앱에서 사용할 기본 라이트 테마입니다.
  static ThemeData get lightTheme {
    // 메인 컬러 정의
    const Color pastelPink = Color(0xFFFFD1DC); // 따뜻한 핑크
    const Color pastelMint = Color(0xFFE0F2F1); // 포근한 민트
    const Color deepBrown = Color(0xFF5D4037); // 텍스트용 부드러운 브라운

    // 네트워크가 불안정해 Google Fonts가 제대로 내려오지 않더라도
    // 시스템에 내장된 한글 폰트로 자연스럽게 대체될 수 있도록 폰트 폴백을 지정합니다.
    const List<String> fontFallback = [
      'Noto Sans KR',
      'Apple SD Gothic Neo',
      'Malgun Gothic',
      'Roboto',
    ];

    // 공통 텍스트 테마: 내장 Noto Sans KR 폰트를 기본으로 사용합니다.
    final baseTextTheme = ThemeData.light().textTheme.apply(
          fontFamily: 'NotoSansKRLocal',
        );

    // 타이틀용 텍스트 스타일: 내장 Nanum Pen Script 폰트를 사용해 감성적인 느낌을 줍니다.
    const titleTextStyle = TextStyle(
      fontFamily: 'NanumPenScriptLocal',
      fontSize: 32,
      fontWeight: FontWeight.w600,
      color: deepBrown,
      height: 1.2,
    );

    return ThemeData(
      useMaterial3: true,
      // 전체 배경색: 은은한 민트 컬러
      scaffoldBackgroundColor: pastelMint,
      primaryColor: pastelPink,
      colorScheme: ColorScheme.fromSeed(
        seedColor: pastelPink,
        primary: pastelPink,
        secondary: pastelMint,
        // 텍스트/아이콘에 어울리는 브라운 톤 설정
        onPrimary: deepBrown,
        onSecondary: deepBrown,
        surface: Colors.white,
        onSurface: deepBrown,
        brightness: Brightness.light,
      ),
      // 앱바 테마 설정
      appBarTheme: AppBarTheme(
        backgroundColor: pastelMint,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: titleTextStyle,
        iconTheme: const IconThemeData(
          color: deepBrown,
        ),
      ),
      // 카드와 버튼 등에 사용할 공통 모양(라운드 처리 등) 설정
      cardTheme: const CardThemeData(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: pastelPink,
          foregroundColor: deepBrown,
          textStyle: const TextStyle(
            fontFamily: 'NotoSansKRLocal',
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 12,
          ),
          elevation: 3,
        ),
      ),
      // 텍스트 테마: 기본은 Noto Sans KR, 일부 타이틀 계열은 Nanum Pen Script로 교체
      textTheme: baseTextTheme.copyWith(
        displayLarge: titleTextStyle,
        displayMedium: titleTextStyle.copyWith(fontSize: 28),
        displaySmall: titleTextStyle.copyWith(fontSize: 24),
        headlineMedium: titleTextStyle.copyWith(fontSize: 26),
        headlineSmall: titleTextStyle.copyWith(fontSize: 22),
        // 본문 텍스트는 가독성이 중요하므로 Noto Sans KR 유지
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(
          fontSize: 16,
          color: deepBrown,
          fontFamilyFallback: fontFallback,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          fontSize: 14,
          color: deepBrown.withOpacity(0.9),
          fontFamilyFallback: fontFallback,
        ),
        labelLarge: baseTextTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: deepBrown,
          fontFamilyFallback: fontFallback,
        ),
      ),
    );
  }
}

