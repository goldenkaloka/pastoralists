import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:pastoral/features/market/domain/entities/product_entity.dart';
import 'package:pastoral/features/market/presentation/bloc/market_bloc.dart';
import 'package:pastoral/features/delivery/domain/entities/order_entity.dart';
import 'package:pastoral/features/delivery/presentation/bloc/delivery_bloc.dart';
import 'package:pastoral/core/services/location_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:geolocator/geolocator.dart';

class MarketFeedScreen extends StatefulWidget {
  const MarketFeedScreen({super.key});
  @override
  State<MarketFeedScreen> createState() => _MarketFeedScreenState();
}

class _MarketFeedScreenState extends State<MarketFeedScreen> {
  String _selectedCategory = 'all';
  final _searchCtrl = TextEditingController();
  List<ProductEntity> _products = [];
  Position? _currentPosition;

  static const _categories = [
    'all',
    'milk',
    'meat',
    'live_animal',
    'wool',
    'hide',
    'other',
  ];

  @override
  void initState() {
    super.initState();
    _initLocationAndLoad();
  }

  Future<void> _initLocationAndLoad() async {
    // Try to get real GPS position; fall back to 0,0 (loads all) on failure
    final pos = await LocationService.instance.getCurrentPosition();
    if (mounted) {
      setState(() => _currentPosition = pos);
      context.read<MarketBloc>().add(
        LoadNearbyProducts(
          latitude: pos?.latitude ?? 0,
          longitude: pos?.longitude ?? 0,
          radiusKm: 200,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Marketplace',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Fresh from the pasture',
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.add_circle,
                      color: Color(0xFF2E7D32),
                      size: 32,
                    ),
                    onPressed: () => _showPostProductSheet(context),
                  ),
                ],
              ),
            ),

            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: 'Search products...',
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),

            // Category chips
            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _categories.length,
                itemBuilder: (context, i) {
                  final c = _categories[i];
                  final selected = c == _selectedCategory;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = c),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 8,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: selected
                            ? const Color(0xFF2E7D32)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected
                              ? const Color(0xFF2E7D32)
                              : Colors.grey.shade200,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          c == 'all'
                              ? 'All'
                              : c.replaceAll('_', ' ').toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? Colors.white
                                : Colors.grey.shade700,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Product grid
            Expanded(
              child: BlocConsumer<MarketBloc, MarketState>(
                listener: (context, state) {
                  if (state is MarketOperationSuccess) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(state.message)));
                    context.read<MarketBloc>().add(
                      LoadNearbyProducts(
                        latitude: _currentPosition?.latitude ?? 0,
                        longitude: _currentPosition?.longitude ?? 0,
                        radiusKm: 200,
                      ),
                    );
                  } else if (state is MarketError) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(state.message)));
                  }
                },
                builder: (context, state) {
                  if (state is MarketLoaded) {
                    _products = state.products;
                  }
                  if (state is MarketLoading && _products.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (_products.isNotEmpty) {
                    var products = _products;
                    if (_selectedCategory != 'all') {
                      products = products
                          .where((p) => p.category == _selectedCategory)
                          .toList();
                    }
                    if (_searchCtrl.text.trim().isNotEmpty) {
                      final q = _searchCtrl.text.toLowerCase();
                      products = products
                          .where((p) => p.title.toLowerCase().contains(q))
                          .toList();
                    }
                    if (products.isEmpty) {
                      return const Center(
                        child: Text(
                          'No products found.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      );
                    }
                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.75,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                          ),
                      itemCount: products.length,
                      itemBuilder: (context, i) =>
                          _buildProductCard(products[i]),
                    );
                  }
                  return const Center(
                    child: Text(
                      'Failed to load market.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(ProductEntity product) {
    return GestureDetector(
      onTap: () => _showProductDetail(product),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18),
                ),
                child: product.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: product.imageUrl!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      )
                    : Container(
                        color: const Color(0xFFE8F5E9),
                        child: const Center(
                          child: Icon(
                            Icons.image_outlined,
                            size: 48,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Text(
                      product.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      product.category.replaceAll('_', ' '),
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'KES ${product.price.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                            fontSize: 14,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.shopping_cart_outlined,
                            size: 16,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showProductDetail(ProductEntity product) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
        expand: false,
        builder: (ctx, scroll) => SingleChildScrollView(
          controller: scroll,
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    product.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'KES ${product.price.toStringAsFixed(2)} / ${product.unit}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32),
                ),
              ),
              const SizedBox(height: 8),
              if (product.description != null) Text(product.description!),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(
                    Icons.shopping_cart_outlined,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Order Now',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  onPressed: () {
                    final user = Supabase.instance.client.auth.currentUser;
                    if (user == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please log in to place an order'),
                        ),
                      );
                      return;
                    }

                    final order = OrderEntity(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      productId: product.id,
                      buyerId: user.id,
                      sellerId: product.sellerId,
                      status: OrderStatus.pending,
                      pickupLatitude: product.latitude ?? 0.0,
                      pickupLongitude: product.longitude ?? 0.0,
                      deliveryLatitude: _currentPosition?.latitude ?? 0.0,
                      deliveryLongitude: _currentPosition?.longitude ?? 0.0,
                      deliveryAddress: _currentPosition != null
                          ? 'My Location (${_currentPosition!.latitude.toStringAsFixed(4)}, '
                                '${_currentPosition!.longitude.toStringAsFixed(4)})'
                          : 'Location unavailable',
                      createdAt: DateTime.now(),
                      deliveryFee: 150,
                    );

                    context.read<DeliveryBloc>().add(
                      CreateDeliveryOrder(order),
                    );

                    // Capture the messenger before popping to avoid lookup errors
                    final messenger = ScaffoldMessenger.of(context);

                    // Safely pop the bottom sheet
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }

                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Order placed successfully! Track it in the Orders tab.',
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPostProductSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        final titleCtrl = TextEditingController();
        final priceCtrl = TextEditingController();
        var category = 'milk';
        return StatefulBuilder(
          builder: (ctx, setModalState) => Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'List a Product',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  decoration: InputDecoration(
                    labelText: 'Product Title',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Price (KES)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: category,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items:
                      ['milk', 'meat', 'live_animal', 'wool', 'hide', 'other']
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c.replaceAll('_', ' ')),
                            ),
                          )
                          .toList(),
                  onChanged: (v) => setModalState(() => category = v!),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      final user = Supabase.instance.client.auth.currentUser;
                      if (user == null) return;

                      final product = ProductEntity(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        sellerId: user.id,
                        title: titleCtrl.text,
                        category: category,
                        price: double.tryParse(priceCtrl.text) ?? 0,
                      );
                      context.read<MarketBloc>().add(PostProduct(product));
                      Navigator.pop(ctx);
                    },
                    child: const Text(
                      'Post Product',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
