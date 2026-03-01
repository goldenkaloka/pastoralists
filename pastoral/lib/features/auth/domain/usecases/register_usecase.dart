import 'package:dartz/dartz.dart';
import 'package:pastoral/core/error/failures.dart';
import 'package:pastoral/features/auth/domain/entities/user_entity.dart';
import 'package:pastoral/features/auth/domain/repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository repository;

  RegisterUseCase(this.repository);

  Future<Either<Failure, UserEntity>> call(
    String name,
    String email,
    String password,
    UserRole role,
  ) async {
    return await repository.register(name, email, password, role);
  }
}
