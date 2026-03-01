import 'package:dartz/dartz.dart';
import 'package:pastoral/core/error/failures.dart';
import 'package:pastoral/features/market/data/datasources/market_remote_data_source.dart';
import 'package:pastoral/features/market/data/models/product_model.dart';
import 'package:pastoral/features/market/domain/entities/product_entity.dart';
import 'package:pastoral/features/market/domain/repositories/market_repository.dart';

class MarketRepositoryImpl implements MarketRepository {
  final MarketRemoteDataSource remoteDataSource;

  MarketRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, ProductEntity>> listProduct(
    ProductEntity product,
  ) async {
    try {
      final model = ProductModel(
        id: product.id,
        sellerId: product.sellerId,
        title: product.title,
        description: product.description,
        category: product.category,
        price: product.price,
        quantity: product.quantity,
        unit: product.unit,
        latitude: product.latitude,
        longitude: product.longitude,
        locationName: product.locationName,
        imageUrl: product.imageUrl,
        isAvailable: product.isAvailable,
      );
      final result = await remoteDataSource.listProduct(model);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ProductEntity>>> getNearbyProducts(
    double latitude,
    double longitude,
    double radiusKm,
  ) async {
    try {
      final result = await remoteDataSource.getNearbyProducts(
        latitude,
        longitude,
        radiusKm,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<ProductEntity>>> getProductsBySeller(
    String sellerId,
  ) async {
    try {
      final result = await remoteDataSource.getProductsBySeller(sellerId);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
