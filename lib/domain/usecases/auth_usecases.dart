import '../entities/models.dart';
import '../repositories/auth_repository.dart';

/// 이메일 회원가입 유스케이스
class SignUpWithEmail {
  final AuthRepository _repository;

  SignUpWithEmail(this._repository);

  Future<UserEntity> call({
    required String email,
    required String password,
    String? displayName,
  }) {
    return _repository.signUpWithEmail(
      email: email,
      password: password,
      displayName: displayName,
    );
  }
}

/// 이메일 로그인 유스케이스
class SignInWithEmail {
  final AuthRepository _repository;

  SignInWithEmail(this._repository);

  Future<UserEntity> call({
    required String email,
    required String password,
  }) {
    return _repository.signInWithEmail(
      email: email,
      password: password,
    );
  }
}

/// 현재 사용자 조회 유스케이스
class GetCurrentUser {
  final AuthRepository _repository;

  GetCurrentUser(this._repository);

  Future<UserEntity?> call() {
    return _repository.getCurrentUser();
  }
}

/// 인증 상태 스트림 구독 유스케이스
class WatchAuthState {
  final AuthRepository _repository;

  WatchAuthState(this._repository);

  Stream<UserEntity?> call() {
    return _repository.authStateChanges();
  }
}

