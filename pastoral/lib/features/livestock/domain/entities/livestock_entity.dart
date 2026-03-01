import 'package:equatable/equatable.dart';

enum LivestockType { cow, sheep, goat, camel, donkey, other }

enum HealthStatus { excellent, good, fair, poor, critical }

class LivestockEntity extends Equatable {
  final String id;
  final String ownerId;
  final String name;
  final LivestockType type;
  final double? weightKg;
  final HealthStatus healthStatus;
  final DateTime? dateOfBirth;
  final DateTime? estimatedMaturityDate;
  final String? photoUrl;
  final List<String> feedingLogs;

  const LivestockEntity({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.type,
    this.weightKg,
    required this.healthStatus,
    this.dateOfBirth,
    this.estimatedMaturityDate,
    this.photoUrl,
    this.feedingLogs = const [],
  });

  bool get isMature =>
      estimatedMaturityDate != null &&
      DateTime.now().isAfter(estimatedMaturityDate!);

  @override
  List<Object?> get props => [
    id,
    ownerId,
    name,
    type,
    weightKg,
    healthStatus,
    dateOfBirth,
    estimatedMaturityDate,
    photoUrl,
    feedingLogs,
  ];
}
