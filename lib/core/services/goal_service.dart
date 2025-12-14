import 'package:uuid/uuid.dart';
import 'package:mox2/domain/models/models.dart';
import 'package:mox2/data/repositories/goal_repository.dart';
import 'package:mox2/data/repositories/check_in_repository.dart';
import 'package:mox2/data/repositories/ledger_repository.dart';

class GoalService {
  final GoalRepository goalRepository;
  final CheckInRepository checkInRepository;
  final LedgerRepository ledgerRepository;

  GoalService({
    required this.goalRepository,
    required this.checkInRepository,
    required this.ledgerRepository,
  });

  /// Creates a new goal and initial stake deposit if configured
  Future<Goal> createGoal({
    required String title,
    required GoalFrequency frequency,
    List<int>? weekDays,
    required DateTime startDate,
    required DateTime endDate,
    bool hasStake = false,
    double stakeAmount = 0,
    bool hasPenalty = false,
    double penaltyAmount = 0,
    String? associationLabel,
    ValidationType validationType = ValidationType.solo,
    String? buddyId,
  }) async {
    const uuid = Uuid();
    final now = DateTime.now();

    final goal = Goal(
      id: uuid.v4(),
      title: title,
      frequency: frequency,
      weekDays: weekDays,
      startDate: startDate,
      endDate: endDate,
      hasStake: hasStake,
      stakeAmount: stakeAmount,
      hasPenalty: hasPenalty,
      penaltyAmount: penaltyAmount,
      associationLabel: associationLabel,
      validationType: validationType,
      buddyId: buddyId,
      status: GoalStatus.active,
      createdAt: now,
    );

    await goalRepository.saveGoal(goal);

    // Create stake deposit entry if configured
    if (hasStake && stakeAmount > 0) {
      final stakeEntry = LedgerEntry(
        id: uuid.v4(),
        goalId: goal.id,
        type: LedgerEntryType.stakeDeposit,
        amount: stakeAmount,
        date: now,
        description: 'Initial stake deposit',
      );

      await ledgerRepository.saveEntry(stakeEntry);
    }

    return goal;
  }

  /// Marks a check-in as done (success or pending for buddy)
  Future<void> markAsDone(Goal goal, DateTime date, String userId) async {
    const uuid = Uuid();
    final now = DateTime.now();

    final status = goal.validationType == ValidationType.solo
        ? CheckInStatus.success
        : CheckInStatus.pending;

    final checkIn = CheckIn(
      id: uuid.v4(),
      goalId: goal.id,
      date: date,
      status: status,
      createdAt: now,
      validatedAt: status == CheckInStatus.success ? now : null,
      validatedBy: status == CheckInStatus.success ? userId : null,
    );

    await checkInRepository.saveCheckIn(checkIn);
  }

  /// Marks a check-in as failed and applies penalty
  Future<void> markAsFailed(Goal goal, DateTime date) async {
    const uuid = Uuid();
    final now = DateTime.now();

    final checkIn = CheckIn(
      id: uuid.v4(),
      goalId: goal.id,
      date: date,
      status: CheckInStatus.failed,
      createdAt: now,
      validatedAt: now,
    );

    await checkInRepository.saveCheckIn(checkIn);

    // Apply penalty if configured
    if (goal.hasPenalty && goal.penaltyAmount > 0) {
      final penaltyEntry = LedgerEntry(
        id: uuid.v4(),
        goalId: goal.id,
        type: LedgerEntryType.penalty,
        amount: goal.penaltyAmount,
        date: now,
        associationLabel: goal.associationLabel,
        checkInId: checkIn.id,
        description: 'Penalty for failed check-in',
      );

      await ledgerRepository.saveEntry(penaltyEntry);
    }
  }

  /// Buddy approves a pending check-in
  Future<void> buddyApprove(String checkInId, String buddyId) async {
    final checkIn = checkInRepository.getCheckIn(checkInId);
    if (checkIn == null || checkIn.status != CheckInStatus.pending) {
      return;
    }

    final updatedCheckIn = checkIn.copyWith(
      status: CheckInStatus.success,
      validatedAt: DateTime.now(),
      validatedBy: buddyId,
    );

    await checkInRepository.saveCheckIn(updatedCheckIn);
  }

  /// Buddy rejects a pending check-in and applies penalty
  Future<void> buddyReject(String checkInId, String buddyId) async {
    final checkIn = checkInRepository.getCheckIn(checkInId);
    if (checkIn == null || checkIn.status != CheckInStatus.pending) {
      return;
    }

    final updatedCheckIn = checkIn.copyWith(
      status: CheckInStatus.failed,
      validatedAt: DateTime.now(),
      validatedBy: buddyId,
    );

    await checkInRepository.saveCheckIn(updatedCheckIn);

    // Apply penalty if configured
    final goal = goalRepository.getGoal(checkIn.goalId);
    if (goal != null && goal.hasPenalty && goal.penaltyAmount > 0) {
      const uuid = Uuid();
      final penaltyEntry = LedgerEntry(
        id: uuid.v4(),
        goalId: goal.id,
        type: LedgerEntryType.penalty,
        amount: goal.penaltyAmount,
        date: DateTime.now(),
        associationLabel: goal.associationLabel,
        checkInId: checkIn.id,
        description: 'Penalty for buddy-rejected check-in',
      );

      await ledgerRepository.saveEntry(penaltyEntry);
    }
  }

  /// Completes a goal and refunds stake if successful
  Future<void> completeGoal(String goalId) async {
    final goal = goalRepository.getGoal(goalId);
    if (goal == null) return;

    final checkIns = checkInRepository.getCheckInsForGoal(goalId);
    final failedCount = checkIns
        .where((c) =>
            c.status == CheckInStatus.failed || c.status == CheckInStatus.missed)
        .length;

    final newStatus =
        failedCount == 0 ? GoalStatus.completed : GoalStatus.failed;

    await goalRepository.updateGoalStatus(goalId, newStatus);

    // Refund stake if goal completed successfully
    if (newStatus == GoalStatus.completed &&
        goal.hasStake &&
        goal.stakeAmount > 0) {
      const uuid = Uuid();
      final refundEntry = LedgerEntry(
        id: uuid.v4(),
        goalId: goalId,
        type: LedgerEntryType.refund,
        amount: goal.stakeAmount,
        date: DateTime.now(),
        description: 'Stake refund for completed goal',
      );

      await ledgerRepository.saveEntry(refundEntry);
    }
  }
}
