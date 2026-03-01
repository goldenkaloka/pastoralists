part of 'delivery_bloc.dart';

abstract class DeliveryState extends Equatable {
  const DeliveryState();

  @override
  List<Object> get props => [];
}

class DeliveryInitial extends DeliveryState {}

class DeliveryLoading extends DeliveryState {}

class DeliveryLoaded extends DeliveryState {
  final List<OrderEntity> orders;

  const DeliveryLoaded(this.orders);

  @override
  List<Object> get props => [orders];
}

class DeliveryOperationSuccess extends DeliveryState {
  final String message;
  final OrderEntity? order;

  const DeliveryOperationSuccess(this.message, {this.order});

  @override
  List<Object> get props => [message, if (order != null) order!];
}

class DeliveryError extends DeliveryState {
  final String message;

  const DeliveryError(this.message);

  @override
  List<Object> get props => [message];
}
