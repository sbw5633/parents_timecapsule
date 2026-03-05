import '../entities/models.dart';
import '../repositories/auth_repository.dart';

/// 플랫폼별 로그인을 처리하는 유스케이스입니다.
///
/// - Google / Apple / Kakao 로그인을 각각 메서드로 제공합니다.
class LoginUseCase {
  final AuthRepository _repository;

  LoginUseCase(this._repository);

  /// 이메일/비밀번호 로그인
  Future<UserEntity> loginWithEmail({
    required String email,
    required String password,
  }) {
    return _repository.signInWithEmail(email: email, password: password);
  }

  /// Google 로그인
  Future<UserEntity> loginWithGoogle() {
    return _repository.signInWithGoogle();
  }

  /// Apple 로그인
  Future<UserEntity> loginWithApple() {
    return _repository.signInWithApple();
  }

  /// Kakao 로그인
  Future<UserEntity> loginWithKakao() {
    return _repository.signInWithKakao();
  }
}

/// 현재 로그인한 사용자의 가족 소속 여부를 확인하는 유스케이스입니다.
class CheckFamilyStatusUseCase {
  final AuthRepository _repository;

  CheckFamilyStatusUseCase(this._repository);

  /// 가족 ID가 존재하면 true, 아니면 false를 반환합니다.
  Future<bool> hasFamily() async {
    final user = await _repository.getCurrentUser();
    return user?.familyId != null && user!.familyId!.isNotEmpty;
  }
}

/// 로그아웃을 처리하는 유스케이스입니다.
///
/// - FirebaseAuth 및 연결된 소셜 로그인 세션을 정리합니다.
class LogoutUseCase {
  final AuthRepository _repository;

  LogoutUseCase(this._repository);

  /// 로그아웃을 수행합니다.
  ///
  /// - 호출이 완료되면 `authStateChanges()` 스트림에서 null이 발행되어
  ///   Riverpod/GoRouter가 자동으로 로그인 화면으로 리다이렉션하게 됩니다.
  Future<void> call() async {
    await _repository.signOut();
  }
}


