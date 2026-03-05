import '../entities/models.dart';
import '../repositories/family_repository.dart';

/// 가족 생성 유스케이스
class CreateFamily {
  final FamilyRepository _repository;

  CreateFamily(this._repository);

  Future<FamilyEntity> call({
    required String name,
    required UserEntity creator,
  }) {
    return _repository.createFamily(
      name: name,
      creator: creator,
    );
  }
}

/// 초대 코드로 가족 가입 요청 유스케이스
class JoinFamilyByCode {
  final FamilyRepository _repository;

  JoinFamilyByCode(this._repository);

  Future<void> call({
    required String code,
    required UserEntity user,
  }) {
    return _repository.joinFamilyByCode(
      code: code,
      user: user,
    );
  }
}

