import 'package:dartz/dartz.dart';
import 'package:pastoral/core/error/failures.dart';
import 'package:pastoral/features/delivery/domain/entities/order_entity.dart';
import 'package:pastoral/features/delivery/domain/repositories/delivery_repository.dart';

class CreateOrderUseCase {
  final DeliveryRepository repository;

  CreateOrderUseCase(this.repository);

  Future<Either<Failure, OrderEntity>> call(OrderEntity order) async {
    return await repository.createOrder(order);
  }
}

class UpdateOrderStatusUseCase {
  final DeliveryRepository repository;

  UpdateOrderStatusUseCase(this.repository);

  Future<Either<Failure, OrderEntity>> call(
    String orderId,
    OrderStatus status,
  ) async {
    return await repository.updateOrderStatus(orderId, status);
  }
}

class GetOrdersForUserUseCase {
  final DeliveryRepository repository;

  GetOrdersForUserUseCase(this.repository);

  Future<Either<Failure, List<OrderEntity>>> call(
    String userId,
    String role,
  ) async {
    return await repository.getOrdersForUser(userId, role);
  }
}
