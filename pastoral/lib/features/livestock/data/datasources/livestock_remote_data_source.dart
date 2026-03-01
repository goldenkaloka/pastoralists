import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pastoral/features/livestock/data/models/livestock_model.dart';
import 'package:pastoral/features/livestock/domain/entities/livestock_entity.dart';

abstract class LivestockRemoteDataSource {
  Future<List<LivestockModel>> getLivestockForUser(String userId);
  Future<LivestockModel> addLivestock(LivestockModel livestock);
  Future<LivestockModel> updateHealth(String id, HealthStatus status);
  Future<void> logFeeding(String id, String notes);
}

class SupabaseLivestockDataSource implements LivestockRemoteDataSource {
  final SupabaseClient client;

  SupabaseLivestockDataSource({required this.client});

  @override
  Future<List<LivestockModel>> getLivestockForUser(String userId) async {
    final data = await client
        .from('livestock')
        .select()
        .eq('owner_id', userId)
        .eq('is_active', true)
        .order('created_at', ascending: false);
    return (data as List).map((e) => LivestockModel.fromJson(e)).toList();
  }

  @override
  Future<LivestockModel> addLivestock(LivestockModel livestock) async {
    final data = await client
        .from('livestock')
        .insert(livestock.toJson()..remove('id'))
        .select()
        .single();
    return LivestockModel.fromJson(data);
  }

  @override
  Future<LivestockModel> updateHealth(String id, HealthStatus status) async {
    final data = await client
        .from('livestock')
        .update({
          'health_status': status.name,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id)
        .select()
        .single();
    return LivestockModel.fromJson(data);
  }

  @override
  Future<void> logFeeding(String id, String notes) async {
    await client.from('livestock_health_logs').insert({
      'livestock_id': id,
      'condition': 'feeding',
      'notes': notes,
      'checkup_date': DateTime.now().toIso8601String().split('T')[0],
    });
  }
}
