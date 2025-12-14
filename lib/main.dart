import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mox2/core/theme/app_theme.dart';
import 'package:mox2/core/utils/hive_init.dart';
import 'package:mox2/core/providers/repository_providers.dart';
import 'package:mox2/features/onboarding/onboarding_screen.dart';
import 'package:mox2/features/home/home_screen.dart';
import 'package:mox2/features/goal/create_goal_step1_screen.dart';
import 'package:mox2/features/goal/create_goal_step2_screen.dart';
import 'package:mox2/features/goal/goal_details_screen.dart';
import 'package:mox2/features/goal/goal_completion_screen.dart';
import 'package:mox2/features/buddy/buddy_screen.dart';
// Uncomment to use demo seed data:
// import 'package:mox2/core/utils/seed_data.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await HiveInit.initialize();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Initialize all repositories
      await HiveInit.initializeRepositories(
        goalRepo: ref.read(goalRepositoryProvider),
        checkInRepo: ref.read(checkInRepositoryProvider),
        ledgerRepo: ref.read(ledgerRepositoryProvider),
        userRepo: ref.read(userRepositoryProvider),
      );

      // DEMO DATA - Uncomment to seed demo data on app start
      // await SeedData.seed(
      //   goalRepo: ref.read(goalRepositoryProvider),
      //   checkInRepo: ref.read(checkInRepositoryProvider),
      //   ledgerRepo: ref.read(ledgerRepositoryProvider),
      // );

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      debugPrint('Error initializing app: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'MOx2',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return MaterialApp(
      title: 'MOx2',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      initialRoute: _getInitialRoute(),
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return MaterialPageRoute(
              builder: (_) => const OnboardingScreen(),
            );
          case '/home':
            return MaterialPageRoute(
              builder: (_) => const HomeScreen(),
            );
          case '/create-goal':
            return MaterialPageRoute(
              builder: (_) => const CreateGoalStep1Screen(),
            );
          case '/create-goal-step2':
            return MaterialPageRoute(
              builder: (_) => const CreateGoalStep2Screen(),
            );
          case '/goal-details':
            final goalId = settings.arguments as String;
            return MaterialPageRoute(
              builder: (_) => GoalDetailsScreen(goalId: goalId),
            );
          case '/goal-completion':
            final goalId = settings.arguments as String;
            return MaterialPageRoute(
              builder: (_) => GoalCompletionScreen(goalId: goalId),
            );
          case '/buddy':
            return MaterialPageRoute(
              builder: (_) => const BuddyScreen(),
            );
          default:
            return MaterialPageRoute(
              builder: (_) => const OnboardingScreen(),
            );
        }
      },
    );
  }

  String _getInitialRoute() {
    final goalRepo = ref.read(goalRepositoryProvider);
    final goals = goalRepo.getAllGoals();

    // If there are goals, go to home, otherwise show onboarding
    return goals.isNotEmpty ? '/home' : '/';
  }
}
