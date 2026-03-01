import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class LivestockTrackerScreen extends StatefulWidget {
  final String livestockId;
  final String livestockName;
  const LivestockTrackerScreen({
    super.key,
    required this.livestockId,
    required this.livestockName,
  });
  @override
  State<LivestockTrackerScreen> createState() => _LivestockTrackerScreenState();
}

class _LivestockTrackerScreenState extends State<LivestockTrackerScreen> {
  List<Map<String, dynamic>> _weightLogs = [];
  List<Map<String, dynamic>> _healthLogs = [];
  bool _loading = true;
  final _weightCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final weightData = await Supabase.instance.client
          .from('livestock_weight_logs')
          .select()
          .eq('livestock_id', widget.livestockId)
          .order('logged_at');
      final healthData = await Supabase.instance.client
          .from('livestock_health_logs')
          .select()
          .eq('livestock_id', widget.livestockId)
          .order('checkup_date', ascending: false)
          .limit(10);
      setState(() {
        _weightLogs = List<Map<String, dynamic>>.from(weightData);
        _healthLogs = List<Map<String, dynamic>>.from(healthData);
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _logWeight() async {
    final weight = double.tryParse(_weightCtrl.text);
    if (weight == null) return;
    await Supabase.instance.client.from('livestock_weight_logs').insert({
      'livestock_id': widget.livestockId,
      'weight_kg': weight,
      'notes': _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    });
    _weightCtrl.clear();
    _notesCtrl.clear();
    await _loadData();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        title: Text(
          widget.livestockName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Weight Chart
                    _buildSectionHeader('Weight Growth', Icons.trending_up),
                    const SizedBox(height: 8),
                    Container(
                      height: 220,
                      padding: const EdgeInsets.all(16),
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
                      child: _weightLogs.isEmpty
                          ? _buildEmptyChart()
                          : LineChart(
                              LineChartData(
                                gridData: FlGridData(
                                  show: true,
                                  drawVerticalLine: false,
                                  getDrawingHorizontalLine: (v) => FlLine(
                                    color: Colors.grey.shade100,
                                    strokeWidth: 1,
                                  ),
                                ),
                                titlesData: FlTitlesData(
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      interval: 1,
                                      getTitlesWidget: (v, m) {
                                        final i = v.toInt();
                                        if (i >= 0 && i < _weightLogs.length) {
                                          final dt = DateTime.parse(
                                            _weightLogs[i]['logged_at'],
                                          );
                                          return Text(
                                            DateFormat('MM/dd').format(dt),
                                            style: const TextStyle(fontSize: 9),
                                          );
                                        }
                                        return const SizedBox();
                                      },
                                    ),
                                  ),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (v, m) => Text(
                                        '${v.toInt()}kg',
                                        style: const TextStyle(fontSize: 9),
                                      ),
                                      reservedSize: 36,
                                    ),
                                  ),
                                  rightTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  topTitles: const AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                ),
                                borderData: FlBorderData(show: false),
                                lineBarsData: [
                                  LineChartBarData(
                                    spots: _weightLogs
                                        .asMap()
                                        .entries
                                        .map(
                                          (e) => FlSpot(
                                            e.key.toDouble(),
                                            (e.value['weight_kg'] as num)
                                                .toDouble(),
                                          ),
                                        )
                                        .toList(),
                                    isCurved: true,
                                    color: const Color(0xFF2E7D32),
                                    barWidth: 2.5,
                                    dotData: const FlDotData(show: true),
                                    belowBarData: BarAreaData(
                                      show: true,
                                      color: const Color(
                                        0xFF2E7D32,
                                      ).withAlpha(25),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                    const SizedBox(height: 20),

                    // Log weight button
                    ElevatedButton.icon(
                      onPressed: _showLogWeightSheet,
                      icon: const Icon(Icons.add),
                      label: const Text('Log Weight'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),
                    _buildSectionHeader(
                      'Health History',
                      Icons.medical_services_outlined,
                    ),
                    const SizedBox(height: 8),
                    if (_healthLogs.isEmpty)
                      _buildEmptyHealth()
                    else
                      ..._healthLogs.map(_buildHealthCard),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF2E7D32), size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildEmptyChart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.show_chart, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 8),
          Text(
            'No weight logs yet',
            style: TextStyle(color: Colors.grey.shade400),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap "Log Weight" to add data',
            style: TextStyle(color: Colors.grey.shade300, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyHealth() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.medical_services_outlined,
              size: 48,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 8),
            Text(
              'No health logs yet',
              style: TextStyle(color: Colors.grey.shade400),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthCard(Map<String, dynamic> log) {
    final date = log['checkup_date'] ?? '';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(10), blurRadius: 6),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.favorite,
              color: Color(0xFF2E7D32),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  log['condition'] ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (log['treatment'] != null)
                  Text(
                    'Treatment: ${log['treatment']}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                if (log['notes'] != null)
                  Text(
                    log['notes'],
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
              ],
            ),
          ),
          Text(
            date.toString().split('T')[0],
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  void _showLogWeightSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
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
              'Log Weight',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _weightCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Weight (kg)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixText: 'kg',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesCtrl,
              decoration: InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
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
                onPressed: _logWeight,
                child: const Text(
                  'Save',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
