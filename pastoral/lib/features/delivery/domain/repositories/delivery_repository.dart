import 'package:dartz/dartz.dart';
import 'package:pastoral/core/error/failures.dart';
import 'package:pastoral/features/delivery/domain/entities/order_entity.dart';

abstract class DeliveryRepository {
  Future<Either<Failure, OrderEntity>> createOrder(OrderEntity order);
  Future<Either<Failure, OrderEntity>> updateOrderStatus(
    String orderId,
    OrderStatus status,
  );
  Future<Either<Failure, List<OrderEntity>>> getOrdersForUser(
    String userId,
    String role,
  );

  // Future Map Tracking functionality
  Future<Either<Failure, void>> updateDriverLocation(
    String driverId,
    double lat,
    double lng,
  );
}
