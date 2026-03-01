part of 'market_bloc.dart';

abstract class MarketEvent extends Equatable {
  const MarketEvent();

  @override
  List<Object> get props => [];
}

class LoadNearbyProducts extends MarketEvent {
  final double latitude;
  final double longitude;
  final double radiusKm;

  const LoadNearbyProducts({
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
  });

  @override
  List<Object> get props => [latitude, longitude, radiusKm];
}

class PostProduct extends MarketEvent {
  final ProductEntity product;

  const PostProduct(this.product);

  @override
  List<Object> get props => [product];
}
