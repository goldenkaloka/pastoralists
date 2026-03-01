import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pastoral/features/auth/domain/entities/user_entity.dart';
import 'package:pastoral/features/auth/domain/repositories/auth_repository.dart';
import 'package:pastoral/features/auth/domain/usecases/login_usecase.dart';
import 'package:pastoral/core/error/failures.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late LoginUseCase usecase;
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    usecase = LoginUseCase(mockAuthRepository);
  });

  const tEmail = 'test@example.com';
  const tPassword = 'password123';
  const tUser = UserEntity(
    id: '1',
    name: 'Test User',
    email: tEmail,
    role: UserRole.pastoralist,
  );

  test('should return UserEntity when login is successful', () async {
    // arrange
    when(
      () => mockAuthRepository.login(tEmail, tPassword),
    ).thenAnswer((_) async => const Right(tUser));

    // act
    final result = await usecase(tEmail, tPassword);

    // assert
    expect(result, const Right(tUser));
    verify(() => mockAuthRepository.login(tEmail, tPassword)).called(1);
    verifyNoMoreInteractions(mockAuthRepository);
  });

  test('should return Failure when login is unsuccessful', () async {
    // arrange
    when(
      () => mockAuthRepository.login(tEmail, tPassword),
    ).thenAnswer((_) async => const Left(ServerFailure('Invalid credentials')));

    // act
    final result = await usecase(tEmail, tPassword);

    // assert
    expect(result, const Left(ServerFailure('Invalid credentials')));
    verify(() => mockAuthRepository.login(tEmail, tPassword)).called(1);
  });
}
