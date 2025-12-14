import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mox2/domain/models/models.dart';

class CreateGoalState {
  final String? title;
  final GoalFrequency? frequency;
  final List<int>? weekDays;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool hasStake;
  final double stakeAmount;
  final bool hasPenalty;
  final double penaltyAmount;
  final String? associationLabel;
  final ValidationType validationType;

  CreateGoalState({
    this.title,
    this.frequency,
    this.weekDays,
    this.startDate,
    this.endDate,
    this.hasStake = false,
    this.stakeAmount = 0,
    this.hasPenalty = false,
    this.penaltyAmount = 0,
    this.associationLabel,
    this.validationType = ValidationType.solo,
  });

  CreateGoalState copyWith({
    String? title,
    GoalFrequency? frequency,
    List<int>? weekDays,
    DateTime? startDate,
    DateTime? endDate,
    bool? hasStake,
    double? stakeAmount,
    bool? hasPenalty,
    double? penaltyAmount,
    String? associationLabel,
    ValidationType? validationType,
  }) {
    return CreateGoalState(
      title: title ?? this.title,
      frequency: frequency ?? this.frequency,
      weekDays: weekDays ?? this.weekDays,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      hasStake: hasStake ?? this.hasStake,
      stakeAmount: stakeAmount ?? this.stakeAmount,
      hasPenalty: hasPenalty ?? this.hasPenalty,
      penaltyAmount: penaltyAmount ?? this.penaltyAmount,
      associationLabel: associationLabel ?? this.associationLabel,
      validationType: validationType ?? this.validationType,
    );
  }
}

class CreateGoalNotifier extends StateNotifier<CreateGoalState> {
  CreateGoalNotifier() : super(CreateGoalState());

  void updateStep1({
    required String title,
    required GoalFrequency frequency,
    List<int>? weekDays,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    state = state.copyWith(
      title: title,
      frequency: frequency,
      weekDays: weekDays,
      startDate: startDate,
      endDate: endDate,
    );
  }

  void updateStep2({
    required bool hasStake,
    required double stakeAmount,
    required bool hasPenalty,
    required double penaltyAmount,
    String? associationLabel,
    required ValidationType validationType,
  }) {
    state = state.copyWith(
      hasStake: hasStake,
      stakeAmount: stakeAmount,
      hasPenalty: hasPenalty,
      penaltyAmount: penaltyAmount,
      associationLabel: associationLabel,
      validationType: validationType,
    );
  }

  void reset() {
    state = CreateGoalState();
  }
}

final createGoalProvider =
    StateNotifierProvider<CreateGoalNotifier, CreateGoalState>((ref) {
  return CreateGoalNotifier();
});
