import 'package:equatable/equatable.dart';

enum OrderStatus {
  pending,
  accepted,
  pickedUp,
  inTransit,
  delivered,
  cancelled,
}

class OrderEntity extends Equatable {
  final String id;
  final String productId;
  final String buyerId;
  final String sellerId;
  final String? driverId;
  final OrderStatus status;
  final double pickupLatitude;
  final double pickupLongitude;
  final double deliveryLatitude;
  final double deliveryLongitude;
  final String? deliveryAddress;
  final DateTime? createdAt;
  final double deliveryFee;

  const OrderEntity({
    required this.id,
    required this.productId,
    required this.buyerId,
    required this.sellerId,
    this.driverId,
    required this.status,
    required this.pickupLatitude,
    required this.pickupLongitude,
    required this.deliveryLatitude,
    required this.deliveryLongitude,
    this.deliveryAddress,
    this.createdAt,
    this.deliveryFee = 0,
  });

  @override
  List<Object?> get props => [
    id,
    productId,
    buyerId,
    sellerId,
    driverId,
    status,
    pickupLatitude,
    pickupLongitude,
    deliveryLatitude,
    deliveryLongitude,
    deliveryAddress,
    createdAt,
    deliveryFee,
  ];
}
