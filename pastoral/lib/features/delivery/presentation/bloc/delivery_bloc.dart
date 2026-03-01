import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:pastoral/features/delivery/domain/entities/order_entity.dart';
import 'package:pastoral/features/delivery/domain/usecases/delivery_usecases.dart';

part 'delivery_event.dart';
part 'delivery_state.dart';

class DeliveryBloc extends Bloc<DeliveryEvent, DeliveryState> {
  final CreateOrderUseCase createOrderUseCase;
  final GetOrdersForUserUseCase getOrdersForUserUseCase;
  final UpdateOrderStatusUseCase updateOrderStatusUseCase;

  DeliveryBloc({
    required this.createOrderUseCase,
    required this.getOrdersForUserUseCase,
    required this.updateOrderStatusUseCase,
  }) : super(DeliveryInitial()) {
    on<CreateDeliveryOrder>(_onCreateDeliveryOrder);
    on<LoadUserOrders>(_onLoadUserOrders);
    on<UpdateOrderStatusEvent>(_onUpdateOrderStatusEvent);
  }

  Future<void> _onCreateDeliveryOrder(
    CreateDeliveryOrder event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(DeliveryLoading());
    final failureOrOrder = await createOrderUseCase(event.order);
    emit(
      failureOrOrder.fold(
        (failure) => DeliveryError(failure.message),
        (order) => DeliveryOperationSuccess(
          'Order created successfully',
          order: order,
        ),
      ),
    );
  }

  Future<void> _onLoadUserOrders(
    LoadUserOrders event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(DeliveryLoading());
    final failureOrOrders = await getOrdersForUserUseCase(
      event.userId,
      event.role,
    );
    emit(
      failureOrOrders.fold(
        (failure) => DeliveryError(failure.message),
        (orders) => DeliveryLoaded(orders),
      ),
    );
  }

  Future<void> _onUpdateOrderStatusEvent(
    UpdateOrderStatusEvent event,
    Emitter<DeliveryState> emit,
  ) async {
    emit(DeliveryLoading());
    final failureOrOrder = await updateOrderStatusUseCase(
      event.orderId,
      event.status,
    );
    emit(
      failureOrOrder.fold(
        (failure) => DeliveryError(failure.message),
        (order) =>
            DeliveryOperationSuccess('Order status updated', order: order),
      ),
    );
  }
}
