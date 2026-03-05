/// 도메인 레이어에서 사용하는 핵심 엔티티 정의 파일입니다.
///
/// - 이 레이어에서는 외부 패키지(Firestore의 `Timestamp` 등)에 직접 의존하지 않고,
///   최대한 순수 Dart 타입(`String`, `DateTime`, `List<String>` 등)만 사용합니다.
/// - 실제 Firestore <-> Entity 변환(예: `Timestamp` 처리)은
///   `data/models` 레이어에서 담당하도록 분리합니다.

/// [UserEntity] 사용자 정보
class UserEntity {
  /// Firebase Authentication의 UID
  final String uid;

  /// 사용자 이메일
  final String email;

  /// 표시 이름 (닉네임 등, 선택 사항)
  final String? displayName;

  /// 프로필 이미지 URL (선택 사항)
  ///
  /// - 소셜 로그인(구글/애플/카카오)에서 제공하는 프로필 사진 URL 또는
  ///   사용자가 직접 등록한 사진의 URL을 저장합니다.
  final String? profileImageUrl;

  /// 소속된 가족 ID (null이면 아직 가족 그룹에 속하지 않음)
  final String? familyId;

  /// 역할: 'leader'(가족 생성자) 또는 'member'
  final String role;

  /// 사용자가 어떤 방식으로 인증되었는지 나타내는 값입니다.
  ///
  /// - 예: 'email', 'google', 'apple', 'kakao'
  final String? authProvider;

  /// 사용자가 참여 중인 채팅방 ID 목록
  ///
  /// - 가족 전체 채팅방 ID, 1:1 채팅방 ID 등 다양한 채팅방을 포함할 수 있습니다.
  final List<String> chatIds;

  UserEntity({
    required this.uid,
    required this.email,
    this.displayName,
    this.profileImageUrl,
    this.familyId,
    this.role = 'member',
    this.authProvider,
    this.chatIds = const [],
  });

  /// 도메인 레이어 관점의 단순 Map 변환 메서드입니다.
  ///
  /// - Firestore 저장 시에는 이 Map을 기반으로 `data/models`에서
  ///   추가 변환(예: Timestamp 처리)을 수행할 수 있습니다.
  Map<String, dynamic> toMap() => {
        'uid': uid,
        'email': email,
        'displayName': displayName,
        'profileImageUrl': profileImageUrl,
        'familyId': familyId,
        'role': role,
        'authProvider': authProvider,
        'chatIds': chatIds,
      };
}

/// [FamilyEntity] 가족 그룹 정보
class FamilyEntity {
  /// 가족 그룹 고유 ID (Firestore document ID 등)
  final String familyId;

  /// 가족 이름 (예: "홍길동네 첫 타임캡슐")
  final String familyName;

  /// 가족 그룹 리더(생성자)의 UID
  final String leaderUid;

  /// 가족 그룹에 합류할 때 사용하는 초대 코드
  final String inviteCode;

  /// 가족에 속한 모든 멤버들의 UID 리스트
  final List<String> memberUids;

  /// 가족 그룹이 생성된 시각
  final DateTime createdAt;

  FamilyEntity({
    required this.familyId,
    required this.familyName,
    required this.leaderUid,
    required this.inviteCode,
    required this.memberUids,
    required this.createdAt,
  });

  /// 도메인 레이어 기준의 Map 변환입니다.
  ///
  /// - Firestore에 바로 저장할 경우, FlutterFire가 `DateTime`을
  ///   자동으로 `Timestamp`로 변환해 주기 때문에 별도 변환이 필요 없습니다.
  /// - 혹은 `data/models`에서 `Timestamp`로 직접 변환해도 됩니다.
  Map<String, dynamic> toMap() => {
        'familyId': familyId,
        'familyName': familyName,
        'leaderUid': leaderUid,
        'inviteCode': inviteCode,
        'memberUids': memberUids,
        'createdAt': createdAt,
      };
}

/// [InvitationEntity] 가입 요청 및 초대
class InvitationEntity {
  /// 초대/요청 문서의 고유 ID
  final String id;

  /// 대상 가족 그룹 ID
  final String familyId;

  /// 요청자 또는 초대자의 UID
  final String senderUid;

  /// 대상자의 UID (초대일 경우 사용, 요청의 경우 리더 UID 등)
  final String receiverUid;

  /// 상태: 'pending', 'approved', 'rejected'
  final String status;

  /// 타입: 'request'(가입요청), 'invite'(초대)
  final String type;

  /// 생성/요청 시각
  final DateTime timestamp;

  InvitationEntity({
    required this.id,
    required this.familyId,
    required this.senderUid,
    required this.receiverUid,
    this.status = 'pending',
    required this.type,
    required this.timestamp,
  });

  /// 초대/요청 정보를 Map으로 변환합니다.
  ///
  /// - 저장소 구현체에서 이 Map을 사용해 Firestore 등에 저장할 수 있습니다.
  Map<String, dynamic> toMap() => {
        'id': id,
        'familyId': familyId,
        'senderUid': senderUid,
        'receiverUid': receiverUid,
        'status': status,
        'type': type,
        'timestamp': timestamp,
      };
}

