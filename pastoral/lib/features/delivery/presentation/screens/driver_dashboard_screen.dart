import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:pastoral/core/services/location_service.dart';

class DriverDashboardScreen extends StatefulWidget {
  const DriverDashboardScreen({super.key});

  @override
  State<DriverDashboardScreen> createState() => _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends State<DriverDashboardScreen> {
  String _driverName = 'Driver';
  bool _isLoading = true;
  bool _isOnline = true;
  List<Map<String, dynamic>> _pendingOrders = [];
  Map<String, dynamic>? _activeOrder;
  double _todayEarnings = 0;
  double _weekEarnings = 0;
  int _tripCount = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
    _startLocationBroadcast();
  }

  void _startLocationBroadcast() {
    LocationService.instance.startStreaming((pos) {
      if (!_isOnline) return;
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;
      // Fire-and-forget write — no await to avoid blocking UI
      Supabase.instance.client
          .from('orders')
          .update({
            'driver_lat': pos.latitude,
            'driver_lng': pos.longitude,
            'driver_updated_at': DateTime.now().toIso8601String(),
          })
          .eq('driver_id', user.id)
          .inFilter('status', ['accepted', 'picked_up', 'in_transit'])
          .then((_) {})
          .catchError((_) {});
    });
  }

  @override
  void dispose() {
    LocationService.instance.stopStreaming();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }

    _driverName = user.userMetadata?['name'] as String? ?? 'Driver';
    final driverId = user.id;

    try {
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final weekStart = todayStart.subtract(Duration(days: now.weekday - 1));

      // Fetch orders assigned to this driver (active)
      final activeData = await Supabase.instance.client
          .from('delivery_orders')
          .select()
          .eq('driver_id', driverId)
          .inFilter('status', ['accepted', 'picked_up', 'in_transit'])
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      // Fetch available pending orders (no driver assigned)
      final pendingData = await Supabase.instance.client
          .from('delivery_orders')
          .select()
          .eq('status', 'pending')
          .isFilter('driver_id', null)
          .order('created_at', ascending: false)
          .limit(20);

      // Fetch today's completed orders for earnings
      final todayCompletedData = await Supabase.instance.client
          .from('delivery_orders')
          .select('delivery_fee')
          .eq('driver_id', driverId)
          .eq('status', 'delivered')
          .gte('created_at', todayStart.toIso8601String());

      // Fetch this week's completed orders for earnings
      final weekCompletedData = await Supabase.instance.client
          .from('delivery_orders')
          .select('delivery_fee')
          .eq('driver_id', driverId)
          .eq('status', 'delivered')
          .gte('created_at', weekStart.toIso8601String());

      // Fetch total trips done
      final allCompletedData = await Supabase.instance.client
          .from('delivery_orders')
          .select('id')
          .eq('driver_id', driverId)
          .eq('status', 'delivered');

      final todayEarnings = (todayCompletedData as List).fold<double>(
        0.0,
        (sum, o) => sum + ((o['delivery_fee'] as num?)?.toDouble() ?? 0.0),
      );
      final weekEarnings = (weekCompletedData as List).fold<double>(
        0.0,
        (sum, o) => sum + ((o['delivery_fee'] as num?)?.toDouble() ?? 0.0),
      );

      setState(() {
        _activeOrder = activeData;
        _pendingOrders = List<Map<String, dynamic>>.from(pendingData);
        _todayEarnings = todayEarnings;
        _weekEarnings = weekEarnings;
        _tripCount = (allCompletedData as List).length;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _acceptOrder(String orderId) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    try {
      await Supabase.instance.client
          .from('delivery_orders')
          .update({'driver_id': user.id, 'status': 'accepted'})
          .eq('id', orderId);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Order accepted!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _advanceOrderStatus(String orderId, String currentStatus) async {
    final nextStatus = {
      'accepted': 'picked_up',
      'picked_up': 'in_transit',
      'in_transit': 'delivered',
    }[currentStatus];
    if (nextStatus == null) return;
    try {
      await Supabase.instance.client
          .from('delivery_orders')
          .update({'status': nextStatus})
          .eq('id', orderId);
      _loadData();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 200,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF1A237E), Color(0xFF1565C0)],
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundColor: Colors.white.withAlpha(40),
                                child: const Icon(
                                  Icons.local_shipping,
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _driverName,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '$_tripCount trips completed',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  setState(() => _isOnline = !_isOnline);
                                  if (_isOnline) {
                                    _startLocationBroadcast();
                                  } else {
                                    LocationService.instance.stopStreaming();
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _isOnline
                                        ? Colors.green.withAlpha(80)
                                        : Colors.red.withAlpha(80),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: _isOnline
                                          ? Colors.greenAccent
                                          : Colors.redAccent,
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    _isOnline ? 'Online' : 'Offline',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                title: const Text(
                  'Driver Portal',
                  style: TextStyle(color: Colors.white),
                ),
                collapseMode: CollapseMode.parallax,
              ),
              backgroundColor: const Color(0xFF1565C0),
            ),

            if (_isLoading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Earnings Row
                      Row(
                        children: [
                          Expanded(
                            child: _buildEarningsCard(
                              label: "Today's Earnings",
                              amount:
                                  'KES ${NumberFormat('#,###').format(_todayEarnings)}',
                              color: const Color(0xFF1565C0),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildEarningsCard(
                              label: 'This Week',
                              amount:
                                  'KES ${NumberFormat('#,###').format(_weekEarnings)}',
                              color: const Color(0xFF1565C0),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Active Task
                      if (_activeOrder != null) ...[
                        const Text(
                          'Active Delivery',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildActiveOrderCard(_activeOrder!),
                        const SizedBox(height: 20),
                      ],

                      // Available Orders
                      const Text(
                        'Available Orders',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_pendingOrders.isEmpty)
                        _buildEmptyCard(
                          'No orders available near you right now.',
                        )
                      else
                        ..._pendingOrders.map((o) => _buildOrderCard(o)),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningsCard({
    required String label,
    required String amount,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 6),
          Text(
            amount,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveOrderCard(Map<String, dynamic> order) {
    final status = order['status'] as String? ?? 'accepted';
    final address = order['delivery_address'] as String? ?? 'Destination';
    final fee = (order['delivery_fee'] as num?)?.toDouble() ?? 0.0;
    final orderId = order['id'] as String? ?? '';

    final nextLabel =
        {
          'accepted': 'Mark as Picked Up',
          'picked_up': 'Mark In Transit',
          'in_transit': 'Mark Delivered ✅',
        }[status] ??
        'Update';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF1976D2)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1565C0).withAlpha(80),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_shipping, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                'Order #${orderId.length > 8 ? orderId.substring(0, 8) : orderId}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(30),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status.replaceAll('_', ' ').toUpperCase(),
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),
            ],
          ),
          const Divider(color: Colors.white24, height: 20),
          Text(
            '📍 Deliver to: $address',
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            'Fee: KES ${NumberFormat('#,###').format(fee)}',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF1565C0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => _advanceOrderStatus(orderId, status),
              child: Text(
                nextLabel,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> order) {
    final orderId = order['id'] as String? ?? '';
    final address =
        order['delivery_address'] as String? ?? 'Unknown destination';
    final fee = (order['delivery_fee'] as num?)?.toDouble() ?? 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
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
              color: const Color(0xFFE3F2FD),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              color: Color(0xFF1565C0),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order #${orderId.length > 8 ? orderId.substring(0, 8) : orderId}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  address,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'KES ${NumberFormat('#,###').format(fee)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1565C0),
                ),
              ),
              const SizedBox(height: 4),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  minimumSize: Size.zero,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () => _acceptOrder(orderId),
                child: const Text(
                  'Accept',
                  style: TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          Text(
            message,
            style: const TextStyle(color: Colors.grey, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
