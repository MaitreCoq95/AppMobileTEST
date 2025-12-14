import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mox2/domain/models/models.dart';
import 'package:mox2/features/goal/providers/create_goal_provider.dart';

class CreateGoalStep1Screen extends ConsumerStatefulWidget {
  const CreateGoalStep1Screen({super.key});

  @override
  ConsumerState<CreateGoalStep1Screen> createState() =>
      _CreateGoalStep1ScreenState();
}

class _CreateGoalStep1ScreenState extends ConsumerState<CreateGoalStep1Screen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  GoalFrequency _frequency = GoalFrequency.daily;
  final List<int> _selectedWeekDays = [];
  int _durationDays = 30;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvel objectif'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(
              'Étape 1/2',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Définis ton objectif',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 32),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Titre de l\'objectif',
                hintText: 'Ex: Faire du sport, Méditer, Apprendre...',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Le titre est obligatoire';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),
            Text(
              'Fréquence',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            SegmentedButton<GoalFrequency>(
              segments: const [
                ButtonSegment(
                  value: GoalFrequency.daily,
                  label: Text('Quotidien'),
                ),
                ButtonSegment(
                  value: GoalFrequency.weekly,
                  label: Text('Hebdo'),
                ),
              ],
              selected: {_frequency},
              onSelectionChanged: (Set<GoalFrequency> newSelection) {
                setState(() {
                  _frequency = newSelection.first;
                  _selectedWeekDays.clear();
                });
              },
            ),
            if (_frequency == GoalFrequency.weekly) ...[
              const SizedBox(height: 16),
              Text(
                'Jours de la semaine',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (int day = 1; day <= 7; day++)
                    FilterChip(
                      label: Text(_getDayName(day)),
                      selected: _selectedWeekDays.contains(day),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedWeekDays.add(day);
                          } else {
                            _selectedWeekDays.remove(day);
                          }
                        });
                      },
                    ),
                ],
              ),
            ],
            const SizedBox(height: 32),
            Text(
              'Durée',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _durationDays = 30;
                        _startDate = null;
                        _endDate = null;
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: _startDate == null
                          ? Theme.of(context).colorScheme.secondaryContainer
                          : null,
                    ),
                    child: const Text('30 jours'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      final dates = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (dates != null) {
                        setState(() {
                          _startDate = dates.start;
                          _endDate = dates.end;
                        });
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: _startDate != null
                          ? Theme.of(context).colorScheme.secondaryContainer
                          : null,
                    ),
                    child: const Text('Personnalisé'),
                  ),
                ),
              ],
            ),
            if (_startDate != null && _endDate != null) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Du ${_formatDate(_startDate!)} au ${_formatDate(_endDate!)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 48),
            FilledButton(
              onPressed: _handleNext,
              child: const Text('Suivant'),
            ),
          ],
        ),
      ),
    );
  }

  void _handleNext() {
    if (!_formKey.currentState!.validate()) return;

    if (_frequency == GoalFrequency.weekly && _selectedWeekDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sélectionne au moins un jour de la semaine'),
        ),
      );
      return;
    }

    final now = DateTime.now();
    final startDate = _startDate ?? now;
    final endDate = _endDate ??
        now.add(Duration(days: _durationDays));

    ref.read(createGoalProvider.notifier).updateStep1(
          title: _titleController.text,
          frequency: _frequency,
          weekDays: _frequency == GoalFrequency.weekly ? _selectedWeekDays : null,
          startDate: startDate,
          endDate: endDate,
        );

    Navigator.of(context).pushNamed('/create-goal-step2');
  }

  String _getDayName(int day) {
    const days = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    return days[day - 1];
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
