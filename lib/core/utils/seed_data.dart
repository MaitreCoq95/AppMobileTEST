import 'package:uuid/uuid.dart';
import 'package:mox2/domain/models/models.dart';
import 'package:mox2/data/repositories/goal_repository.dart';
import 'package:mox2/data/repositories/check_in_repository.dart';
import 'package:mox2/data/repositories/ledger_repository.dart';

/// Seed demo data for testing the app
/// Call this from main.dart when in debug mode
class SeedData {
  static Future<void> seed({
    required GoalRepository goalRepo,
    required CheckInRepository checkInRepo,
    required LedgerRepository ledgerRepo,
  }) async {
    const uuid = Uuid();

    // Clear existing data
    await goalRepo.box.clear();
    await checkInRepo.box.clear();
    await ledgerRepo.box.clear();

    // Create demo goals
    final now = DateTime.now();

    // Goal 1: Daily workout with stake and penalty (active, some progress)
    final goal1Id = uuid.v4();
    final goal1 = Goal(
      id: goal1Id,
      title: 'Faire du sport 30 min',
      frequency: GoalFrequency.daily,
      startDate: now.subtract(const Duration(days: 7)),
      endDate: now.add(const Duration(days: 23)),
      hasStake: true,
      stakeAmount: 100,
      hasPenalty: true,
      penaltyAmount: 5,
      associationLabel: 'Enfance / Santé',
      validationType: ValidationType.solo,
      status: GoalStatus.active,
      createdAt: now.subtract(const Duration(days: 7)),
    );
    await goalRepo.saveGoal(goal1);

    // Add stake deposit
    await ledgerRepo.saveEntry(LedgerEntry(
      id: uuid.v4(),
      goalId: goal1Id,
      type: LedgerEntryType.stakeDeposit,
      amount: 100,
      date: now.subtract(const Duration(days: 7)),
      description: 'Initial stake deposit',
    ));

    // Add check-ins for goal 1
    for (int i = 7; i >= 1; i--) {
      final date = now.subtract(Duration(days: i));
      final checkInId = uuid.v4();

      // Success on days 7, 6, 4, 2
      // Failed on day 5
      // Missed on days 3, 1
      CheckInStatus status;
      if ([7, 6, 4, 2].contains(i)) {
        status = CheckInStatus.success;
      } else if (i == 5) {
        status = CheckInStatus.failed;
        // Add penalty
        await ledgerRepo.saveEntry(LedgerEntry(
          id: uuid.v4(),
          goalId: goal1Id,
          type: LedgerEntryType.penalty,
          amount: 5,
          date: date,
          associationLabel: 'Enfance / Santé',
          checkInId: checkInId,
          description: 'Penalty for failed check-in',
        ));
      } else {
        status = CheckInStatus.missed;
        // Add penalty
        await ledgerRepo.saveEntry(LedgerEntry(
          id: uuid.v4(),
          goalId: goal1Id,
          type: LedgerEntryType.penalty,
          amount: 5,
          date: date,
          associationLabel: 'Enfance / Santé',
          checkInId: checkInId,
          description: 'Penalty for missed day',
        ));
      }

      await checkInRepo.saveCheckIn(CheckIn(
        id: checkInId,
        goalId: goal1Id,
        date: date,
        status: status,
        createdAt: date,
        validatedAt: status != CheckInStatus.pending ? date : null,
      ));
    }

    // Goal 2: Weekly reading (active, buddy mode)
    final goal2Id = uuid.v4();
    final goal2 = Goal(
      id: goal2Id,
      title: 'Lire 1h',
      frequency: GoalFrequency.weekly,
      weekDays: [1, 3, 5], // Monday, Wednesday, Friday
      startDate: now.subtract(const Duration(days: 14)),
      endDate: now.add(const Duration(days: 16)),
      hasStake: false,
      hasPenalty: true,
      penaltyAmount: 10,
      associationLabel: 'Environnement',
      validationType: ValidationType.buddy,
      status: GoalStatus.active,
      createdAt: now.subtract(const Duration(days: 14)),
    );
    await goalRepo.saveGoal(goal2);

    // Add some check-ins for goal 2
    // Last Monday (pending)
    final lastMonday = now.subtract(Duration(days: now.weekday - 1));
    await checkInRepo.saveCheckIn(CheckIn(
      id: uuid.v4(),
      goalId: goal2Id,
      date: lastMonday,
      status: CheckInStatus.pending,
      createdAt: lastMonday,
    ));

    // Goal 3: Daily meditation (new, just started today)
    final goal3Id = uuid.v4();
    final goal3 = Goal(
      id: goal3Id,
      title: 'Méditer 10 min',
      frequency: GoalFrequency.daily,
      startDate: DateTime(now.year, now.month, now.day),
      endDate: DateTime(now.year, now.month, now.day).add(const Duration(days: 30)),
      hasStake: true,
      stakeAmount: 50,
      hasPenalty: false,
      validationType: ValidationType.solo,
      status: GoalStatus.active,
      createdAt: now,
    );
    await goalRepo.saveGoal(goal3);

    // Add stake deposit
    await ledgerRepo.saveEntry(LedgerEntry(
      id: uuid.v4(),
      goalId: goal3Id,
      type: LedgerEntryType.stakeDeposit,
      amount: 50,
      date: now,
      description: 'Initial stake deposit',
    ));

    // Goal 4: Completed goal (success)
    final goal4Id = uuid.v4();
    final goal4 = Goal(
      id: goal4Id,
      title: 'Boire 2L d\'eau par jour',
      frequency: GoalFrequency.daily,
      startDate: now.subtract(const Duration(days: 30)),
      endDate: now.subtract(const Duration(days: 1)),
      hasStake: true,
      stakeAmount: 30,
      hasPenalty: false,
      validationType: ValidationType.solo,
      status: GoalStatus.completed,
      createdAt: now.subtract(const Duration(days: 30)),
    );
    await goalRepo.saveGoal(goal4);

    // Add stake deposit
    await ledgerRepo.saveEntry(LedgerEntry(
      id: uuid.v4(),
      goalId: goal4Id,
      type: LedgerEntryType.stakeDeposit,
      amount: 30,
      date: now.subtract(const Duration(days: 30)),
      description: 'Initial stake deposit',
    ));

    // Add refund
    await ledgerRepo.saveEntry(LedgerEntry(
      id: uuid.v4(),
      goalId: goal4Id,
      type: LedgerEntryType.refund,
      amount: 30,
      date: now.subtract(const Duration(days: 1)),
      description: 'Stake refund for completed goal',
    ));

    // Add all successful check-ins
    for (int i = 30; i >= 1; i--) {
      final date = now.subtract(Duration(days: i));
      await checkInRepo.saveCheckIn(CheckIn(
        id: uuid.v4(),
        goalId: goal4Id,
        date: date,
        status: CheckInStatus.success,
        createdAt: date,
        validatedAt: date,
      ));
    }

    debugPrint('✅ Demo data seeded successfully');
  }

  static void debugPrint(String message) {
    // ignore: avoid_print
    print(message);
  }
}
