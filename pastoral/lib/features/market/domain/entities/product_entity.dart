import 'package:equatable/equatable.dart';

class ProductEntity extends Equatable {
  final String id;
  final String sellerId;
  final String title;
  final String? description;
  final String category;
  final double price;
  final double quantity;
  final String unit;
  final double? latitude;
  final double? longitude;
  final String? locationName;
  final String? imageUrl;
  final bool isAvailable;
  final DateTime? listedAt;

  const ProductEntity({
    required this.id,
    required this.sellerId,
    required this.title,
    this.description,
    required this.category,
    required this.price,
    this.quantity = 1,
    this.unit = 'kg',
    this.latitude,
    this.longitude,
    this.locationName,
    this.imageUrl,
    this.isAvailable = true,
    this.listedAt,
  });

  @override
  List<Object?> get props => [
    id,
    sellerId,
    title,
    category,
    price,
    isAvailable,
  ];
}
