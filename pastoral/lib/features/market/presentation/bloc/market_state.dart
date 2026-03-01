part of 'market_bloc.dart';

abstract class MarketState extends Equatable {
  const MarketState();

  @override
  List<Object> get props => [];
}

class MarketInitial extends MarketState {}

class MarketLoading extends MarketState {}

class MarketLoaded extends MarketState {
  final List<ProductEntity> products;

  const MarketLoaded(this.products);

  @override
  List<Object> get props => [products];
}

class MarketOperationSuccess extends MarketState {
  final String message;

  const MarketOperationSuccess(this.message);

  @override
  List<Object> get props => [message];
}

class MarketError extends MarketState {
  final String message;

  const MarketError(this.message);

  @override
  List<Object> get props => [message];
}
