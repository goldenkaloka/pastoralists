import 'package:pastoral/features/livestock/domain/entities/livestock_entity.dart';

class LivestockModel extends LivestockEntity {
  const LivestockModel({
    required super.id,
    required super.ownerId,
    required super.name,
    required super.type,
    super.weightKg,
    required super.healthStatus,
    super.dateOfBirth,
    super.estimatedMaturityDate,
    super.photoUrl,
    super.feedingLogs,
  });

  factory LivestockModel.fromJson(Map<String, dynamic> json) {
    return LivestockModel(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String,
      name: json['name'] as String,
      type: LivestockType.values.firstWhere(
        (e) => e.name == (json['type'] as String),
        orElse: () => LivestockType.other,
      ),
      weightKg: json['weight_kg'] != null
          ? (json['weight_kg'] as num).toDouble()
          : null,
      healthStatus: HealthStatus.values.firstWhere(
        (e) => e.name == (json['health_status'] as String? ?? 'good'),
        orElse: () => HealthStatus.good,
      ),
      dateOfBirth: json['date_of_birth'] != null
          ? DateTime.tryParse(json['date_of_birth'])
          : null,
      estimatedMaturityDate: null, // computed elsewhere if needed
      photoUrl: json['photo_url'] as String?,
      feedingLogs: const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'name': name,
      'type': type.name,
      'weight_kg': weightKg,
      'health_status': healthStatus.name,
      'date_of_birth': dateOfBirth?.toIso8601String().split('T')[0],
      'photo_url': photoUrl,
    };
  }
}
