import 'package:dartz/dartz.dart';
import 'package:pastoral/core/error/failures.dart';
import 'package:pastoral/features/livestock/domain/entities/livestock_entity.dart';

abstract class LivestockRepository {
  Future<Either<Failure, LivestockEntity>> addLivestock(
    LivestockEntity livestock,
  );
  Future<Either<Failure, List<LivestockEntity>>> getLivestockForUser(
    String userId,
  );
  Future<Either<Failure, LivestockEntity>> updateHealth(
    String livestockId,
    HealthStatus newStatus,
  );
  Future<Either<Failure, void>> logFeeding(String livestockId, String feedNote);
}
