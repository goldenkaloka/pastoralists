part of 'livestock_bloc.dart';

abstract class LivestockState extends Equatable {
  const LivestockState();

  @override
  List<Object> get props => [];
}

class LivestockInitial extends LivestockState {}

class LivestockLoading extends LivestockState {}

class LivestockLoaded extends LivestockState {
  final List<LivestockEntity> livestockList;

  const LivestockLoaded(this.livestockList);

  @override
  List<Object> get props => [livestockList];
}

class LivestockOperationSuccess extends LivestockState {
  final String message;
  const LivestockOperationSuccess(this.message);

  @override
  List<Object> get props => [message];
}

class LivestockError extends LivestockState {
  final String message;

  const LivestockError(this.message);

  @override
  List<Object> get props => [message];
}
