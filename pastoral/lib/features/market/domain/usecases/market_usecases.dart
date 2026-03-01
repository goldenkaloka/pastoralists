import 'package:dartz/dartz.dart';
import 'package:pastoral/core/error/failures.dart';
import 'package:pastoral/features/market/domain/entities/product_entity.dart';
import 'package:pastoral/features/market/domain/repositories/market_repository.dart';

class GetNearbyProductsUseCase {
  final MarketRepository repository;

  GetNearbyProductsUseCase(this.repository);

  Future<Either<Failure, List<ProductEntity>>> call(
    double latitude,
    double longitude,
    double radiusKm,
  ) async {
    return await repository.getNearbyProducts(latitude, longitude, radiusKm);
  }
}

class ListProductUseCase {
  final MarketRepository repository;

  ListProductUseCase(this.repository);

  Future<Either<Failure, ProductEntity>> call(ProductEntity product) async {
    return await repository.listProduct(product);
  }
}

class GetProductsBySellerUseCase {
  final MarketRepository repository;

  GetProductsBySellerUseCase(this.repository);

  Future<Either<Failure, List<ProductEntity>>> call(String sellerId) async {
    return await repository.getProductsBySeller(sellerId);
  }
}
