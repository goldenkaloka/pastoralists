import 'package:dartz/dartz.dart';
import 'package:pastoral/core/error/failures.dart';
import 'package:pastoral/features/livestock/data/datasources/livestock_remote_data_source.dart';
import 'package:pastoral/features/livestock/data/models/livestock_model.dart';
import 'package:pastoral/features/livestock/domain/entities/livestock_entity.dart';
import 'package:pastoral/features/livestock/domain/repositories/livestock_repository.dart';

class LivestockRepositoryImpl implements LivestockRepository {
  final LivestockRemoteDataSource remoteDataSource;

  LivestockRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<LivestockEntity>>> getLivestockForUser(
    String userId,
  ) async {
    try {
      final result = await remoteDataSource.getLivestockForUser(userId);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, LivestockEntity>> addLivestock(
    LivestockEntity livestock,
  ) async {
    try {
      final model = LivestockModel(
        id: livestock.id,
        ownerId: livestock.ownerId,
        name: livestock.name,
        type: livestock.type,
        weightKg: livestock.weightKg,
        healthStatus: livestock.healthStatus,
        dateOfBirth: livestock.dateOfBirth,
        estimatedMaturityDate: livestock.estimatedMaturityDate,
      );
      final result = await remoteDataSource.addLivestock(model);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, LivestockEntity>> updateHealth(
    String id,
    HealthStatus status,
  ) async {
    try {
      final result = await remoteDataSource.updateHealth(id, status);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logFeeding(String id, String notes) async {
    try {
      await remoteDataSource.logFeeding(id, notes);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
