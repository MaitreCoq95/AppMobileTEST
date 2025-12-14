import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mox2/domain/models/models.dart';
import 'package:mox2/core/providers/repository_providers.dart';
import 'package:mox2/core/providers/service_providers.dart';

class GoalCardToday extends ConsumerWidget {
  final Goal goal;

  const GoalCardToday({
    super.key,
    required this.goal,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final checkInRepo = ref.watch(checkInRepositoryProvider);
    final today = DateTime.now();
    final checkIn = checkInRepo.hasCheckInForDate(goal.id, today)
        ? checkInRepo.getCheckInForDate(goal.id, today)
        : null;

    return Card(
      child: InkWell(
        onTap: () {
          Navigator.of(context).pushNamed(
            '/goal-details',
            arguments: goal.id,
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      goal.title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  _buildStatusBadge(context, checkIn),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    goal.frequency == GoalFrequency.daily
                        ? 'Quotidien'
                        : 'Hebdomadaire',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  if (goal.hasPenalty) ...[
                    const SizedBox(width: 16),
                    Icon(
                      Icons.warning_amber,
                      size: 16,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${goal.penaltyAmount.toStringAsFixed(0)}€ / échec',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              if (checkIn == null || checkIn.id.isEmpty)
                _buildActionButtons(context, ref)
              else
                _buildStatusMessage(context, checkIn),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context, CheckIn? checkIn) {
    if (checkIn == null || checkIn.id.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          'À valider',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
        ),
      );
    }

    switch (checkIn.status) {
      case CheckInStatus.success:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check, size: 16, color: Colors.green),
              const SizedBox(width: 4),
              Text(
                'Validé',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.green,
                    ),
              ),
            ],
          ),
        );
      case CheckInStatus.pending:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.orange.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.schedule, size: 16, color: Colors.orange),
              const SizedBox(width: 4),
              Text(
                'En attente buddy',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.orange,
                    ),
              ),
            ],
          ),
        );
      case CheckInStatus.failed:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.red.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.close, size: 16, color: Colors.red),
              const SizedBox(width: 4),
              Text(
                'Raté',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.red,
                    ),
              ),
            ],
          ),
        );
      case CheckInStatus.missed:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.grey.withOpacity(0.2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.remove, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                'Manqué',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Colors.grey,
                    ),
              ),
            ],
          ),
        );
    }
  }

  Widget _buildActionButtons(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _handleDone(context, ref),
            icon: const Icon(Icons.check),
            label: const Text('Fait'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.green,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _handleFailed(context, ref),
            icon: const Icon(Icons.close),
            label: const Text('Raté'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusMessage(BuildContext context, CheckIn checkIn) {
    String message = '';
    switch (checkIn.status) {
      case CheckInStatus.success:
        message = 'Bravo ! Tu as validé cet objectif aujourd\'hui.';
        break;
      case CheckInStatus.pending:
        message = 'En attente de validation par ton buddy.';
        break;
      case CheckInStatus.failed:
        message = 'Cet objectif n\'a pas été atteint aujourd\'hui.';
        break;
      case CheckInStatus.missed:
        message = 'Cet objectif a été manqué.';
        break;
    }

    return Text(
      message,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontStyle: FontStyle.italic,
          ),
    );
  }

  Future<void> _handleDone(BuildContext context, WidgetRef ref) async {
    final goalService = ref.read(goalServiceProvider);
    final today = DateTime.now();

    try {
      await goalService.markAsDone(goal, today, 'user_id');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              goal.validationType == ValidationType.solo
                  ? 'Bravo ! Objectif validé.'
                  : 'Check-in envoyé à ton buddy.',
            ),
            backgroundColor: Colors.green,
          ),
        );

        // Force rebuild
        ref.invalidate(todayGoalsProvider);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleFailed(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer l\'échec'),
        content: Text(
          goal.hasPenalty && goal.penaltyAmount > 0
              ? '${goal.penaltyAmount.toStringAsFixed(0)}€ seront attribués à l\'association ${goal.associationLabel ?? 'choisie'}.'
              : 'Es-tu sûr de vouloir marquer cet objectif comme raté ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final goalService = ref.read(goalServiceProvider);
    final today = DateTime.now();

    try {
      await goalService.markAsFailed(goal, today);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Objectif marqué comme raté.'),
          ),
        );

        // Force rebuild
        ref.invalidate(todayGoalsProvider);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
