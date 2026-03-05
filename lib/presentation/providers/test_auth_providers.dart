import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../domain/entities/models.dart';
import 'auth_providers.dart';

/// 테스트 로그인 시 주입할 가상 사용자 (Bypass Auth용)
/// - UID: 'test-user', familyId: 'f123' 으로 즉시 / 홈 진입
UserEntity get mockTestUser => UserEntity(
      uid: 'test-user',
      email: 'test@test.com',
      displayName: '테스트유저',
      familyId: 'f123',
      role: 'leader',
      authProvider: 'email',
      chatIds: ['chat1'],
    );

/// 테스트 로그인 시 주입할 가상 가족 (Bypass Auth용)
FamilyEntity get mockTestFamily => FamilyEntity(
      familyId: 'f123',
      familyName: '축복이네',
      leaderUid: 'test-user',
      inviteCode: '123456',
      memberUids: ['test-user'],
      createdAt: DateTime.now(),
    );

/// 개발/테스트 시 auth를 우회하여 사용할 가상 사용자입니다.
///
/// - "테스트 로그인" 버튼 클릭 시 여기에 mock [UserEntity]를 넣으면
///   [effectiveAuthStateProvider]가 이 값을 사용해 즉시 홈으로 진입합니다.
final testUserOverrideProvider =
    StateProvider<UserEntity?>((ref) => null);

/// 개발/테스트 시 가족 정보를 우회하여 사용할 가상 가족입니다.
///
/// - "테스트 로그인" 시 [testUserOverrideProvider]와 함께 설정하면
///   [effectiveFamilyProvider]가 이 값을 사용합니다.
final testFamilyOverrideProvider =
    StateProvider<FamilyEntity?>((ref) => null);

/// 실제 인증 스트림과 테스트 오버라이드를 합친 "유효한 로그인 사용자"입니다.
///
/// - 테스트 유저가 설정되어 있으면 해당 유저를 반환하고,
///   없으면 [authStateProvider]의 값을 그대로 사용합니다.
final effectiveAuthStateProvider = Provider<AsyncValue<UserEntity?>>((ref) {
  final testUser = ref.watch(testUserOverrideProvider);
  if (testUser != null) {
    return AsyncValue.data(testUser);
  }
  return ref.watch(authStateProvider);
});

/// 실제 가족 스트림과 테스트 오버라이드를 합친 "유효한 가족 정보"입니다.
///
/// - 테스트 가족이 설정되어 있으면 해당 가족을 반환하고,
///   없으면 [currentFamilyProvider]의 값을 사용합니다.
final effectiveFamilyProvider = Provider<AsyncValue<FamilyEntity?>>((ref) {
  final testFamily = ref.watch(testFamilyOverrideProvider);
  if (testFamily != null) {
    return AsyncValue.data(testFamily);
  }
  return ref.watch(currentFamilyProvider);
});
