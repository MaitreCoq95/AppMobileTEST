import 'package:hive/hive.dart';
import 'package:mox2/domain/models/models.dart';

class CheckInRepository {
  static const String _boxName = 'checkIns';
  Box<CheckIn>? _box;

  Future<void> init() async {
    _box = await Hive.openBox<CheckIn>(_boxName);
  }

  Box<CheckIn> get box {
    if (_box == null || !_box!.isOpen) {
      throw Exception('CheckInRepository not initialized');
    }
    return _box!;
  }

  Future<void> saveCheckIn(CheckIn checkIn) async {
    await box.put(checkIn.id, checkIn);
  }

  CheckIn? getCheckIn(String id) {
    return box.get(id);
  }

  List<CheckIn> getCheckInsForGoal(String goalId) {
    return box.values.where((checkIn) => checkIn.goalId == goalId).toList();
  }

  CheckIn? getCheckInForDate(String goalId, DateTime date) {
    final dateOnly = DateTime(date.year, date.month, date.day);
    return box.values.firstWhere(
      (checkIn) {
        final checkInDate = DateTime(
          checkIn.date.year,
          checkIn.date.month,
          checkIn.date.day,
        );
        return checkIn.goalId == goalId && checkInDate == dateOnly;
      },
      orElse: () => CheckIn(
        id: '',
        goalId: '',
        date: DateTime.now(),
        status: CheckInStatus.pending,
        createdAt: DateTime.now(),
      ),
    );
  }

  bool hasCheckInForDate(String goalId, DateTime date) {
    final checkIn = getCheckInForDate(goalId, date);
    return checkIn.id.isNotEmpty;
  }

  List<CheckIn> getPendingCheckInsForBuddy() {
    return box.values
        .where((checkIn) => checkIn.status == CheckInStatus.pending)
        .toList();
  }

  Future<void> deleteCheckIn(String id) async {
    await box.delete(id);
  }

  int getSuccessStreak(String goalId) {
    final checkIns = getCheckInsForGoal(goalId)
      ..sort((a, b) => b.date.compareTo(a.date));

    int streak = 0;
    for (final checkIn in checkIns) {
      if (checkIn.status == CheckInStatus.success) {
        streak++;
      } else if (checkIn.status == CheckInStatus.failed ||
          checkIn.status == CheckInStatus.missed) {
        break;
      }
    }
    return streak;
  }

  double getSuccessRate(String goalId) {
    final checkIns = getCheckInsForGoal(goalId);
    if (checkIns.isEmpty) return 0.0;

    final successCount = checkIns
        .where((checkIn) => checkIn.status == CheckInStatus.success)
        .length;
    return (successCount / checkIns.length) * 100;
  }
}
