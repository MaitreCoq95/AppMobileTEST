import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mox2/core/services/goal_service.dart';
import 'package:mox2/core/services/reconciliation_service.dart';
import 'package:mox2/core/providers/repository_providers.dart';

final goalServiceProvider = Provider<GoalService>((ref) {
  return GoalService(
    goalRepository: ref.watch(goalRepositoryProvider),
    checkInRepository: ref.watch(checkInRepositoryProvider),
    ledgerRepository: ref.watch(ledgerRepositoryProvider),
  );
});

final reconciliationServiceProvider = Provider<ReconciliationService>((ref) {
  return ReconciliationService(
    goalRepository: ref.watch(goalRepositoryProvider),
    checkInRepository: ref.watch(checkInRepositoryProvider),
    ledgerRepository: ref.watch(ledgerRepositoryProvider),
  );
});
