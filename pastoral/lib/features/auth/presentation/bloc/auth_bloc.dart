import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pastoral/features/auth/domain/entities/user_entity.dart';
import 'package:pastoral/features/auth/domain/usecases/login_usecase.dart';
import 'package:pastoral/features/auth/domain/usecases/register_usecase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;

  AuthBloc({required this.loginUseCase, required this.registerUseCase})
    : super(AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<LogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final failureOrUser = await loginUseCase(event.email, event.password);
    emit(
      failureOrUser.fold(
        (failure) => AuthFailure(failure.message),
        (user) => AuthSuccess(user),
      ),
    );
  }

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final failureOrUser = await registerUseCase(
      event.name,
      event.email,
      event.password,
      event.role,
    );
    emit(
      failureOrUser.fold(
        (failure) => AuthFailure(failure.message),
        (user) => AuthSuccess(user),
      ),
    );
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      await Supabase.instance.client.auth.signOut();
      emit(AuthInitial());
    } catch (e) {
      emit(AuthFailure('Failed to logout. Please try again.'));
    }
  }
}
