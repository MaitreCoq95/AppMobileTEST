import 'package:hive_flutter/hive_flutter.dart';
import 'package:mox2/domain/models/models.dart';
import 'package:mox2/data/repositories/goal_repository.dart';
import 'package:mox2/data/repositories/check_in_repository.dart';
import 'package:mox2/data/repositories/ledger_repository.dart';
import 'package:mox2/data/repositories/user_repository.dart';

class HiveInit {
  static Future<void> initialize() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(UserProfileAdapter());
    Hive.registerAdapter(UserRoleAdapter());
    Hive.registerAdapter(GoalAdapter());
    Hive.registerAdapter(GoalFrequencyAdapter());
    Hive.registerAdapter(ValidationTypeAdapter());
    Hive.registerAdapter(GoalStatusAdapter());
    Hive.registerAdapter(CheckInAdapter());
    Hive.registerAdapter(CheckInStatusAdapter());
    Hive.registerAdapter(LedgerEntryAdapter());
    Hive.registerAdapter(LedgerEntryTypeAdapter());
  }

  static Future<void> initializeRepositories({
    required GoalRepository goalRepo,
    required CheckInRepository checkInRepo,
    required LedgerRepository ledgerRepo,
    required UserRepository userRepo,
  }) async {
    await Future.wait([
      goalRepo.init(),
      checkInRepo.init(),
      ledgerRepo.init(),
      userRepo.init(),
    ]);
  }
}
