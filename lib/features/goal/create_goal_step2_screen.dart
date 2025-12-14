import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mox2/domain/models/models.dart';
import 'package:mox2/features/goal/providers/create_goal_provider.dart';
import 'package:mox2/core/providers/service_providers.dart';

class CreateGoalStep2Screen extends ConsumerStatefulWidget {
  const CreateGoalStep2Screen({super.key});

  @override
  ConsumerState<CreateGoalStep2Screen> createState() =>
      _CreateGoalStep2ScreenState();
}

class _CreateGoalStep2ScreenState extends ConsumerState<CreateGoalStep2Screen> {
  bool _hasStake = false;
  final _stakeController = TextEditingController(text: '50');
  bool _hasPenalty = false;
  final _penaltyController = TextEditingController(text: '5');
  String? _associationLabel;
  ValidationType _validationType = ValidationType.solo;
  bool _isCreating = false;

  @override
  void dispose() {
    _stakeController.dispose();
    _penaltyController.dispose();
    super.dispose();
  }

  bool get _needsAssociation => _hasStake || _hasPenalty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvel objectif'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Étape 2/2',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Enjeu & Validation',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 32),
          _buildStakeCard(),
          const SizedBox(height: 16),
          _buildPenaltyCard(),
          if (_needsAssociation) ...[
            const SizedBox(height: 16),
            _buildAssociationCard(),
          ],
          const SizedBox(height: 32),
          _buildValidationCard(),
          const SizedBox(height: 48),
          FilledButton(
            onPressed: _isCreating ? null : _handleCreate,
            child: _isCreating
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Créer l\'objectif'),
          ),
        ],
      ),
    );
  }

  Widget _buildStakeCard() {
    return Card(
      color: _hasStake
          ? Theme.of(context).colorScheme.primaryContainer
          : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Stake initial',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                Switch(
                  value: _hasStake,
                  onChanged: (value) {
                    setState(() {
                      _hasStake = value;
                    });
                  },
                ),
              ],
            ),
            if (_hasStake) ...[
              const SizedBox(height: 16),
              Text(
                'Montant mis en jeu au départ',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _stakeController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Montant (€)',
                  prefixText: '€ ',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPenaltyCard() {
    return Card(
      color: _hasPenalty
          ? Theme.of(context).colorScheme.errorContainer
          : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Pénalité par échec',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                Switch(
                  value: _hasPenalty,
                  onChanged: (value) {
                    setState(() {
                      _hasPenalty = value;
                    });
                  },
                ),
              ],
            ),
            if (_hasPenalty) ...[
              const SizedBox(height: 16),
              Text(
                'Montant déduit à chaque jour raté',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _penaltyController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  labelText: 'Montant (€)',
                  prefixText: '€ ',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAssociationCard() {
    return Card(
      color: Theme.of(context).colorScheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.favorite),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Sens de la perte',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'En cas d\'échec, l\'argent est attribué à une association de ton choix.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('Enfance / Santé'),
                  selected: _associationLabel == 'Enfance / Santé',
                  onSelected: (selected) {
                    setState(() {
                      _associationLabel =
                          selected ? 'Enfance / Santé' : null;
                    });
                  },
                ),
                ChoiceChip(
                  label: const Text('Environnement'),
                  selected: _associationLabel == 'Environnement',
                  onSelected: (selected) {
                    setState(() {
                      _associationLabel = selected ? 'Environnement' : null;
                    });
                  },
                ),
                ChoiceChip(
                  label: const Text('Solidarité'),
                  selected: _associationLabel == 'Solidarité',
                  onSelected: (selected) {
                    setState(() {
                      _associationLabel = selected ? 'Solidarité' : null;
                    });
                  },
                ),
                ChoiceChip(
                  label: const Text('Choisir plus tard'),
                  selected: _associationLabel == 'Choisir plus tard',
                  onSelected: (selected) {
                    setState(() {
                      _associationLabel =
                          selected ? 'Choisir plus tard' : null;
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildValidationCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mode de validation',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            SegmentedButton<ValidationType>(
              segments: const [
                ButtonSegment(
                  value: ValidationType.solo,
                  label: Text('Solo'),
                  icon: Icon(Icons.person),
                ),
                ButtonSegment(
                  value: ValidationType.buddy,
                  label: Text('Buddy'),
                  icon: Icon(Icons.people),
                ),
              ],
              selected: {_validationType},
              onSelectionChanged: (Set<ValidationType> newSelection) {
                setState(() {
                  _validationType = newSelection.first;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleCreate() async {
    if (_needsAssociation && _associationLabel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Choisis une association pour donner du sens à la perte'),
        ),
      );
      return;
    }

    setState(() {
      _isCreating = true;
    });

    try {
      final state = ref.read(createGoalProvider);
      final goalService = ref.read(goalServiceProvider);

      final stakeAmount = _hasStake
          ? double.tryParse(_stakeController.text) ?? 0
          : 0;
      final penaltyAmount = _hasPenalty
          ? double.tryParse(_penaltyController.text) ?? 0
          : 0;

      await goalService.createGoal(
        title: state.title!,
        frequency: state.frequency!,
        weekDays: state.weekDays,
        startDate: state.startDate!,
        endDate: state.endDate!,
        hasStake: _hasStake,
        stakeAmount: stakeAmount,
        hasPenalty: _hasPenalty,
        penaltyAmount: penaltyAmount,
        associationLabel: _associationLabel,
        validationType: _validationType,
      );

      ref.read(createGoalProvider.notifier).reset();

      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/home',
          (route) => false,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Objectif créé avec succès !'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCreating = false;
        });
      }
    }
  }
}
