import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:mox2/domain/models/models.dart';
import 'package:mox2/core/providers/repository_providers.dart';
import 'package:mox2/core/providers/service_providers.dart';

final pendingCheckInsProvider = Provider<List<CheckIn>>((ref) {
  final checkInRepo = ref.watch(checkInRepositoryProvider);
  return checkInRepo.getPendingCheckInsForBuddy();
});

class BuddyScreen extends ConsumerWidget {
  const BuddyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingCheckIns = ref.watch(pendingCheckInsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buddy Mode'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.people,
                        color: Theme.of(context).colorScheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Mode Buddy Local',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Ce mode te permet de valider les objectifs qui nécessitent un buddy. Dans ce MVP, le buddy est simulé localement.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Validations en attente',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          if (pendingCheckIns.isEmpty)
            _buildEmptyState(context)
          else
            ...pendingCheckIns.map((checkIn) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _buildPendingCheckInCard(context, ref, checkIn),
                )),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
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
              'Aucune validation en attente',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Les objectifs en mode Buddy apparaîtront ici',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingCheckInCard(
    BuildContext context,
    WidgetRef ref,
    CheckIn checkIn,
  ) {
    final goalRepo = ref.watch(goalRepositoryProvider);
    final goal = goalRepo.getGoal(checkIn.goalId);
    final dateFormatter = DateFormat('EEEE d MMMM', 'fr_FR');

    if (goal == null) return const SizedBox();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              goal.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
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
                  dateFormatter.format(checkIn.date),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
            if (checkIn.note != null) ...[
              const SizedBox(height: 8),
              Text(
                checkIn.note!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _handleApprove(context, ref, checkIn),
                    icon: const Icon(Icons.check),
                    label: const Text('Approuver'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _handleReject(context, ref, checkIn, goal),
                    icon: const Icon(Icons.close),
                    label: const Text('Refuser'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleApprove(
    BuildContext context,
    WidgetRef ref,
    CheckIn checkIn,
  ) async {
    final goalService = ref.read(goalServiceProvider);

    try {
      await goalService.buddyApprove(checkIn.id, 'buddy_id');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Check-in approuvé !'),
            backgroundColor: Colors.green,
          ),
        );

        ref.invalidate(pendingCheckInsProvider);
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

  Future<void> _handleReject(
    BuildContext context,
    WidgetRef ref,
    CheckIn checkIn,
    Goal goal,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Refuser le check-in'),
        content: Text(
          goal.hasPenalty && goal.penaltyAmount > 0
              ? 'En refusant, ${goal.penaltyAmount.toStringAsFixed(0)}€ seront déduits et attribués à l\'association ${goal.associationLabel ?? 'choisie'}.'
              : 'Es-tu sûr de vouloir refuser ce check-in ?',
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
            child: const Text('Refuser'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final goalService = ref.read(goalServiceProvider);

    try {
      await goalService.buddyReject(checkIn.id, 'buddy_id');

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Check-in refusé.'),
          ),
        );

        ref.invalidate(pendingCheckInsProvider);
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
