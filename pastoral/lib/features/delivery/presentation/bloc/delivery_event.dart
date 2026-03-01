part of 'delivery_bloc.dart';

abstract class DeliveryEvent extends Equatable {
  const DeliveryEvent();

  @override
  List<Object> get props => [];
}

class CreateDeliveryOrder extends DeliveryEvent {
  final OrderEntity order;

  const CreateDeliveryOrder(this.order);

  @override
  List<Object> get props => [order];
}

class LoadUserOrders extends DeliveryEvent {
  final String userId;
  final String role; // 'buyer', 'seller', or 'driver'

  const LoadUserOrders({required this.userId, required this.role});

  @override
  List<Object> get props => [userId, role];
}

class UpdateOrderStatusEvent extends DeliveryEvent {
  final String orderId;
  final OrderStatus status;

  const UpdateOrderStatusEvent({required this.orderId, required this.status});

  @override
  List<Object> get props => [orderId, status];
}
