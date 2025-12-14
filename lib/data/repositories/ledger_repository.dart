import 'package:hive/hive.dart';
import 'package:mox2/domain/models/models.dart';

class LedgerRepository {
  static const String _boxName = 'ledger';
  Box<LedgerEntry>? _box;

  Future<void> init() async {
    _box = await Hive.openBox<LedgerEntry>(_boxName);
  }

  Box<LedgerEntry> get box {
    if (_box == null || !_box!.isOpen) {
      throw Exception('LedgerRepository not initialized');
    }
    return _box!;
  }

  Future<void> saveEntry(LedgerEntry entry) async {
    await box.put(entry.id, entry);
  }

  LedgerEntry? getEntry(String id) {
    return box.get(id);
  }

  List<LedgerEntry> getEntriesForGoal(String goalId) {
    return box.values
        .where((entry) => entry.goalId == goalId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> deleteEntry(String id) async {
    await box.delete(id);
  }

  double getProtectedBalance(String goalId) {
    final entries = getEntriesForGoal(goalId);
    double balance = 0;

    for (final entry in entries) {
      switch (entry.type) {
        case LedgerEntryType.stakeDeposit:
          balance += entry.amount;
          break;
        case LedgerEntryType.penalty:
          balance -= entry.amount;
          break;
        case LedgerEntryType.refund:
          balance -= entry.amount;
          break;
        case LedgerEntryType.adjustment:
          // Could be positive or negative
          balance += entry.amount;
          break;
      }
    }

    return balance;
  }

  double getTotalPenalties(String goalId) {
    return getEntriesForGoal(goalId)
        .where((entry) => entry.type == LedgerEntryType.penalty)
        .fold(0.0, (sum, entry) => sum + entry.amount);
  }

  double getTotalDonated(String goalId) {
    // Total donated = penalties (since they go to association)
    return getTotalPenalties(goalId);
  }

  List<LedgerEntry> getPenaltiesWithAssociation(String goalId) {
    return getEntriesForGoal(goalId)
        .where((entry) =>
            entry.type == LedgerEntryType.penalty &&
            entry.associationLabel != null)
        .toList();
  }
}
