import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_auth_repository.dart';

/// 도메인에서 정의한 [AuthRepository]의 Firebase 기반 기본 구현체입니다.
///
/// - 실제 구현은 [FirebaseAuthRepository]에 모두 들어 있으며,
///   이 클래스는 프로젝트 전역에서 사용할 명시적인 "구현체" 이름을 제공합니다.
class AuthRepositoryImpl extends FirebaseAuthRepository {
  AuthRepositoryImpl({
    FirebaseAuth? auth,
    FirebaseFirestore? db,
  }) : super(auth: auth, db: db);
}

