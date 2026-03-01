import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pastoral/features/livestock/domain/entities/livestock_entity.dart';
import 'package:pastoral/features/livestock/domain/repositories/livestock_repository.dart';
import 'package:pastoral/features/livestock/domain/usecases/livestock_usecases.dart';

class MockLivestockRepository extends Mock implements LivestockRepository {}

void main() {
  late AddLivestockUseCase usecase;
  late MockLivestockRepository mockRepository;

  setUp(() {
    mockRepository = MockLivestockRepository();
    usecase = AddLivestockUseCase(mockRepository);
  });

  final tLivestock = LivestockEntity(
    id: '1',
    ownerId: 'user1',
    name: 'Bessie',
    type: LivestockType.cow,
    weightKg: 450.0,
    healthStatus: HealthStatus.good,
    dateOfBirth: DateTime(2022, 1, 1),
    estimatedMaturityDate: DateTime(2024, 1, 1),
  );

  test('should return added LivestockEntity from the repository', () async {
    // arrange
    when(
      () => mockRepository.addLivestock(tLivestock),
    ).thenAnswer((_) async => Right(tLivestock));

    // act
    final result = await usecase(tLivestock);

    // assert
    expect(result, Right(tLivestock));
    verify(() => mockRepository.addLivestock(tLivestock)).called(1);
    verifyNoMoreInteractions(mockRepository);
  });
}
