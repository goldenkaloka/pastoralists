import 'package:pastoral/features/market/domain/entities/product_entity.dart';

class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.sellerId,
    required super.title,
    super.description,
    required super.category,
    required super.price,
    super.quantity,
    super.unit,
    super.latitude,
    super.longitude,
    super.locationName,
    super.imageUrl,
    super.isAvailable,
    super.listedAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      sellerId: json['seller_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      category: json['category'] as String? ?? 'other',
      price: (json['price'] as num).toDouble(),
      quantity: (json['quantity'] as num? ?? 1).toDouble(),
      unit: json['unit'] as String? ?? 'kg',
      latitude: json['location_lat'] != null
          ? (json['location_lat'] as num).toDouble()
          : null,
      longitude: json['location_lng'] != null
          ? (json['location_lng'] as num).toDouble()
          : null,
      locationName: json['location_name'] as String?,
      imageUrl: json['photo_url'] as String?,
      isAvailable: json['is_available'] as bool? ?? true,
      listedAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'seller_id': sellerId,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'quantity': quantity,
      'unit': unit,
      'location_lat': latitude,
      'location_lng': longitude,
      'location_name': locationName,
      'photo_url': imageUrl,
      'is_available': isAvailable,
    };
  }
}
