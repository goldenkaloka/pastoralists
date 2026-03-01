import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pastoral/features/livestock/domain/entities/livestock_entity.dart';
import 'package:pastoral/features/livestock/presentation/bloc/livestock_bloc.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const _primaryGreen = Color(0xFF2E7D32);

  @override
  void initState() {
    super.initState();
    final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
    if (userId.isNotEmpty) {
      context.read<LivestockBloc>().add(LoadLivestock(userId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: BlocConsumer<LivestockBloc, LivestockState>(
        listener: (context, state) {
          if (state is LivestockOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: _primaryGreen,
              ),
            );
            final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
            context.read<LivestockBloc>().add(LoadLivestock(userId));
          } else if (state is LivestockError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          final List<LivestockEntity> animals = state is LivestockLoaded
              ? state.livestockList
              : [];
          return CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                expandedHeight: 140,
                pinned: true,
                backgroundColor: _primaryGreen,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1B5E20), Color(0xFF43A047)],
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 56, 20, 16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: Colors.white24,
                            child: Text(
                              (user?.email?.substring(0, 1).toUpperCase()) ??
                                  'P',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Good morning,',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  user?.email?.split('@')[0] ?? 'Pastoralist',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.notifications_outlined,
                              color: Colors.white,
                            ),
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Stats Row
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                  child: Row(
                    children: [
                      _buildStatCard(
                        'Total Animals',
                        '${animals.length}',
                        Icons.pets,
                        const Color(0xFF1565C0),
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        'Healthy',
                        '${animals.where((a) => a.healthStatus == HealthStatus.good || a.healthStatus == HealthStatus.excellent).length}',
                        Icons.favorite,
                        const Color(0xFF2E7D32),
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        'Needs Care',
                        '${animals.where((a) => a.healthStatus == HealthStatus.poor || a.healthStatus == HealthStatus.critical).length}',
                        Icons.warning_amber,
                        const Color(0xFFE65100),
                      ),
                    ],
                  ),
                ),
              ),

              // Quick Actions
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Quick Actions',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _buildQuickAction(
                            Icons.add_circle_outline,
                            'Add Animal',
                            () => _showAddLivestockDialog(context),
                          ),
                          _buildQuickAction(
                            Icons.storefront_outlined,
                            'Market',
                            () {},
                          ),
                          _buildQuickAction(
                            Icons.local_shipping_outlined,
                            'Delivery',
                            () {},
                          ),
                          _buildQuickAction(
                            Icons.medical_services_outlined,
                            'Vet',
                            () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // My Herd Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'My Herd',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (state is LivestockLoading)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                ),
              ),

              // Livestock List
              if (animals.isEmpty && state is! LivestockLoading)
                SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.pets, size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        Text(
                          'No animals yet',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton.icon(
                          onPressed: () => _showAddLivestockDialog(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Add Your First Animal'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildLivestockCard(animals[index]),
                      childCount: animals.length,
                    ),
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddLivestockDialog(context),
        backgroundColor: _primaryGreen,
        icon: const Icon(Icons.add),
        label: const Text('Add Animal'),
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(13),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(IconData icon, String label, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: const Color(0xFF2E7D32)),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLivestockCard(LivestockEntity animal) {
    final healthColor = _getHealthColor(animal.healthStatus);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: healthColor.withAlpha(38),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            _getIconForType(animal.type),
            color: healthColor,
            size: 28,
          ),
        ),
        title: Text(
          animal.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 2),
            Text(
              '${animal.type.name.toUpperCase()}${animal.weightKg != null ? " • ${animal.weightKg!.toStringAsFixed(1)} kg" : ""}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: healthColor.withAlpha(38),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            animal.healthStatus.name,
            style: TextStyle(
              color: healthColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Color _getHealthColor(HealthStatus status) {
    switch (status) {
      case HealthStatus.excellent:
        return Colors.green;
      case HealthStatus.good:
        return Colors.lightGreen.shade700;
      case HealthStatus.fair:
        return Colors.orange;
      case HealthStatus.poor:
        return Colors.deepOrange;
      case HealthStatus.critical:
        return Colors.red;
    }
  }

  IconData _getIconForType(LivestockType type) {
    switch (type) {
      case LivestockType.cow:
        return Icons.set_meal;
      case LivestockType.sheep:
        return Icons.cloud;
      case LivestockType.goat:
        return Icons.grass;
      case LivestockType.camel:
        return Icons.terrain;
      case LivestockType.donkey:
        return Icons.directions_walk;
      case LivestockType.other:
        return Icons.pets;
    }
  }

  void _showAddLivestockDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    LivestockType selectedType = LivestockType.cow;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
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
                'Add Animal',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: 'Animal Name / Tag',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Type', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: LivestockType.values
                    .map(
                      (t) => ChoiceChip(
                        label: Text(t.name),
                        selected: selectedType == t,
                        onSelected: (_) =>
                            setModalState(() => selectedType = t),
                      ),
                    )
                    .toList(),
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
                    if (nameCtrl.text.trim().isEmpty) return;
                    final userId =
                        Supabase.instance.client.auth.currentUser?.id ?? '';
                    context.read<LivestockBloc>().add(
                      AddLivestock(
                        LivestockEntity(
                          id: '',
                          ownerId: userId,
                          name: nameCtrl.text.trim(),
                          type: selectedType,
                          healthStatus: HealthStatus.good,
                        ),
                      ),
                    );
                    Navigator.pop(ctx);
                  },
                  child: const Text(
                    'Add Animal',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
