import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pastoral/features/delivery/data/models/order_model.dart';
import 'package:pastoral/features/delivery/domain/entities/order_entity.dart';

abstract class DeliveryRemoteDataSource {
  Future<OrderModel> createOrder(OrderModel order);
  Future<OrderModel> updateOrderStatus(String orderId, OrderStatus status);
  Future<List<OrderModel>> getOrdersForUser(String userId, String role);
}

class SupabaseDeliveryDataSource implements DeliveryRemoteDataSource {
  final SupabaseClient client;

  SupabaseDeliveryDataSource({required this.client});

  @override
  Future<OrderModel> createOrder(OrderModel order) async {
    final data = await client
        .from('orders')
        .insert(order.toJson()..remove('id'))
        .select(
          '*, marketplace_products(*), profiles!buyer_id(name, avatar_url), profiles!seller_id(name, avatar_url)',
        )
        .single();
    return OrderModel.fromJson(data);
  }

  @override
  Future<List<OrderModel>> getOrdersForUser(String userId, String role) async {
    final column = role == 'buyer'
        ? 'buyer_id'
        : (role == 'seller' ? 'seller_id' : 'driver_id');
    final data = await client
        .from('orders')
        .select('*, marketplace_products(title, photo_url)')
        .eq(column, userId)
        .order('created_at', ascending: false);
    return (data as List).map((e) => OrderModel.fromJson(e)).toList();
  }

  @override
  Future<OrderModel> updateOrderStatus(
    String orderId,
    OrderStatus status,
  ) async {
    final data = await client
        .from('orders')
        .update({
          'status': status.name,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', orderId)
        .select()
        .single();
    return OrderModel.fromJson(data);
  }
}
