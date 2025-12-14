import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mox2/domain/models/models.dart';
import 'package:mox2/core/providers/repository_providers.dart';

class GoalCompletionScreen extends ConsumerWidget {
  final String goalId;

  const GoalCompletionScreen({
    super.key,
    required this.goalId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalRepo = ref.watch(goalRepositoryProvider);
    final checkInRepo = ref.watch(checkInRepositoryProvider);
    final ledgerRepo = ref.watch(ledgerRepositoryProvider);

    final goal = goalRepo.getGoal(goalId);
    if (goal == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Objectif introuvable')),
        body: const Center(child: Text('Cet objectif n\'existe pas.')),
      );
    }

    final checkIns = checkInRepo.getCheckInsForGoal(goalId);
    final successCount = checkIns
        .where((c) => c.status == CheckInStatus.success)
        .length;
    final totalCount = checkIns.length;
    final successRate = totalCount > 0 ? (successCount / totalCount) * 100 : 0.0;
    final totalDonated = ledgerRepo.getTotalDonated(goalId);
    final protectedBalance = ledgerRepo.getProtectedBalance(goalId);

    final isSuccess = goal.status == GoalStatus.completed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bilan final'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Icon(
              isSuccess ? Icons.celebration : Icons.info_outline,
              size: 80,
              color: isSuccess ? Colors.green : Colors.orange,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            isSuccess ? 'Objectif réussi !' : 'Objectif terminé',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            goal.title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Card(
            color: isSuccess
                ? Theme.of(context).colorScheme.primaryContainer
                : Theme.of(context).colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  _buildStatRow(
                    context,
                    'Jours validés',
                    '$successCount / $totalCount',
                  ),
                  const Divider(height: 24),
                  _buildStatRow(
                    context,
                    'Taux de réussite',
                    '${successRate.toStringAsFixed(0)}%',
                  ),
                  if (goal.hasStake && goal.stakeAmount > 0) ...[
                    const Divider(height: 24),
                    _buildStatRow(
                      context,
                      'Stake initial',
                      '${goal.stakeAmount.toStringAsFixed(0)}€',
                    ),
                  ],
                  if (totalDonated > 0) ...[
                    const Divider(height: 24),
                    _buildStatRow(
                      context,
                      'Total pénalités',
                      '${totalDonated.toStringAsFixed(0)}€',
                      color: Colors.red,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (isSuccess && goal.hasStake && goal.stakeAmount > 0)
            Card(
              color: Colors.green.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet, color: Colors.green),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Stake récupéré',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Text(
                            '+${goal.stakeAmount.toStringAsFixed(0)}€',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (totalDonated > 0)
            Card(
              color: Theme.of(context).colorScheme.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.favorite, color: Colors.red),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Montant attribué à l\'association',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          Text(
                            '${totalDonated.toStringAsFixed(0)}€',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          if (goal.associationLabel != null)
                            Text(
                              goal.associationLabel!,
                              style:
                                  Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurfaceVariant,
                                      ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                isSuccess
                    ? 'Bravo ! Tu as tenu ton engagement. Continue comme ça !'
                    : totalDonated > 0
                        ? 'L\'objectif n\'a pas été complètement atteint, mais ton engagement a contribué à une bonne cause. Continue d\'avancer !'
                        : 'L\'objectif n\'a pas été complètement atteint, mais chaque tentative est un pas en avant. Continue !',
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/home',
                (route) => false,
              );
            },
            child: const Text('Retour à l\'accueil'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(
    BuildContext context,
    String label,
    String value, {
    Color? color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
      ],
    );
  }
}
