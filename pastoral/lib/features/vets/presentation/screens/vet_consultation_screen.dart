import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class VetConsultationScreen extends StatefulWidget {
  const VetConsultationScreen({super.key});
  @override
  State<VetConsultationScreen> createState() => _VetConsultationScreenState();
}

class _VetConsultationScreenState extends State<VetConsultationScreen> {
  List<Map<String, dynamic>> _vets = [];
  List<Map<String, dynamic>> _livestock = [];
  Map<String, dynamic>? _selectedVet;
  String? _selectedLivestockId;
  String _consultationType = 'in_person';
  DateTime? _scheduledAt;
  final _symptomsCtrl = TextEditingController();
  bool _loading = true;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      final vetersData = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('role', 'vet');
      final livestockData = await Supabase.instance.client
          .from('livestock')
          .select()
          .eq('owner_id', userId ?? '')
          .eq('is_active', true);
      setState(() {
        _vets = List<Map<String, dynamic>>.from(vetersData);
        _livestock = List<Map<String, dynamic>>.from(livestockData);
        _loading = false;
      });
    } catch (_) {
      setState(() => _loading = false);
    }
  }

  Future<void> _bookConsultation() async {
    if (_selectedVet == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a vet')));
      return;
    }
    setState(() => _submitting = true);
    try {
      final userId = Supabase.instance.client.auth.currentUser?.id;
      await Supabase.instance.client.from('vet_consultations').insert({
        'farmer_id': userId,
        'vet_id': _selectedVet!['id'],
        'livestock_id': _selectedLivestockId,
        'consultation_type': _consultationType,
        'scheduled_at': _scheduledAt?.toIso8601String(),
        'symptoms': _symptomsCtrl.text.trim().isEmpty
            ? null
            : _symptomsCtrl.text.trim(),
        'status': 'requested',
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Consultation booked successfully!'),
            backgroundColor: Color(0xFF2E7D32),
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Book Vet Consultation',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Select Vet
                  const Text(
                    'Choose a Vet',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (_vets.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F8FA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'No vets available yet. Check back later.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  else
                    ..._vets.map((vet) => _buildVetCard(vet)),

                  const SizedBox(height: 24),
                  const Text(
                    'Consultation Type',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildTypeChip('in_person', '🏥 In-Person'),
                      const SizedBox(width: 8),
                      _buildTypeChip('video', '📹 Video Call'),
                      const SizedBox(width: 8),
                      _buildTypeChip('phone', '📞 Phone'),
                    ],
                  ),

                  if (_livestock.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text(
                      'Select Animal (Optional)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      value: _selectedLivestockId,
                      decoration: InputDecoration(
                        hintText: 'Select animal',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF7F8FA),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('No specific animal'),
                        ),
                        ..._livestock.map(
                          (l) => DropdownMenuItem<String?>(
                            value: l['id'] as String,
                            child: Text('${l['name']} (${l['type']})'),
                          ),
                        ),
                      ],
                      onChanged: (v) =>
                          setState(() => _selectedLivestockId = v),
                    ),
                  ],

                  const SizedBox(height: 24),
                  const Text(
                    'Preferred Date & Time',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: _pickDateTime,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F8FA),
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            color: Color(0xFF2E7D32),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            _scheduledAt != null
                                ? DateFormat(
                                    'EEE, MMM d, yyyy  h:mm a',
                                  ).format(_scheduledAt!)
                                : 'Select preferred date & time',
                            style: TextStyle(
                              color: _scheduledAt != null
                                  ? Colors.black
                                  : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Text(
                    'Describe Symptoms',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _symptomsCtrl,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText:
                          'Describe the animal\'s symptoms or your concern...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF7F8FA),
                    ),
                  ),

                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _submitting ? null : _bookConsultation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: _submitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.medical_services_outlined,
                              color: Colors.white,
                            ),
                      label: const Text(
                        'Book Consultation',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Widget _buildVetCard(Map<String, dynamic> vet) {
    final isSelected = _selectedVet?['id'] == vet['id'];
    return GestureDetector(
      onTap: () => setState(() => _selectedVet = vet),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE8F5E9) : const Color(0xFFF7F8FA),
          border: Border.all(
            color: isSelected ? const Color(0xFF2E7D32) : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFF2E7D32),
              child: Text(
                (vet['name'] as String? ?? 'V').substring(0, 1).toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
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
                    vet['name'] ?? 'Vet',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    vet['bio'] ?? 'Licensed Veterinarian',
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Color(0xFF2E7D32)),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeChip(String value, String label) {
    final selected = _consultationType == value;
    return GestureDetector(
      onTap: () => setState(() => _consultationType = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF2E7D32) : const Color(0xFFF7F8FA),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? const Color(0xFF2E7D32) : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.grey.shade700,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (time == null) return;
    setState(
      () => _scheduledAt = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }
}
