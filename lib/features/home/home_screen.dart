import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mox2/domain/models/models.dart';
import 'package:mox2/core/providers/repository_providers.dart';
import 'package:mox2/core/providers/service_providers.dart';
import 'package:mox2/features/home/widgets/goal_card_today.dart';

final todayGoalsProvider = Provider<List<Goal>>((ref) {
  final goalRepo = ref.watch(goalRepositoryProvider);
  final now = DateTime.now();
  return goalRepo.getGoalsForDate(now);
});

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _isReconciling = true;

  @override
  void initState() {
    super.initState();
    _reconcile();
  }

  Future<void> _reconcile() async {
    try {
      final reconciliationService = ref.read(reconciliationServiceProvider);
      await reconciliationService.reconcileAllGoals();
    } finally {
      if (mounted) {
        setState(() {
          _isReconciling = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final todayGoals = ref.watch(todayGoalsProvider);
    final now = DateTime.now();
    final dateFormatter = DateFormat('EEEE d MMMM', 'fr_FR');

    return Scaffold(
      appBar: AppBar(
        title: const Text('MOx2'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.of(context).pushNamed('/buddy');
            },
          ),
        ],
      ),
      body: _isReconciling
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                setState(() {
                  _isReconciling = true;
                });
                await _reconcile();
              },
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    'Aujourd\'hui',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    dateFormatter.format(now),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 32),
                  if (todayGoals.isEmpty)
                    _buildEmptyState()
                  else
                    ...todayGoals.map((goal) => Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: GoalCardToday(goal: goal),
                        )),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).pushNamed('/create-goal');
        },
        icon: const Icon(Icons.add),
        label: const Text('Nouvel objectif'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 64),
        child: Column(
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 64,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun objectif actif aujourd\'hui',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Crée ton premier objectif pour commencer',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
