part of 'livestock_bloc.dart';

abstract class LivestockEvent extends Equatable {
  const LivestockEvent();

  @override
  List<Object> get props => [];
}

class LoadLivestock extends LivestockEvent {
  final String userId;
  const LoadLivestock(this.userId);

  @override
  List<Object> get props => [userId];
}

class AddLivestock extends LivestockEvent {
  final LivestockEntity livestock;
  const AddLivestock(this.livestock);

  @override
  List<Object> get props => [livestock];
}

class UpdateLivestockHealth extends LivestockEvent {
  final String livestockId;
  final HealthStatus newStatus;

  const UpdateLivestockHealth(this.livestockId, this.newStatus);

  @override
  List<Object> get props => [livestockId, newStatus];
}

class LogLivestockFeeding extends LivestockEvent {
  final String livestockId;
  final String feedNote;

  const LogLivestockFeeding(this.livestockId, this.feedNote);

  @override
  List<Object> get props => [livestockId, feedNote];
}
