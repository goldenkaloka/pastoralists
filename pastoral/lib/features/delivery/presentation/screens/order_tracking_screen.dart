import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pastoral/features/delivery/domain/entities/order_entity.dart';
import 'package:pastoral/features/delivery/presentation/bloc/delivery_bloc.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key});
  @override
  State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  String? _selectedOrderId;
  LatLng? _driverLatLng;
  LatLng? _deliveryLatLng;
  StreamSubscription<List<Map<String, dynamic>>>? _realtimeSub;
  final _mapController = MapController();

  @override
  void initState() {
    super.initState();
    final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
    if (userId.isNotEmpty) {
      context.read<DeliveryBloc>().add(
        LoadUserOrders(userId: userId, role: 'buyer'),
      );
    }
  }

  void _subscribeToDriverLocation(String orderId, LatLng deliveryLatLng) {
    // Cancel any existing subscription
    _realtimeSub?.cancel();
    setState(() {
      _selectedOrderId = orderId;
      _deliveryLatLng = deliveryLatLng;
    });

    // Subscribe to changes on this specific order row
    _realtimeSub = Supabase.instance.client
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('id', orderId)
        .listen((data) {
          if (data.isEmpty || !mounted) return;
          final row = data.first;
          final lat = (row['driver_lat'] as num?)?.toDouble();
          final lng = (row['driver_lng'] as num?)?.toDouble();
          if (lat != null && lng != null) {
            final newPos = LatLng(lat, lng);
            setState(() => _driverLatLng = newPos);
            try {
              _mapController.move(newPos, 15);
            } catch (_) {}
          }
        });
  }

  @override
  void dispose() {
    _realtimeSub?.cancel();
    super.dispose();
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
                          'My Orders',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Track your deliveries in real-time',
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () {
                      final userId =
                          Supabase.instance.client.auth.currentUser?.id ?? '';
                      if (userId.isNotEmpty) {
                        context.read<DeliveryBloc>().add(
                          LoadUserOrders(userId: userId, role: 'buyer'),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),

            Expanded(
              child: BlocBuilder<DeliveryBloc, DeliveryState>(
                builder: (context, state) {
                  if (state is DeliveryLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final orders = state is DeliveryLoaded
                      ? state.orders
                      : <OrderEntity>[];

                  if (orders.isEmpty) {
                    return _buildEmpty();
                  }

                  // Active orders are shown at the top
                  final active = orders
                      .where(
                        (o) =>
                            o.status != OrderStatus.delivered &&
                            o.status != OrderStatus.cancelled,
                      )
                      .toList();
                  final past = orders
                      .where(
                        (o) =>
                            o.status == OrderStatus.delivered ||
                            o.status == OrderStatus.cancelled,
                      )
                      .toList();

                  return ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    children: [
                      if (active.isNotEmpty) ...[
                        const _SectionHeader(title: 'Active Deliveries'),
                        ...active.map((o) => _buildOrderCard(o, active: true)),
                      ],

                      // Live map panel — shown when a driver's position is available
                      if (_selectedOrderId != null && _driverLatLng != null)
                        _buildLiveMapCard(),

                      if (past.isNotEmpty) ...[
                        const _SectionHeader(title: 'Past Orders'),
                        ...past.map((o) => _buildOrderCard(o, active: false)),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(OrderEntity order, {required bool active}) {
    final isSelected = order.id == _selectedOrderId;
    final statusColor = _statusColor(order.status);

    return GestureDetector(
      onTap: active && order.driverId != null
          ? () => _subscribeToDriverLocation(
              order.id,
              LatLng(order.deliveryLatitude, order.deliveryLongitude),
            )
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: isSelected
              ? Border.all(color: const Color(0xFF2E7D32), width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(6),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: statusColor.withAlpha(25),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(_statusIcon(order.status), color: statusColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order #${order.id.substring(0, 8)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  if (order.deliveryAddress != null)
                    Text(
                      order.deliveryAddress!,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withAlpha(25),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _statusLabel(order.status),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: statusColor,
                          ),
                        ),
                      ),
                      if (active && order.driverId != null) ...[
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.location_on,
                          size: 12,
                          color: Color(0xFF2E7D32),
                        ),
                        Text(
                          isSelected ? 'Tracking live ↓' : 'Tap to track',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Text(
              'KES ${order.deliveryFee.toStringAsFixed(0)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF2E7D32),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The live map card shown below the selected active order.
  Widget _buildLiveMapCard() {
    final driver = _driverLatLng!;
    final delivery = _deliveryLatLng;
    final center = delivery ?? driver;

    return Container(
      height: 260,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(initialCenter: center, initialZoom: 14),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.pastoral.app',
                ),
                MarkerLayer(
                  markers: [
                    // Driver marker
                    Marker(
                      point: driver,
                      width: 40,
                      height: 40,
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Color(0xFF1565C0),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.local_shipping,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                    // Delivery marker
                    if (delivery != null &&
                        (delivery.latitude != 0 || delivery.longitude != 0))
                      Marker(
                        point: delivery,
                        width: 40,
                        height: 40,
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Color(0xFF2E7D32),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.home,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            // Live badge
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, color: Colors.white, size: 8),
                    SizedBox(width: 4),
                    Text(
                      'LIVE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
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

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 12),
          const Text(
            'No orders yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Visit the Market to place your first order',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Color _statusColor(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.accepted:
        return const Color(0xFF1565C0);
      case OrderStatus.pickedUp:
      case OrderStatus.inTransit:
        return const Color(0xFF7B1FA2);
      case OrderStatus.delivered:
        return const Color(0xFF2E7D32);
      case OrderStatus.cancelled:
        return Colors.red;
    }
  }

  IconData _statusIcon(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:
        return Icons.hourglass_empty;
      case OrderStatus.accepted:
        return Icons.check_circle_outline;
      case OrderStatus.pickedUp:
        return Icons.inventory_2_outlined;
      case OrderStatus.inTransit:
        return Icons.local_shipping;
      case OrderStatus.delivered:
        return Icons.done_all;
      case OrderStatus.cancelled:
        return Icons.cancel_outlined;
    }
  }

  String _statusLabel(OrderStatus s) {
    switch (s) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.accepted:
        return 'Accepted';
      case OrderStatus.pickedUp:
        return 'Picked Up';
      case OrderStatus.inTransit:
        return 'In Transit';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}
