import '../entities/models.dart';

/// 가족 그룹 관련 도메인 인터페이스입니다.
///
/// - Firestore 등 구체 저장소 구현은 data 레이어에서 담당합니다.
abstract class FamilyRepository {
  /// 새로운 가족을 생성합니다.
  ///
  /// - [name]: 가족 이름
  /// - [creator]: 가족을 생성하는 사용자 (리더가 됨)
  /// - 결과로 생성된 [FamilyEntity]를 반환합니다.
  Future<FamilyEntity> createFamily({
    required String name,
    required UserEntity creator,
  });

  /// 초대 코드로 가족에 가입 요청을 보냅니다.
  ///
  /// - [code]: 6자리 초대 코드
  /// - [user]: 가입을 요청하는 사용자
  /// - 실제 Firestore에는 `invitations` 하위 컬렉션에
  ///   'pending' 상태의 요청 문서를 추가합니다.
  Future<void> joinFamilyByCode({
    required String code,
    required UserEntity user,
  });

  /// 리더가 특정 가입 요청을 승인합니다.
  ///
  /// - [invitation]: 승인할 초대/가입 요청 엔티티
  /// - 이 작업은 다음을 원자적으로 처리해야 합니다.
  ///   1) 대상 사용자의 `familyId`와 `role` 업데이트
  ///   2) 가족 문서의 `memberUids`에 대상 사용자 UID 추가
  ///   3) 가족 전체 채팅방 ID를 대상 사용자의 `chatIds`에 추가
  Future<void> approveMember({
    required InvitationEntity invitation,
  });

  /// 현재 사용자가 속한 가족 정보를 구독합니다.
  ///
  /// - 로그인된 사용자의 UID를 기준으로 가족 정보를 조회/구독합니다.
  /// - 가족이 없으면 `null`을 발행합니다.
  Stream<FamilyEntity?> watchCurrentFamily({
    required String uid,
  });

  /// 현재 사용자의 가입 요청/초대 대기 상태를 구독합니다.
  ///
  /// - 'pending' 상태의 초대/요청이 존재하면 true, 아니면 false를 발행합니다.
  Stream<bool> watchPendingInvitation({
    required String uid,
  });
}

