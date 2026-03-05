import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/models.dart';
import '../../domain/repositories/family_repository.dart';
import '../datasources/firestore_paths.dart';

/// Firebase Firestore 기반 가족 리포지토리 구현체입니다.
class FirebaseFamilyRepository implements FamilyRepository {
  final FirebaseFirestore _db;

  FirebaseFamilyRepository({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  /// 6자리 랜덤 초대 코드를 생성합니다. (예: 491027)
  String _generateInviteCode() {
    final random = Random.secure();
    final code = random.nextInt(900000) + 100000; // 100000 ~ 999999
    return code.toString();
  }

  @override
  Future<FamilyEntity> createFamily({
    required String name,
    required UserEntity creator,
  }) async {
    final familiesRef = FirestorePaths.familiesCollection();
    final newFamilyDoc = familiesRef.doc();

    // 가족 전체 채팅방 컬렉션 및 문서 생성
    final chatsRef = FirestorePaths.chatsCollection();
    final familyChatDoc = chatsRef.doc();

    final inviteCode = _generateInviteCode();
    final now = DateTime.now();

    final entity = FamilyEntity(
      familyId: newFamilyDoc.id,
      familyName: name,
      leaderUid: creator.uid,
      inviteCode: inviteCode,
      memberUids: [creator.uid],
      createdAt: now,
    );

    // 트랜잭션을 사용해 다음을 한 번에 처리합니다.
    // 1) 가족 문서 생성
    // 2) 가족 전체 채팅방 문서 생성
    // 3) 사용자 프로필에 familyId, role, chatIds 업데이트
    await _db.runTransaction((txn) async {
      // 1) 가족 문서 생성
      txn.set(newFamilyDoc, entity.toMap());

      // 2) 가족 전체 채팅방 문서 생성
      txn.set(familyChatDoc, {
        'chatId': familyChatDoc.id,
        'familyId': entity.familyId,
        'name': '${name} 가족 채팅방',
        'type': 'family',
        'memberUids': [creator.uid],
        'createdAt': now,
      });

      // 3) 사용자 프로필 문서 업데이트
      final profileRef = FirestorePaths.userProfileDoc(creator.uid);
      txn.set(
        profileRef,
        {
          'familyId': entity.familyId,
          'role': 'leader',
          'chatIds': FieldValue.arrayUnion([familyChatDoc.id]),
        },
        SetOptions(merge: true),
      );
    });

    return entity;
  }

  @override
  Future<void> joinFamilyByCode({
    required String code,
    required UserEntity user,
  }) async {
    // 초대 코드로 가족 문서를 찾습니다.
    final familiesRef = FirestorePaths.familiesCollection();
    final query = await familiesRef
        .where('inviteCode', isEqualTo: code)
        .limit(1)
        .get();

    if (query.docs.isEmpty) {
      throw StateError('해당 초대 코드를 가진 가족을 찾을 수 없습니다.');
    }

    final familyDoc = query.docs.first;
    final familyId = familyDoc.id;
    final data = familyDoc.data();

    final leaderUid = data['leaderUid'] as String? ?? '';

    // 가족 문서 아래 invitations 하위 컬렉션에 가입 요청을 추가합니다.
    final invitationsRef =
        FirestorePaths.familyInvitationsCollection(familyId);

    final newInvitationRef = invitationsRef.doc();
    final now = DateTime.now();

    final invitation = InvitationEntity(
      id: newInvitationRef.id,
      familyId: familyId,
      senderUid: user.uid,
      receiverUid: leaderUid,
      status: 'pending',
      type: 'request',
      timestamp: now,
    );

    await newInvitationRef.set(invitation.toMap());
  }

  @override
  Stream<FamilyEntity?> watchCurrentFamily({required String uid}) {
    final familiesRef = FirestorePaths.familiesCollection();

    // 사용자가 멤버로 포함된 가족이 있는지 확인하기 위한 쿼리입니다.
    return familiesRef
        .where('memberUids', arrayContains: uid)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isEmpty) {
        return null;
      }
      final doc = snapshot.docs.first;
      final data = doc.data();
      return FamilyEntity(
        familyId: doc.id,
        familyName: data['familyName'] as String? ?? '',
        leaderUid: data['leaderUid'] as String? ?? '',
        inviteCode: data['inviteCode'] as String? ?? '',
        memberUids: List<String>.from(data['memberUids'] as List? ?? []),
        createdAt: (data['createdAt'] as Timestamp).toDate(),
      );
    });
  }

  @override
  Stream<bool> watchPendingInvitation({required String uid}) {
    // 모든 가족의 하위 invitations 컬렉션을 대상으로 하는 collectionGroup 쿼리입니다.
    return _db
        .collectionGroup('invitations')
        .where('receiverUid', isEqualTo: uid)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) => snapshot.docs.isNotEmpty);
  }

  @override
  Future<void> approveMember({required InvitationEntity invitation}) async {
    // 1) 초대 문서 레퍼런스
    final invitationRef = FirestorePaths.familyInvitationsCollection(
      invitation.familyId,
    ).doc(invitation.id);

    // 2) 가족 문서 및 전체 채팅방 쿼리
    final familyRef = FirestorePaths.familyDoc(invitation.familyId);
    final chatsRef = FirestorePaths.chatsCollection();

    await _db.runTransaction((txn) async {
      final familySnap = await txn.get(familyRef);
      if (!familySnap.exists) {
        throw StateError('가족 문서를 찾을 수 없습니다.');
      }

      final familyData = familySnap.data()!;
      final memberUids =
          List<String>.from(familyData['memberUids'] as List? ?? []);

      // 이미 멤버라면 중복 추가하지 않습니다.
      if (!memberUids.contains(invitation.senderUid)) {
        memberUids.add(invitation.senderUid);
      }

      // 가족 전체 채팅방 찾기 (해당 familyId를 가진 채팅방 하나를 사용)
      final chatQuery = await chatsRef
          .where('familyId', isEqualTo: invitation.familyId)
          .limit(1)
          .get();

      if (chatQuery.docs.isEmpty) {
        throw StateError('가족 전체 채팅방을 찾을 수 없습니다.');
      }

      final chatDoc = chatQuery.docs.first;
      final chatId = chatDoc.id;

      // 1) 초대 상태를 approved로 변경
      txn.update(invitationRef, {'status': 'approved'});

      // 2) 가족 문서의 memberUids 업데이트
      txn.update(familyRef, {
        'memberUids': memberUids,
      });

      // 3) 대상 사용자의 프로필 문서 업데이트
      final profileRef =
          FirestorePaths.userProfileDoc(invitation.senderUid);
      txn.set(
        profileRef,
        {
          'familyId': invitation.familyId,
          'role': 'member',
          'chatIds': FieldValue.arrayUnion([chatId]),
        },
        SetOptions(merge: true),
      );
    });
  }
}

