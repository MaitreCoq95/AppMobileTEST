import 'package:uuid/uuid.dart';
import 'package:mox2/domain/models/models.dart';
import 'package:mox2/data/repositories/goal_repository.dart';
import 'package:mox2/data/repositories/check_in_repository.dart';
import 'package:mox2/data/repositories/ledger_repository.dart';

class ReconciliationService {
  final GoalRepository goalRepository;
  final CheckInRepository checkInRepository;
  final LedgerRepository ledgerRepository;

  ReconciliationService({
    required this.goalRepository,
    required this.checkInRepository,
    required this.ledgerRepository,
  });

  /// Reconciles all active goals by checking for missed days
  /// This should be called when the app starts
  Future<void> reconcileAllGoals() async {
    final activeGoals = goalRepository.getActiveGoals();
    final now = DateTime.now();

    for (final goal in activeGoals) {
      await reconcileGoal(goal, now);
    }
  }

  /// Reconciles a specific goal for missed days
  Future<void> reconcileGoal(Goal goal, DateTime currentDate) async {
    final today = DateTime(
      currentDate.year,
      currentDate.month,
      currentDate.day,
    );

    // Start from the goal start date
    var checkDate = DateTime(
      goal.startDate.year,
      goal.startDate.month,
      goal.startDate.day,
    );

    // Check each day from start to yesterday
    while (checkDate.isBefore(today)) {
      // Skip if this day is not active for this goal
      if (!goal.isActiveOnDate(checkDate)) {
        checkDate = checkDate.add(const Duration(days: 1));
        continue;
      }

      // Check if there's already a check-in for this date
      if (!checkInRepository.hasCheckInForDate(goal.id, checkDate)) {
        // Create a missed check-in
        await _createMissedCheckIn(goal, checkDate);
      }

      checkDate = checkDate.add(const Duration(days: 1));
    }
  }

  /// Creates a missed check-in and applies penalty if configured
  Future<void> _createMissedCheckIn(Goal goal, DateTime date) async {
    const uuid = Uuid();
    final now = DateTime.now();

    // Create missed check-in
    final checkIn = CheckIn(
      id: uuid.v4(),
      goalId: goal.id,
      date: date,
      status: CheckInStatus.missed,
      createdAt: now,
      validatedAt: now,
      note: 'Auto-generated for missed day',
    );

    await checkInRepository.saveCheckIn(checkIn);

    // Apply penalty if configured
    if (goal.hasPenalty && goal.penaltyAmount > 0) {
      final ledgerEntry = LedgerEntry(
        id: uuid.v4(),
        goalId: goal.id,
        type: LedgerEntryType.penalty,
        amount: goal.penaltyAmount,
        date: now,
        associationLabel: goal.associationLabel,
        checkInId: checkIn.id,
        description: 'Penalty for missed day: ${_formatDate(date)}',
      );

      await ledgerRepository.saveEntry(ledgerEntry);
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
