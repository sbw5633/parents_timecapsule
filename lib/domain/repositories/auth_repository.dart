import '../entities/models.dart';

/// 인증 관련 도메인 인터페이스입니다.
///
/// - FirebaseAuth 등 구체 구현에는 의존하지 않고,
///   순수한 도메인 모델(`UserEntity`)만 다룹니다.
abstract class AuthRepository {
  /// 이메일/비밀번호로 회원가입을 수행합니다.
  ///
  /// - 성공 시 생성된 `UserEntity`를 반환합니다.
  Future<UserEntity> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  });

  /// 이메일/비밀번호로 로그인을 수행합니다.
  ///
  /// - 성공 시 현재 사용자 정보를 `UserEntity`로 반환합니다.
  Future<UserEntity> signInWithEmail({
    required String email,
    required String password,
  });

  /// 현재 로그인한 사용자를 반환합니다. (없으면 null)
  Future<UserEntity?> getCurrentUser();

  /// 인증 상태 변경 스트림입니다.
  ///
  /// - 로그인/로그아웃/토큰 갱신 등 이벤트 발생 시
  ///   최신 `UserEntity` 또는 null을 발행합니다.
  Stream<UserEntity?> authStateChanges();

  /// Google 계정을 사용해 소셜 로그인을 수행합니다.
  ///
  /// - 성공 시 연동된 `UserEntity`를 반환합니다.
  Future<UserEntity> signInWithGoogle();

  /// Apple 계정을 사용해 소셜 로그인을 수행합니다.
  ///
  /// - iOS / macOS 등에서 사용 가능합니다.
  Future<UserEntity> signInWithApple();

  /// Kakao 계정을 사용해 소셜 로그인을 수행합니다.
  ///
  /// - Kakao SDK로 액세스 토큰 및 프로필을 조회한 뒤,
  ///   Firebase 익명 로그인과 연동하여 세션을 유지하는 임시 방식입니다.
  Future<UserEntity> signInWithKakao();

  /// 로그아웃을 수행합니다.
  Future<void> signOut();
}

