import 'package:dartz/dartz.dart';
import 'package:pastoral/core/error/failures.dart';
import 'package:pastoral/features/livestock/domain/entities/livestock_entity.dart';
import 'package:pastoral/features/livestock/domain/repositories/livestock_repository.dart';

class GetLivestockForUserUseCase {
  final LivestockRepository repository;

  GetLivestockForUserUseCase(this.repository);

  Future<Either<Failure, List<LivestockEntity>>> call(String userId) async {
    return await repository.getLivestockForUser(userId);
  }
}

class AddLivestockUseCase {
  final LivestockRepository repository;

  AddLivestockUseCase(this.repository);

  Future<Either<Failure, LivestockEntity>> call(
    LivestockEntity livestock,
  ) async {
    return await repository.addLivestock(livestock);
  }
}

class UpdateHealthUseCase {
  final LivestockRepository repository;

  UpdateHealthUseCase(this.repository);

  Future<Either<Failure, LivestockEntity>> call(
    String livestockId,
    HealthStatus newStatus,
  ) async {
    return await repository.updateHealth(livestockId, newStatus);
  }
}

class LogFeedingUseCase {
  final LivestockRepository repository;

  LogFeedingUseCase(this.repository);

  Future<Either<Failure, void>> call(
    String livestockId,
    String feedNote,
  ) async {
    return await repository.logFeeding(livestockId, feedNote);
  }
}
