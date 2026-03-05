import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/firebase_family_repository.dart';
import '../../domain/entities/models.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/family_repository.dart';

/// Firebase 기반 AuthRepository 구현체를 주입하는 프로바이더입니다.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl();
});

/// Firebase 기반 FamilyRepository 구현체를 주입하는 프로바이더입니다.
final familyRepositoryProvider = Provider<FamilyRepository>((ref) {
  return FirebaseFamilyRepository();
});

/// 현재 인증 상태를 구독하는 프로바이더입니다.
///
/// - 로그인/로그아웃 시 자동으로 재빌드됩니다.
final authStateProvider = StreamProvider<UserEntity?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo.authStateChanges();
});

/// 현재 로그인한 사용자 정보를 Future로 한 번 조회하는 프로바이더입니다.
final currentUserFutureProvider = FutureProvider<UserEntity?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo.getCurrentUser();
});

/// 현재 사용자가 속한 가족 정보를 구독하는 프로바이더입니다.
final currentFamilyProvider = StreamProvider<FamilyEntity?>((ref) {
  final auth = ref.watch(authStateProvider).value;
  if (auth == null) {
    // 로그인하지 않은 경우 가족 정보가 없으므로 null 스트림을 반환합니다.
    return Stream<FamilyEntity?>.empty();
  }

  final familyRepo = ref.watch(familyRepositoryProvider);
  return familyRepo.watchCurrentFamily(uid: auth.uid);
});

/// 현재 사용자의 가입 대기 상태를 구독하는 프로바이더입니다.
final pendingInvitationProvider = StreamProvider<bool>((ref) {
  final auth = ref.watch(authStateProvider).value;
  if (auth == null) {
    return Stream<bool>.value(false);
  }
  final familyRepo = ref.watch(familyRepositoryProvider);
  return familyRepo.watchPendingInvitation(uid: auth.uid);
});

