import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pastoral/features/livestock/domain/entities/livestock_entity.dart';
import 'package:pastoral/features/livestock/domain/usecases/livestock_usecases.dart';

part 'livestock_event.dart';
part 'livestock_state.dart';

class LivestockBloc extends Bloc<LivestockEvent, LivestockState> {
  final GetLivestockForUserUseCase getLivestockUseCase;
  final AddLivestockUseCase addLivestockUseCase;
  final UpdateHealthUseCase updateHealthUseCase;
  final LogFeedingUseCase logFeedingUseCase;

  LivestockBloc({
    required this.getLivestockUseCase,
    required this.addLivestockUseCase,
    required this.updateHealthUseCase,
    required this.logFeedingUseCase,
  }) : super(LivestockInitial()) {
    on<LoadLivestock>(_onLoadLivestock);
    on<AddLivestock>(_onAddLivestock);
    on<UpdateLivestockHealth>(_onUpdateLivestockHealth);
    on<LogLivestockFeeding>(_onLogLivestockFeeding);
  }

  Future<void> _onLoadLivestock(
    LoadLivestock event,
    Emitter<LivestockState> emit,
  ) async {
    emit(LivestockLoading());
    final failureOrLivestock = await getLivestockUseCase(event.userId);
    emit(
      failureOrLivestock.fold(
        (failure) => LivestockError(failure.message),
        (livestockList) => LivestockLoaded(livestockList),
      ),
    );
  }

  Future<void> _onAddLivestock(
    AddLivestock event,
    Emitter<LivestockState> emit,
  ) async {
    emit(LivestockLoading());
    final failureOrSuccess = await addLivestockUseCase(event.livestock);
    emit(
      failureOrSuccess.fold(
        (failure) => LivestockError(failure.message),
        (_) => const LivestockOperationSuccess('Livestock added successfully'),
      ),
    );
    // Reload logic could go here or be handled by UI
  }

  Future<void> _onUpdateLivestockHealth(
    UpdateLivestockHealth event,
    Emitter<LivestockState> emit,
  ) async {
    emit(LivestockLoading());
    final failureOrSuccess = await updateHealthUseCase(
      event.livestockId,
      event.newStatus,
    );
    emit(
      failureOrSuccess.fold(
        (failure) => LivestockError(failure.message),
        (_) => const LivestockOperationSuccess('Health updated successfully'),
      ),
    );
  }

  Future<void> _onLogLivestockFeeding(
    LogLivestockFeeding event,
    Emitter<LivestockState> emit,
  ) async {
    emit(LivestockLoading());
    final failureOrSuccess = await logFeedingUseCase(
      event.livestockId,
      event.feedNote,
    );
    emit(
      failureOrSuccess.fold(
        (failure) => LivestockError(failure.message),
        (_) => const LivestockOperationSuccess('Feeding logged successfully'),
      ),
    );
  }
}
