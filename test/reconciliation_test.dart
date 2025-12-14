import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mox2/domain/models/models.dart';
import 'package:mox2/data/repositories/goal_repository.dart';
import 'package:mox2/data/repositories/check_in_repository.dart';
import 'package:mox2/data/repositories/ledger_repository.dart';
import 'package:mox2/core/services/reconciliation_service.dart';

void main() {
  late GoalRepository goalRepo;
  late CheckInRepository checkInRepo;
  late LedgerRepository ledgerRepo;
  late ReconciliationService reconciliationService;

  setUp(() async {
    // Initialize Hive for testing
    Hive.init('./test_hive');

    goalRepo = GoalRepository();
    checkInRepo = CheckInRepository();
    ledgerRepo = LedgerRepository();

    await goalRepo.init();
    await checkInRepo.init();
    await ledgerRepo.init();

    reconciliationService = ReconciliationService(
      goalRepository: goalRepo,
      checkInRepository: checkInRepo,
      ledgerRepository: ledgerRepo,
    );
  });

  tearDown(() async {
    await goalRepo.box.clear();
    await checkInRepo.box.clear();
    await ledgerRepo.box.clear();
  });

  group('Reconciliation Service', () {
    test('should create missed check-ins for past days', () async {
      // Create a goal that started 5 days ago
      final startDate = DateTime.now().subtract(const Duration(days: 5));
      final endDate = DateTime.now().add(const Duration(days: 25));

      final goal = Goal(
        id: 'test_goal_1',
        title: 'Test Goal',
        frequency: GoalFrequency.daily,
        startDate: startDate,
        endDate: endDate,
        hasPenalty: true,
        penaltyAmount: 5,
        associationLabel: 'Test Association',
        createdAt: startDate,
      );

      await goalRepo.saveGoal(goal);

      // Reconcile
      await reconciliationService.reconcileAllGoals();

      // Check that 5 missed check-ins were created (5 days ago to yesterday)
      final checkIns = checkInRepo.getCheckInsForGoal(goal.id);
      expect(checkIns.length, 5);
      expect(
        checkIns.every((c) => c.status == CheckInStatus.missed),
        true,
      );
    });

    test('should apply penalty for each missed day', () async {
      final startDate = DateTime.now().subtract(const Duration(days: 3));
      final endDate = DateTime.now().add(const Duration(days: 27));

      final goal = Goal(
        id: 'test_goal_2',
        title: 'Test Goal with Penalty',
        frequency: GoalFrequency.daily,
        startDate: startDate,
        endDate: endDate,
        hasPenalty: true,
        penaltyAmount: 10,
        associationLabel: 'Test Association',
        createdAt: startDate,
      );

      await goalRepo.saveGoal(goal);

      await reconciliationService.reconcileAllGoals();

      // Check penalties
      final penalties = ledgerRepo.getEntriesForGoal(goal.id);
      expect(penalties.length, 3); // 3 days missed
      expect(
        penalties.every((p) => p.type == LedgerEntryType.penalty),
        true,
      );
      expect(
        penalties.every((p) => p.amount == 10),
        true,
      );

      final totalPenalties = ledgerRepo.getTotalPenalties(goal.id);
      expect(totalPenalties, 30); // 3 days * 10€
    });

    test('should not create duplicate missed check-ins', () async {
      final startDate = DateTime.now().subtract(const Duration(days: 2));
      final endDate = DateTime.now().add(const Duration(days: 28));

      final goal = Goal(
        id: 'test_goal_3',
        title: 'Test Goal No Duplicates',
        frequency: GoalFrequency.daily,
        startDate: startDate,
        endDate: endDate,
        createdAt: startDate,
      );

      await goalRepo.saveGoal(goal);

      // Reconcile twice
      await reconciliationService.reconcileAllGoals();
      await reconciliationService.reconcileAllGoals();

      // Should still have only 2 missed check-ins
      final checkIns = checkInRepo.getCheckInsForGoal(goal.id);
      expect(checkIns.length, 2);
    });

    test('should respect weekly frequency', () async {
      final startDate = DateTime.now().subtract(const Duration(days: 7));
      final endDate = DateTime.now().add(const Duration(days: 23));

      // Only Monday (1) and Friday (5)
      final goal = Goal(
        id: 'test_goal_4',
        title: 'Test Weekly Goal',
        frequency: GoalFrequency.weekly,
        weekDays: [1, 5],
        startDate: startDate,
        endDate: endDate,
        createdAt: startDate,
      );

      await goalRepo.saveGoal(goal);

      await reconciliationService.reconcileAllGoals();

      // Should only create missed check-ins for Mondays and Fridays in the past week
      final checkIns = checkInRepo.getCheckInsForGoal(goal.id);
      expect(checkIns.length, lessThan(7)); // Not all 7 days
    });
  });

  group('Streak Calculation', () {
    test('should calculate success streak correctly', () async {
      final goal = Goal(
        id: 'test_goal_5',
        title: 'Streak Test',
        frequency: GoalFrequency.daily,
        startDate: DateTime.now().subtract(const Duration(days: 10)),
        endDate: DateTime.now().add(const Duration(days: 20)),
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
      );

      await goalRepo.saveGoal(goal);

      // Add 5 successful check-ins
      for (int i = 1; i <= 5; i++) {
        final checkIn = CheckIn(
          id: 'check_$i',
          goalId: goal.id,
          date: DateTime.now().subtract(Duration(days: i)),
          status: CheckInStatus.success,
          createdAt: DateTime.now(),
        );
        await checkInRepo.saveCheckIn(checkIn);
      }

      final streak = checkInRepo.getSuccessStreak(goal.id);
      expect(streak, 5);
    });

    test('should break streak on failed check-in', () async {
      final goal = Goal(
        id: 'test_goal_6',
        title: 'Broken Streak Test',
        frequency: GoalFrequency.daily,
        startDate: DateTime.now().subtract(const Duration(days: 10)),
        endDate: DateTime.now().add(const Duration(days: 20)),
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
      );

      await goalRepo.saveGoal(goal);

      // Add 2 successful, 1 failed, 3 successful
      await checkInRepo.saveCheckIn(CheckIn(
        id: 'check_1',
        goalId: goal.id,
        date: DateTime.now().subtract(const Duration(days: 1)),
        status: CheckInStatus.success,
        createdAt: DateTime.now(),
      ));

      await checkInRepo.saveCheckIn(CheckIn(
        id: 'check_2',
        goalId: goal.id,
        date: DateTime.now().subtract(const Duration(days: 2)),
        status: CheckInStatus.success,
        createdAt: DateTime.now(),
      ));

      await checkInRepo.saveCheckIn(CheckIn(
        id: 'check_3',
        goalId: goal.id,
        date: DateTime.now().subtract(const Duration(days: 3)),
        status: CheckInStatus.failed,
        createdAt: DateTime.now(),
      ));

      final streak = checkInRepo.getSuccessStreak(goal.id);
      expect(streak, 2); // Only the 2 most recent successful check-ins
    });

    test('should calculate success rate correctly', () async {
      final goal = Goal(
        id: 'test_goal_7',
        title: 'Success Rate Test',
        frequency: GoalFrequency.daily,
        startDate: DateTime.now().subtract(const Duration(days: 10)),
        endDate: DateTime.now().add(const Duration(days: 20)),
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
      );

      await goalRepo.saveGoal(goal);

      // Add 7 successful and 3 failed
      for (int i = 1; i <= 7; i++) {
        await checkInRepo.saveCheckIn(CheckIn(
          id: 'success_$i',
          goalId: goal.id,
          date: DateTime.now().subtract(Duration(days: i)),
          status: CheckInStatus.success,
          createdAt: DateTime.now(),
        ));
      }

      for (int i = 1; i <= 3; i++) {
        await checkInRepo.saveCheckIn(CheckIn(
          id: 'failed_$i',
          goalId: goal.id,
          date: DateTime.now().subtract(Duration(days: 7 + i)),
          status: CheckInStatus.failed,
          createdAt: DateTime.now(),
        ));
      }

      final successRate = checkInRepo.getSuccessRate(goal.id);
      expect(successRate, 70.0); // 7 out of 10 = 70%
    });
  });
}
