import 'package:hive/hive.dart';
import 'package:mox2/domain/models/models.dart';

class GoalRepository {
  static const String _boxName = 'goals';
  Box<Goal>? _box;

  Future<void> init() async {
    _box = await Hive.openBox<Goal>(_boxName);
  }

  Box<Goal> get box {
    if (_box == null || !_box!.isOpen) {
      throw Exception('GoalRepository not initialized');
    }
    return _box!;
  }

  Future<void> saveGoal(Goal goal) async {
    await box.put(goal.id, goal);
  }

  Goal? getGoal(String id) {
    return box.get(id);
  }

  List<Goal> getAllGoals() {
    return box.values.toList();
  }

  List<Goal> getActiveGoals() {
    return box.values
        .where((goal) => goal.status == GoalStatus.active)
        .toList();
  }

  List<Goal> getGoalsForDate(DateTime date) {
    return box.values
        .where((goal) =>
            goal.status == GoalStatus.active && goal.isActiveOnDate(date))
        .toList();
  }

  Future<void> deleteGoal(String id) async {
    await box.delete(id);
  }

  Future<void> updateGoalStatus(String id, GoalStatus status) async {
    final goal = getGoal(id);
    if (goal != null) {
      await saveGoal(goal.copyWith(status: status));
    }
  }
}
