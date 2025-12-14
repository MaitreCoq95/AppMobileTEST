import 'package:hive/hive.dart';

part 'check_in.g.dart';

@HiveType(typeId: 6)
class CheckIn {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String goalId;

  @HiveField(2)
  final DateTime date;

  @HiveField(3)
  final CheckInStatus status;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final DateTime? validatedAt;

  @HiveField(6)
  final String? validatedBy; // user or buddy ID

  @HiveField(7)
  final String? note;

  CheckIn({
    required this.id,
    required this.goalId,
    required this.date,
    required this.status,
    required this.createdAt,
    this.validatedAt,
    this.validatedBy,
    this.note,
  });

  CheckIn copyWith({
    String? id,
    String? goalId,
    DateTime? date,
    CheckInStatus? status,
    DateTime? createdAt,
    DateTime? validatedAt,
    String? validatedBy,
    String? note,
  }) {
    return CheckIn(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      date: date ?? this.date,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      validatedAt: validatedAt ?? this.validatedAt,
      validatedBy: validatedBy ?? this.validatedBy,
      note: note ?? this.note,
    );
  }
}

@HiveType(typeId: 7)
enum CheckInStatus {
  @HiveField(0)
  pending, // Waiting for buddy validation

  @HiveField(1)
  success, // Validated

  @HiveField(2)
  failed, // User clicked "Raté" or buddy rejected

  @HiveField(3)
  missed, // Auto-generated for missed days
}
