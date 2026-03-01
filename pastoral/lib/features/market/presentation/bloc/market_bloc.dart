import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pastoral/features/market/domain/entities/product_entity.dart';
import 'package:pastoral/features/market/domain/usecases/market_usecases.dart';

part 'market_event.dart';
part 'market_state.dart';

class MarketBloc extends Bloc<MarketEvent, MarketState> {
  final GetNearbyProductsUseCase getNearbyProductsUseCase;
  final ListProductUseCase listProductUseCase;

  MarketBloc({
    required this.getNearbyProductsUseCase,
    required this.listProductUseCase,
  }) : super(MarketInitial()) {
    on<LoadNearbyProducts>(_onLoadNearbyProducts);
    on<PostProduct>(_onPostProduct);
  }

  Future<void> _onLoadNearbyProducts(
    LoadNearbyProducts event,
    Emitter<MarketState> emit,
  ) async {
    emit(MarketLoading());
    final failureOrProducts = await getNearbyProductsUseCase(
      event.latitude,
      event.longitude,
      event.radiusKm,
    );
    emit(
      failureOrProducts.fold(
        (failure) => MarketError(failure.message),
        (products) => MarketLoaded(products),
      ),
    );
  }

  Future<void> _onPostProduct(
    PostProduct event,
    Emitter<MarketState> emit,
  ) async {
    emit(MarketLoading());
    final failureOrSuccess = await listProductUseCase(event.product);
    emit(
      failureOrSuccess.fold(
        (failure) => MarketError(failure.message),
        (_) => const MarketOperationSuccess('Product listed successfully!'),
      ),
    );
  }
}
