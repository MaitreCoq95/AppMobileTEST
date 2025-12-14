import 'package:hive/hive.dart';

part 'goal.g.dart';

@HiveType(typeId: 2)
class Goal {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final GoalFrequency frequency;

  @HiveField(3)
  final List<int>? weekDays; // 1=Monday, 7=Sunday (if frequency is weekly)

  @HiveField(4)
  final DateTime startDate;

  @HiveField(5)
  final DateTime endDate;

  @HiveField(6)
  final bool hasStake;

  @HiveField(7)
  final double stakeAmount;

  @HiveField(8)
  final bool hasPenalty;

  @HiveField(9)
  final double penaltyAmount;

  @HiveField(10)
  final String? associationLabel;

  @HiveField(11)
  final ValidationType validationType;

  @HiveField(12)
  final String? buddyId;

  @HiveField(13)
  final GoalStatus status;

  @HiveField(14)
  final DateTime createdAt;

  Goal({
    required this.id,
    required this.title,
    required this.frequency,
    this.weekDays,
    required this.startDate,
    required this.endDate,
    this.hasStake = false,
    this.stakeAmount = 0,
    this.hasPenalty = false,
    this.penaltyAmount = 0,
    this.associationLabel,
    this.validationType = ValidationType.solo,
    this.buddyId,
    this.status = GoalStatus.active,
    required this.createdAt,
  });

  Goal copyWith({
    String? id,
    String? title,
    GoalFrequency? frequency,
    List<int>? weekDays,
    DateTime? startDate,
    DateTime? endDate,
    bool? hasStake,
    double? stakeAmount,
    bool? hasPenalty,
    double? penaltyAmount,
    String? associationLabel,
    ValidationType? validationType,
    String? buddyId,
    GoalStatus? status,
    DateTime? createdAt,
  }) {
    return Goal(
      id: id ?? this.id,
      title: title ?? this.title,
      frequency: frequency ?? this.frequency,
      weekDays: weekDays ?? this.weekDays,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      hasStake: hasStake ?? this.hasStake,
      stakeAmount: stakeAmount ?? this.stakeAmount,
      hasPenalty: hasPenalty ?? this.hasPenalty,
      penaltyAmount: penaltyAmount ?? this.penaltyAmount,
      associationLabel: associationLabel ?? this.associationLabel,
      validationType: validationType ?? this.validationType,
      buddyId: buddyId ?? this.buddyId,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool isActiveOnDate(DateTime date) {
    final dateOnly = DateTime(date.year, date.month, date.day);
    final startOnly = DateTime(startDate.year, startDate.month, startDate.day);
    final endOnly = DateTime(endDate.year, endDate.month, endDate.day);

    if (dateOnly.isBefore(startOnly) || dateOnly.isAfter(endOnly)) {
      return false;
    }

    if (frequency == GoalFrequency.daily) {
      return true;
    }

    if (frequency == GoalFrequency.weekly && weekDays != null) {
      return weekDays!.contains(dateOnly.weekday);
    }

    return false;
  }
}

@HiveType(typeId: 3)
enum GoalFrequency {
  @HiveField(0)
  daily,

  @HiveField(1)
  weekly,
}

@HiveType(typeId: 4)
enum ValidationType {
  @HiveField(0)
  solo,

  @HiveField(1)
  buddy,
}

@HiveType(typeId: 5)
enum GoalStatus {
  @HiveField(0)
  active,

  @HiveField(1)
  completed,

  @HiveField(2)
  failed,

  @HiveField(3)
  archived,
}
