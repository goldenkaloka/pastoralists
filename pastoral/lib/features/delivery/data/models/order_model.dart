import 'package:pastoral/features/delivery/domain/entities/order_entity.dart';

class OrderModel extends OrderEntity {
  const OrderModel({
    required super.id,
    required super.productId,
    required super.buyerId,
    required super.sellerId,
    super.driverId,
    required super.status,
    required super.pickupLatitude,
    required super.pickupLongitude,
    required super.deliveryLatitude,
    required super.deliveryLongitude,
    super.deliveryAddress,
    super.createdAt,
    super.deliveryFee,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      productId: json['product_id'] as String,
      buyerId: json['buyer_id'] as String,
      sellerId: json['seller_id'] as String,
      driverId: json['driver_id'] as String?,
      status: OrderStatus.values.firstWhere((e) {
        final s = json['status'] as String? ?? 'pending';
        final enumValue = s == 'picked_up'
            ? 'pickedUp'
            : (s == 'in_transit' ? 'inTransit' : s);
        return e.name == enumValue;
      }, orElse: () => OrderStatus.pending),
      pickupLatitude: (json['pickup_lat'] as num? ?? 0).toDouble(),
      pickupLongitude: (json['pickup_lng'] as num? ?? 0).toDouble(),
      deliveryLatitude: (json['delivery_lat'] as num? ?? 0).toDouble(),
      deliveryLongitude: (json['delivery_lng'] as num? ?? 0).toDouble(),
      deliveryAddress: json['delivery_address'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      deliveryFee: (json['delivery_fee'] as num? ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'buyer_id': buyerId,
      'seller_id': sellerId,
      'driver_id': driverId,
      'status': status.name == 'pickedUp'
          ? 'picked_up'
          : (status.name == 'inTransit' ? 'in_transit' : status.name),
      'pickup_lat': pickupLatitude,
      'pickup_lng': pickupLongitude,
      'delivery_lat': deliveryLatitude,
      'delivery_lng': deliveryLongitude,
      'delivery_address': deliveryAddress,
      'delivery_fee': deliveryFee,
    };
  }
}
