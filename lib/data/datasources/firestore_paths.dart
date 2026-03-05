import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_constants.dart';

/// Firestore 경로를 한 곳에서 관리하기 위한 유틸리티입니다.
///
/// - 모든 경로는 아래 규칙을 따릅니다.
///   - 공용 데이터: `/artifacts/{appId}/public/data/{collectionName}`
///   - 사용자 데이터: `/artifacts/{appId}/users/{userId}/{collectionName}`
class FirestorePaths {
  FirestorePaths._();

  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// 공용 데이터용 컬렉션 레퍼런스를 반환합니다.
  ///
  /// 예: 가족 정보, 공용 채팅 등
  static CollectionReference<Map<String, dynamic>> publicCollection(
    String collectionName,
  ) {
    return _db
        .collection('artifacts')
        .doc(AppConstants.appId)
        .collection('public')
        .doc('data')
        .collection(collectionName);
  }

  /// 사용자 개인 데이터용 컬렉션 레퍼런스를 반환합니다.
  ///
  /// 예: 사용자의 개인 설정, 초안, 개인 메모 등
  static CollectionReference<Map<String, dynamic>> userCollection({
    required String userId,
    required String collectionName,
  }) {
    return _db
        .collection('artifacts')
        .doc(AppConstants.appId)
        .collection('users')
        .doc(userId)
        .collection(collectionName);
  }

  /// 가족 컬렉션 레퍼런스 (`families`)를 반환합니다.
  static CollectionReference<Map<String, dynamic>> familiesCollection() {
    return publicCollection('families');
  }

  /// 특정 가족 문서 레퍼런스를 반환합니다.
  static DocumentReference<Map<String, dynamic>> familyDoc(String familyId) {
    return familiesCollection().doc(familyId);
  }

  /// 초대/가입 요청(`invitations`) 컬렉션 레퍼런스를 반환합니다.
  ///
  /// - 각 가족 문서 아래에 존재하는 하위 컬렉션입니다.
  static CollectionReference<Map<String, dynamic>> familyInvitationsCollection(
    String familyId,
  ) {
    return familyDoc(familyId).collection('invitations');
  }

  /// 사용자의 프로필 단일 문서 레퍼런스입니다.
  ///
  /// - 경로: `/artifacts/{appId}/users/{userId}/profile/info`
  static DocumentReference<Map<String, dynamic>> userProfileDoc(
    String userId,
  ) {
    return _db
        .collection('artifacts')
        .doc(AppConstants.appId)
        .collection('users')
        .doc(userId)
        .collection('profile')
        .doc('info');
  }

  /// 가족 전체 채팅방 등을 저장할 `chats` 공용 컬렉션 레퍼런스입니다.
  ///
  /// - 경로: `/artifacts/{appId}/public/data/chats`
  static CollectionReference<Map<String, dynamic>> chatsCollection() {
    return publicCollection('chats');
  }
}
