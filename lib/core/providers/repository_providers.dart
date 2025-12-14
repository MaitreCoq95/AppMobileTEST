import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mox2/data/repositories/goal_repository.dart';
import 'package:mox2/data/repositories/check_in_repository.dart';
import 'package:mox2/data/repositories/ledger_repository.dart';
import 'package:mox2/data/repositories/user_repository.dart';

final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  return GoalRepository();
});

final checkInRepositoryProvider = Provider<CheckInRepository>((ref) {
  return CheckInRepository();
});

final ledgerRepositoryProvider = Provider<LedgerRepository>((ref) {
  return LedgerRepository();
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository();
});
