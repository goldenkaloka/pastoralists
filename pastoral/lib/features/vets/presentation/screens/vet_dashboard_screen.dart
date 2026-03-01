import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class VetDashboardScreen extends StatefulWidget {
  const VetDashboardScreen({super.key});

  @override
  State<VetDashboardScreen> createState() => _VetDashboardScreenState();
}

class _VetDashboardScreenState extends State<VetDashboardScreen> {
  String _vetName = 'Dr.';
  bool _isLoading = true;
  List<Map<String, dynamic>> _pendingConsultations = [];
  List<Map<String, dynamic>> _todayConsultations = [];
  int _totalConsultations = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }

    _vetName = 'Dr. ${user.userMetadata?['name'] ?? 'Veterinarian'}';

    try {
      final vetId = user.id;
      final today = DateTime.now();
      final todayStart = DateTime(today.year, today.month, today.day);
      final todayEnd = todayStart.add(const Duration(days: 1));

      // Fetch pending consultations (requested or accepted, not yet done)
      final pendingData = await Supabase.instance.client
          .from('vet_consultations')
          .select('*, livestock(name, type), farmer:farmer_id(name)')
          .eq('vet_id', vetId)
          .inFilter('status', ['requested', 'accepted'])
          .order('scheduled_at', ascending: true)
          .limit(10);

      // Fetch today's consultations
      final todayData = await Supabase.instance.client
          .from('vet_consultations')
          .select('*, livestock(name, type)')
          .eq('vet_id', vetId)
          .gte('scheduled_at', todayStart.toIso8601String())
          .lt('scheduled_at', todayEnd.toIso8601String())
          .order('scheduled_at', ascending: true);

      // Fetch total completed count
      final completedData = await Supabase.instance.client
          .from('vet_consultations')
          .select('id')
          .eq('vet_id', vetId)
          .eq('status', 'completed');

      setState(() {
        _pendingConsultations = List<Map<String, dynamic>>.from(pendingData);
        _todayConsultations = List<Map<String, dynamic>>.from(todayData);
        _totalConsultations = (completedData as List).length;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _acceptConsultation(String consultationId) async {
    try {
      await Supabase.instance.client
          .from('vet_consultations')
          .update({'status': 'accepted'})
          .eq('id', consultationId);
      _loadData();
    } catch (_) {}
  }

  Future<void> _completeConsultation(String consultationId) async {
    try {
      await Supabase.instance.client
          .from('vet_consultations')
          .update({'status': 'completed'})
          .eq('id', consultationId);
      _loadData();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: RefreshIndicator(
        onRefresh: _loadData,
        color: const Color(0xFF2E7D32),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 180,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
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
                                radius: 28,
                                backgroundColor: Colors.white.withAlpha(50),
                                child: Text(
                                  _vetName.isNotEmpty ? _vetName[0] : 'D',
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
                                  children: [
                                    Text(
                                      _vetName,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Text(
                                      'Livestock Specialist',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(30),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'Available',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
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
                  'My Practice',
                  style: TextStyle(color: Colors.white),
                ),
                collapseMode: CollapseMode.parallax,
              ),
              backgroundColor: const Color(0xFF2E7D32),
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
                      // Stats Summary
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.pending_actions,
                              label: 'Pending',
                              value: '${_pendingConsultations.length}',
                              color: Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.today,
                              label: "Today's",
                              value: '${_todayConsultations.length}',
                              color: const Color(0xFF1565C0),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.check_circle_outline,
                              label: 'Completed',
                              value: '$_totalConsultations',
                              color: const Color(0xFF2E7D32),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Today's Schedule
                      const Text(
                        "Today's Schedule",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_todayConsultations.isEmpty)
                        _buildEmptyCard('No consultations scheduled for today.')
                      else
                        ..._todayConsultations.map(
                          (c) => _buildConsultationCard(c, today: true),
                        ),

                      const SizedBox(height: 20),

                      // Pending Requests
                      const Text(
                        'Pending Consultation Requests',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_pendingConsultations.isEmpty)
                        _buildEmptyCard('No pending requests.')
                      else
                        ..._pendingConsultations.map(
                          (c) => _buildConsultationCard(c, today: false),
                        ),

                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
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
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildConsultationCard(
    Map<String, dynamic> consultation, {
    required bool today,
  }) {
    final status = consultation['status'] as String? ?? 'requested';
    final type = consultation['consultation_type'] as String? ?? 'in_person';
    final symptoms = consultation['symptoms'] as String? ?? 'No symptoms noted';
    final farmerName =
        (consultation['farmer'] as Map?)?['name'] as String? ??
        'Unknown Farmer';
    final animalName =
        (consultation['livestock'] as Map?)?['name'] as String? ?? '';
    final animalType =
        (consultation['livestock'] as Map?)?['type'] as String? ?? '';
    final scheduledAt = consultation['scheduled_at'] != null
        ? DateTime.tryParse(consultation['scheduled_at'] as String)
        : null;
    final id = consultation['id'] as String;

    final typeEmoji =
        {'in_person': '🏥', 'video': '📹', 'phone': '📞'}[type] ?? '📋';

    Color statusColor;
    switch (status) {
      case 'accepted':
        statusColor = const Color(0xFF2E7D32);
        break;
      case 'requested':
        statusColor = Colors.orange;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: statusColor.withAlpha(60)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(6),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(typeEmoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  farmerName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withAlpha(30),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          if (animalName.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              '🐄 $animalName ($animalType)',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
          const SizedBox(height: 4),
          Text(
            symptoms,
            style: const TextStyle(fontSize: 12, color: Colors.black87),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (scheduledAt != null) ...[
            const SizedBox(height: 4),
            Text(
              '🕐 ${DateFormat('EEE, MMM d  h:mm a').format(scheduledAt)}',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (status == 'requested')
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => _acceptConsultation(id),
                  child: const Text(
                    'Accept',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              if (status == 'accepted') ...[
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    minimumSize: Size.zero,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => _completeConsultation(id),
                  child: const Text(
                    'Mark Done',
                    style: TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withAlpha(6), blurRadius: 6)],
      ),
      child: Column(
        children: [
          const Icon(Icons.event_available, color: Colors.grey, size: 36),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
