import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pastoral/features/auth/domain/entities/user_entity.dart';
import 'package:pastoral/features/auth/data/models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login(String email, String password);
  Future<UserModel> register(
    String name,
    String email,
    String password,
    UserRole role,
  );
  Future<void> logout();
  Future<UserModel?> getCurrentUser();
}

class SupabaseAuthDataSource implements AuthRemoteDataSource {
  final SupabaseClient client;

  SupabaseAuthDataSource({required this.client});

  @override
  Future<UserModel> login(String email, String password) async {
    final response = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    if (response.user == null) throw Exception('Login failed');
    final profile = await client
        .from('profiles')
        .select()
        .eq('id', response.user!.id)
        .single();
    return UserModel.fromJson(profile);
  }

  @override
  Future<UserModel> register(
    String name,
    String email,
    String password,
    UserRole role,
  ) async {
    final response = await client.auth.signUp(
      email: email,
      password: password,
      data: {'name': name, 'role': role.name},
    );
    if (response.user == null) throw Exception('Registration failed');
    // Wait briefly for trigger to create profile
    await Future.delayed(const Duration(milliseconds: 500));
    final profile = await client
        .from('profiles')
        .select()
        .eq('id', response.user!.id)
        .single();
    return UserModel.fromJson(profile);
  }

  @override
  Future<void> logout() async {
    await client.auth.signOut();
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final user = client.auth.currentUser;
    if (user == null) return null;
    try {
      final profile = await client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();
      return UserModel.fromJson(profile);
    } catch (_) {
      return null;
    }
  }
}
