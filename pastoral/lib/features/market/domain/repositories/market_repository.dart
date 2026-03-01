import 'package:dartz/dartz.dart';
import 'package:pastoral/core/error/failures.dart';
import 'package:pastoral/features/market/domain/entities/product_entity.dart';

abstract class MarketRepository {
  Future<Either<Failure, ProductEntity>> listProduct(ProductEntity product);

  /// Fetches products based on proximity to the user's location
  Future<Either<Failure, List<ProductEntity>>> getNearbyProducts(
    double latitude,
    double longitude,
    double radiusKm,
  );

  Future<Either<Failure, List<ProductEntity>>> getProductsBySeller(
    String sellerId,
  );
}
