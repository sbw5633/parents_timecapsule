import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart' as kakao;
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../domain/entities/models.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firestore_paths.dart';

/// Firebase Auth + Firestore 기반 인증 리포지토리 구현체입니다.
///
/// - 도메인 레이어에서 정의한 [AuthRepository] 인터페이스를 구현합니다.
/// - 이 구현체는 data 레이어에 위치하며,
///   Firebase 관련 상세 구현을 모두 이곳에 숨깁니다.
class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth;

  FirebaseAuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? db, // 예약 파라미터: 필요 시 Firestore 인스턴스를 주입할 수 있습니다.
  }) : _auth = auth ?? FirebaseAuth.instance;

  /// Firebase User 객체를 도메인 [UserEntity]로 변환합니다.
  ///
  /// - Firestore에 별도의 프로필 문서가 있다면 그 정보를 우선으로 사용하고,
  ///   없으면 Firebase Auth의 기본 정보로 채웁니다.
  Future<UserEntity?> _mapUser(User? user) async {
    if (user == null) return null;

    final profileRef = FirestorePaths.userProfileDoc(user.uid);
    final profileSnap = await profileRef.get();

    if (profileSnap.exists) {
      final data = profileSnap.data()!;
      return UserEntity(
        uid: user.uid,
        email: data['email'] as String? ?? user.email ?? '',
        displayName: data['displayName'] as String? ?? user.displayName,
        profileImageUrl: data['profileImageUrl'] as String? ??
            data['photoUrl'] as String? ??
            user.photoURL,
        familyId: data['familyId'] as String?,
        role: data['role'] as String? ?? 'member',
        authProvider: data['authProvider'] as String?,
        chatIds: List<String>.from(data['chatIds'] as List? ?? const []),
      );
    }

    // 프로필 문서가 없다면 기본 값을 생성해 저장합니다.
    final entity = UserEntity(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      profileImageUrl: user.photoURL,
      familyId: null,
      role: 'member',
      authProvider: 'email',
      chatIds: const [],
    );

    await profileRef.set(entity.toMap());
    return entity;
  }

  @override
  Future<UserEntity> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    // Firebase Auth에 계정을 생성합니다.
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // displayName이 있다면 프로필에 반영합니다.
    if (displayName != null && displayName.isNotEmpty) {
      await credential.user?.updateDisplayName(displayName);
    }

    final user = credential.user;
    if (user == null) {
      throw StateError('회원가입에 성공했지만 사용자 정보를 가져오지 못했습니다.');
    }

    // Firestore에 기본 프로필 문서를 생성합니다.
    final entity = UserEntity(
      uid: user.uid,
      email: email,
      displayName: displayName ?? user.displayName,
      profileImageUrl: user.photoURL,
      familyId: null,
      role: 'member',
      authProvider: 'email',
      chatIds: const [],
    );

    await FirestorePaths.userProfileDoc(user.uid).set(entity.toMap());
    return entity;
  }

  @override
  Future<UserEntity> signInWithEmail({
    required String email,
    required String password,
  }) async {
    // Firebase Auth로 로그인합니다.
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final mapped = await _mapUser(credential.user);
    if (mapped == null) {
      throw StateError('로그인에 성공했지만 사용자 정보를 가져오지 못했습니다.');
    }
    return mapped;
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final user = _auth.currentUser;
    return _mapUser(user);
  }

  @override
  Stream<UserEntity?> authStateChanges() async* {
    await for (final user in _auth.authStateChanges()) {
      yield await _mapUser(user);
    }
  }

  @override
  Future<void> signOut() async {
    // Firebase 인증 세션을 종료합니다.
    await _auth.signOut();

    // Kakao SDK에 저장된 토큰도 함께 정리합니다.
    // - Kakao 계정으로 로그인한 경우에만 의미가 있지만,
    //   여러 번 호출되어도 부작용이 없으므로 항상 시도해도 괜찮습니다.
    try {
      await kakao.UserApi.instance.logout();
    } catch (_) {
      // 네트워크 오류나 로그인 이력이 없는 경우 등은 조용히 무시합니다.
    }
  }

  @override
  Future<UserEntity> signInWithGoogle() async {
    // Firebase Auth의 Google Provider를 사용해 Google 로그인 플로우를 시작합니다.
    //
    // - 내부적으로 Google SDK를 통해 인증 UI를 띄우고, 자격 증명을 획득합니다.
    final userCred = await _auth.signInWithProvider(GoogleAuthProvider());
    final user = userCred.user;
    if (user == null) {
      throw StateError('Google 로그인에 성공했지만 사용자 정보를 가져오지 못했습니다.');
    }

    // 프로필 문서에 Google 정보 및 provider를 저장/머지합니다.
    final profileRef = FirestorePaths.userProfileDoc(user.uid);
    await profileRef.set(
      {
        'email': user.email,
        'displayName': user.displayName,
        'profileImageUrl': user.photoURL,
        'authProvider': 'google',
      },
      SetOptions(merge: true),
    );

    final mapped = await _mapUser(user);
    if (mapped == null) {
      throw StateError('Google 로그인 후 사용자 매핑에 실패했습니다.');
    }
    return mapped;
  }

  @override
  Future<UserEntity> signInWithApple() async {
    // Apple에서 사용자 인증 정보를 가져옵니다.
    final credential = await (Platform.isAndroid
        ? SignInWithApple.getAppleIDCredential(
            scopes: const [
              AppleIDAuthorizationScopes.email,
              AppleIDAuthorizationScopes.fullName,
            ],
            // Android에서는 WebAuthenticationOptions를 반드시 지정해야 합니다.
            webAuthenticationOptions: WebAuthenticationOptions(
              clientId: 'com.teamcapsule.momdadcapsule',
              redirectUri: Uri.parse(
                'https://parents-timecapsule.firebaseapp.com/__/auth/handler',
              ),
            ),
          )
        : SignInWithApple.getAppleIDCredential(
            scopes: const [
              AppleIDAuthorizationScopes.email,
              AppleIDAuthorizationScopes.fullName,
            ],
          ));

    final oauthCredential = OAuthProvider('apple.com').credential(
      idToken: credential.identityToken,
      accessToken: credential.authorizationCode,
    );

    final userCred = await _auth.signInWithCredential(oauthCredential);
    final user = userCred.user;

    if (user == null) {
      throw StateError('Apple 로그인에 성공했지만 사용자 정보를 가져오지 못했습니다.');
    }

    final displayName = credential.givenName != null
        ? '${credential.familyName ?? ''} ${credential.givenName ?? ''}'.trim()
        : user.displayName;

    final profileRef = FirestorePaths.userProfileDoc(user.uid);
    await profileRef.set(
      {
        'email': user.email ?? credential.email,
        'displayName': displayName,
        'authProvider': 'apple',
      },
      SetOptions(merge: true),
    );

    final mapped = await _mapUser(user);
    if (mapped == null) {
      throw StateError('Apple 로그인 후 사용자 매핑에 실패했습니다.');
    }
    return mapped;
  }

  @override
  Future<UserEntity> signInWithKakao() async {
    // 0) 네트워크 상태를 먼저 점검합니다.
    //
    // - 에뮬레이터/디바이스에서 인터넷 연결이 실제로 가능한지 확인한 뒤
    //   Kakao 로그인 페이지를 띄우도록 합니다.
    final connectivity = await Connectivity().checkConnectivity();
    if (connectivity == ConnectivityResult.none) {
      // UI 레이어에서 이 키워드를 감지하여
      // "네트워크 상태가 불안정하여 로그인 페이지를 불러올 수 없습니다." 메시지를 보여줍니다.
      throw Exception('NETWORK_UNSTABLE_FOR_KAKAO');
    }

    // 1) Kakao SDK 설정 정보를 로그로 남겨
    //    패키지명/키해시/네이티브 앱 키가 콘솔 설정과 일치하는지 확인할 수 있도록 합니다.
    try {
      debugPrint('[KakaoLogin] origin: ${kakao.KakaoSdk.origin}');
    } catch (_) {
      // origin 조회 실패는 치명적이지 않으므로 무시합니다.
    }

    // 2) Kakao SDK를 사용해 액세스 토큰을 얻습니다.
    //    - 우선 KakaoTalk 로그인을 시도하고, 실패 시 카카오계정 로그인으로 폴백합니다.
    try {
      if (await kakao.isKakaoTalkInstalled()) {
        try {
          debugPrint('[KakaoLogin] Trying loginWithKakaoTalk');
          await kakao.UserApi.instance
              .loginWithKakaoTalk()
              .timeout(const Duration(seconds: 15));
          debugPrint('[KakaoLogin] loginWithKakaoTalk succeeded');
        } on TimeoutException {
          debugPrint('[KakaoLogin] loginWithKakaoTalk timeout');
          throw Exception('NETWORK_UNSTABLE_FOR_KAKAO');
        } catch (e, s) {
          debugPrint('[KakaoLogin] loginWithKakaoTalk failed: $e\n$s');
          debugPrint('[KakaoLogin] Falling back to loginWithKakaoAccount');
          await kakao.UserApi.instance
              .loginWithKakaoAccount()
              .timeout(const Duration(seconds: 15));
        }
      } else {
        debugPrint('[KakaoLogin] KakaoTalk not installed. Using loginWithKakaoAccount');
        await kakao.UserApi.instance
            .loginWithKakaoAccount()
            .timeout(const Duration(seconds: 15));
      }
    } on TimeoutException {
      debugPrint('[KakaoLogin] Kakao login overall timeout');
      throw Exception('NETWORK_UNSTABLE_FOR_KAKAO');
    } catch (e, s) {
      debugPrint('[KakaoLogin] Kakao login overall failed: $e\n$s');
      rethrow; // 상위(UI)에서 사용자 친화적인 메시지로 처리
    }

    // 3) Kakao 사용자 프로필을 조회합니다.
    final kakaoUser = await kakao.UserApi.instance.me();
    final nickname = kakaoUser.kakaoAccount?.profile?.nickname;
    final profileImageUrl = kakaoUser.kakaoAccount?.profile?.profileImageUrl;
    final kakaoId = kakaoUser.id.toString();
    final kakaoEmail = kakaoUser.kakaoAccount?.email;

    // 4) Firebase Auth와 연동하기 위한 "브릿지 계정"을 생성/로그인합니다.
    //
    // - Firestore에 접근하기 위해서는 FirebaseAuth.currentUser가 반드시 필요합니다.
    // - 카카오 전용 이메일 계정을 하나 만들어서(email/password) Firebase에 연결합니다.
    //
    //   예: kakao:{kakaoId}@kakao.com
    //
    // - 비밀번호는 앱 내부에서만 사용하는 간단한 규칙 기반 문자열입니다.
    //   (실제 서비스에서는 더 안전한 방식과 별도 서버 검증을 권장합니다.)
    final bridgeEmail = 'kakao:$kakaoId@kakao.com';
    final bridgePassword = 'kakao_${kakaoId}_parents_timecapsule';

    UserCredential userCred;
    try {
      // 기존에 만들어둔 카카오 브릿지 계정이 있다면 그대로 로그인합니다.
      userCred = await _auth.signInWithEmailAndPassword(
        email: bridgeEmail,
        password: bridgePassword,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        // 계정이 없다면 새로 생성합니다.
        userCred = await _auth.createUserWithEmailAndPassword(
          email: bridgeEmail,
          password: bridgePassword,
        );
        // 카카오 프로필 닉네임을 Firebase displayName으로도 설정해 둡니다.
        if (nickname != null && nickname.isNotEmpty) {
          await userCred.user?.updateDisplayName(nickname);
        }
      } else {
        // 기타 Firebase Auth 에러는 상위(UI)에서 처리할 수 있도록 그대로 전달합니다.
        rethrow;
      }
    }

    final user = userCred.user;
    if (user == null) {
      throw StateError('Kakao 로그인 후 Firebase 세션을 생성하지 못했습니다.');
    }

    // 5) Firestore 프로필 문서에 Kakao 정보를 저장/머지합니다.
    final profileRef = FirestorePaths.userProfileDoc(user.uid);
    await profileRef.set(
      {
        'email': kakaoEmail ?? bridgeEmail,
        'displayName': nickname ?? '카카오 사용자',
        'profileImageUrl': profileImageUrl,
        'authProvider': 'kakao',
        'kakaoId': kakaoId,
      },
      SetOptions(merge: true),
    );

    final mapped = await _mapUser(user);
    if (mapped == null) {
      throw StateError('Kakao 로그인 후 사용자 매핑에 실패했습니다.');
    }
    return mapped;
  }
}

