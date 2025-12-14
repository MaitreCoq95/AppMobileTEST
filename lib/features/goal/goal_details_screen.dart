import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mox2/domain/models/models.dart';
import 'package:mox2/core/providers/repository_providers.dart';
import 'package:mox2/core/providers/service_providers.dart';

class GoalDetailsScreen extends ConsumerWidget {
  final String goalId;

  const GoalDetailsScreen({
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
    final ledgerEntries = ledgerRepo.getEntriesForGoal(goalId);
    final streak = checkInRepo.getSuccessStreak(goalId);
    final successRate = checkInRepo.getSuccessRate(goalId);
    final protectedBalance = ledgerRepo.getProtectedBalance(goalId);
    final totalPenalties = ledgerRepo.getTotalPenalties(goalId);
    final totalDonated = ledgerRepo.getTotalDonated(goalId);

    return Scaffold(
      appBar: AppBar(
        title: Text(goal.title),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'complete') {
                _handleCompleteGoal(context, ref, goal);
              } else if (value == 'archive') {
                await goalRepo.updateGoalStatus(goalId, GoalStatus.archived);
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'complete',
                child: Text('Terminer l\'objectif'),
              ),
              const PopupMenuItem(
                value: 'archive',
                child: Text('Archiver'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSummaryCard(context, goal, streak, successRate,
              protectedBalance, totalPenalties, totalDonated),
          const SizedBox(height: 24),
          _buildCalendarSection(context, goal, checkIns),
          const SizedBox(height: 24),
          _buildLedgerSection(context, ledgerEntries),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    BuildContext context,
    Goal goal,
    int streak,
    double successRate,
    double protectedBalance,
    double totalPenalties,
    double totalDonated,
  ) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Résumé',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    context,
                    'Streak',
                    '$streak jours',
                    Icons.local_fire_department,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    context,
                    'Réussite',
                    '${successRate.toStringAsFixed(0)}%',
                    Icons.trending_up,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    context,
                    'Solde protégé',
                    '${protectedBalance.toStringAsFixed(0)}€',
                    Icons.shield,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    context,
                    'Pénalités',
                    '${totalPenalties.toStringAsFixed(0)}€',
                    Icons.warning_amber,
                  ),
                ),
              ],
            ),
            if (totalDonated > 0) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.favorite, color: Colors.red),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total attribué à l\'association',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            '${totalDonated.toStringAsFixed(0)}€ → ${goal.associationLabel ?? 'Association'}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16),
            const SizedBox(width: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  Widget _buildCalendarSection(
    BuildContext context,
    Goal goal,
    List<CheckIn> checkIns,
  ) {
    final dateFormatter = DateFormat('dd/MM/yyyy');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Calendrier',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            if (checkIns.isEmpty)
              const Text('Aucune donnée disponible')
            else
              ...checkIns.reversed.take(10).map((checkIn) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      _buildStatusIcon(context, checkIn.status),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(dateFormatter.format(checkIn.date)),
                      ),
                      Text(
                        _getStatusLabel(checkIn.status),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIcon(BuildContext context, CheckInStatus status) {
    switch (status) {
      case CheckInStatus.success:
        return const Icon(Icons.check_circle, color: Colors.green, size: 20);
      case CheckInStatus.pending:
        return const Icon(Icons.schedule, color: Colors.orange, size: 20);
      case CheckInStatus.failed:
        return const Icon(Icons.cancel, color: Colors.red, size: 20);
      case CheckInStatus.missed:
        return const Icon(Icons.remove_circle, color: Colors.grey, size: 20);
    }
  }

  String _getStatusLabel(CheckInStatus status) {
    switch (status) {
      case CheckInStatus.success:
        return 'Validé';
      case CheckInStatus.pending:
        return 'En attente';
      case CheckInStatus.failed:
        return 'Raté';
      case CheckInStatus.missed:
        return 'Manqué';
    }
  }

  Widget _buildLedgerSection(
    BuildContext context,
    List<LedgerEntry> entries,
  ) {
    final dateFormatter = DateFormat('dd/MM/yyyy HH:mm');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Historique financier',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            if (entries.isEmpty)
              const Text('Aucune transaction')
            else
              ...entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getEntryTypeLabel(entry.type),
                              style:
                                  Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                            ),
                            Text(
                              dateFormatter.format(entry.date),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            if (entry.description != null)
                              Text(
                                entry.description!,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      fontStyle: FontStyle.italic,
                                    ),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        _formatAmount(entry.type, entry.amount),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: _getAmountColor(context, entry.type),
                            ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  String _getEntryTypeLabel(LedgerEntryType type) {
    switch (type) {
      case LedgerEntryType.stakeDeposit:
        return 'Dépôt initial';
      case LedgerEntryType.penalty:
        return 'Pénalité';
      case LedgerEntryType.refund:
        return 'Remboursement';
      case LedgerEntryType.adjustment:
        return 'Ajustement';
    }
  }

  String _formatAmount(LedgerEntryType type, double amount) {
    final prefix = type == LedgerEntryType.stakeDeposit ? '+' : '-';
    return '$prefix${amount.toStringAsFixed(0)}€';
  }

  Color _getAmountColor(BuildContext context, LedgerEntryType type) {
    switch (type) {
      case LedgerEntryType.stakeDeposit:
        return Colors.green;
      case LedgerEntryType.penalty:
        return Colors.red;
      case LedgerEntryType.refund:
        return Colors.blue;
      case LedgerEntryType.adjustment:
        return Theme.of(context).colorScheme.onSurface;
    }
  }

  Future<void> _handleCompleteGoal(
    BuildContext context,
    WidgetRef ref,
    Goal goal,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terminer l\'objectif'),
        content: const Text(
          'Es-tu sûr de vouloir terminer cet objectif ? Le bilan final sera calculé.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Terminer'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final goalService = ref.read(goalServiceProvider);
    await goalService.completeGoal(goal.id);

    if (context.mounted) {
      Navigator.of(context).pushReplacementNamed(
        '/goal-completion',
        arguments: goal.id,
      );
    }
  }
}
