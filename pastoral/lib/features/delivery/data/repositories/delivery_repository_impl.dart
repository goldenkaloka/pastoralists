import 'package:dartz/dartz.dart';
import 'package:pastoral/core/error/failures.dart';
import 'package:pastoral/features/delivery/data/datasources/delivery_remote_data_source.dart';
import 'package:pastoral/features/delivery/data/models/order_model.dart';
import 'package:pastoral/features/delivery/domain/entities/order_entity.dart';
import 'package:pastoral/features/delivery/domain/repositories/delivery_repository.dart';

class DeliveryRepositoryImpl implements DeliveryRepository {
  final DeliveryRemoteDataSource remoteDataSource;

  DeliveryRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, OrderEntity>> createOrder(OrderEntity order) async {
    try {
      final model = OrderModel(
        id: order.id,
        productId: order.productId,
        buyerId: order.buyerId,
        sellerId: order.sellerId,
        driverId: order.driverId,
        status: order.status,
        pickupLatitude: order.pickupLatitude,
        pickupLongitude: order.pickupLongitude,
        deliveryLatitude: order.deliveryLatitude,
        deliveryLongitude: order.deliveryLongitude,
        createdAt: order.createdAt,
        deliveryFee: order.deliveryFee,
      );
      final result = await remoteDataSource.createOrder(model);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<OrderEntity>>> getOrdersForUser(
    String userId,
    String role,
  ) async {
    try {
      final result = await remoteDataSource.getOrdersForUser(userId, role);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, OrderEntity>> updateOrderStatus(
    String orderId,
    OrderStatus status,
  ) async {
    try {
      final result = await remoteDataSource.updateOrderStatus(orderId, status);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateDriverLocation(
    String driverId,
    double lat,
    double lng,
  ) async {
    // To be implemented with WebSockets or a real-time database like Firebase/Supabase
    return const Left(ServerFailure('Real-time tracking not yet implemented'));
  }
}
