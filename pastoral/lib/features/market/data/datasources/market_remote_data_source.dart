import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pastoral/features/market/data/models/product_model.dart';

abstract class MarketRemoteDataSource {
  Future<List<ProductModel>> getNearbyProducts(
    double lat,
    double lng,
    double radiusKm,
  );
  Future<ProductModel> listProduct(ProductModel product);
  Future<List<ProductModel>> getProductsBySeller(String sellerId);
}

class SupabaseMarketDataSource implements MarketRemoteDataSource {
  final SupabaseClient client;

  SupabaseMarketDataSource({required this.client});

  @override
  Future<List<ProductModel>> getNearbyProducts(
    double lat,
    double lng,
    double radiusKm,
  ) async {
    // Simple query — filter by availability
    final data = await client
        .from('marketplace_products')
        .select('*, profiles!seller_id(name, avatar_url)')
        .eq('is_available', true)
        .order('created_at', ascending: false)
        .limit(50);
    return (data as List).map((e) => ProductModel.fromJson(e)).toList();
  }

  @override
  Future<ProductModel> listProduct(ProductModel product) async {
    final data = await client
        .from('marketplace_products')
        .insert(product.toJson()..remove('id'))
        .select()
        .single();
    return ProductModel.fromJson(data);
  }

  @override
  Future<List<ProductModel>> getProductsBySeller(String sellerId) async {
    final data = await client
        .from('marketplace_products')
        .select()
        .eq('seller_id', sellerId)
        .order('created_at', ascending: false);
    return (data as List).map((e) => ProductModel.fromJson(e)).toList();
  }
}
