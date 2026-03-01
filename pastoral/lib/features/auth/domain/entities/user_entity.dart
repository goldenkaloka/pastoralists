import 'package:equatable/equatable.dart';

enum UserRole { pastoralist, buyer, driver, vet }

class UserEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? avatarUrl;

  const UserEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.avatarUrl,
  });

  @override
  List<Object?> get props => [id, name, email, role, avatarUrl];
}
