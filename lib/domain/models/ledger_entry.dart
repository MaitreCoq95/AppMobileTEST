import 'package:hive/hive.dart';

part 'ledger_entry.g.dart';

@HiveType(typeId: 8)
class LedgerEntry {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String goalId;

  @HiveField(2)
  final LedgerEntryType type;

  @HiveField(3)
  final double amount;

  @HiveField(4)
  final DateTime date;

  @HiveField(5)
  final String? associationLabel;

  @HiveField(6)
  final String? checkInId;

  @HiveField(7)
  final String? description;

  LedgerEntry({
    required this.id,
    required this.goalId,
    required this.type,
    required this.amount,
    required this.date,
    this.associationLabel,
    this.checkInId,
    this.description,
  });

  LedgerEntry copyWith({
    String? id,
    String? goalId,
    LedgerEntryType? type,
    double? amount,
    DateTime? date,
    String? associationLabel,
    String? checkInId,
    String? description,
  }) {
    return LedgerEntry(
      id: id ?? this.id,
      goalId: goalId ?? this.goalId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      associationLabel: associationLabel ?? this.associationLabel,
      checkInId: checkInId ?? this.checkInId,
      description: description ?? this.description,
    );
  }
}

@HiveType(typeId: 9)
enum LedgerEntryType {
  @HiveField(0)
  stakeDeposit, // Initial stake deposit

  @HiveField(1)
  penalty, // Penalty for failed check-in

  @HiveField(2)
  refund, // Stake refund when goal is completed

  @HiveField(3)
  adjustment, // Manual adjustment
}
