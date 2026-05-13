import 'dart:math';

import '../models/onboarding_payload.dart';
import '../models/recommendation.dart';

class RecommendationValidationService {
  ValidatedRecommendation validate({
    required OnboardingPayload payload,
    required AiRecommendation aiRecommendation,
  }) {
    final surplus = payload.monthlySurplus;
    final savingsRate =
        (payload.monthlyIncome <= 0 ? 0 : surplus / payload.monthlyIncome)
            .toDouble();
    final improvedMonthlySavings = max(surplus, 0) + _habitSavings(payload);
    final monthsToGoal = improvedMonthlySavings <= 0
        ? null
        : (payload.savingsGoal / improvedMonthlySavings).ceil();

    return ValidatedRecommendation(
      summary: _buildSummary(payload, savingsRate, monthsToGoal),
      savingsRate: savingsRate,
      estimatedMonthsToGoal: monthsToGoal,
      actionItems: [
        _habitRecommendation(payload),
        _riskRecommendation(payload),
        _goalRecommendation(payload, improvedMonthlySavings),
      ],
      guardrails: _guardrails(payload),
    );
  }

  double _habitSavings(OnboardingPayload payload) {
    return switch (payload.spendingHabit) {
      SpendingHabit.diningOut => 180,
      SpendingHabit.shopping => 150,
      SpendingHabit.subscriptions => 95,
      SpendingHabit.travel => 220,
      SpendingHabit.mixed => 125,
    };
  }

  String _buildSummary(
    OnboardingPayload payload,
    double savingsRate,
    int? monthsToGoal,
  ) {
    final percent = (savingsRate * 100).clamp(0, 100).toStringAsFixed(1);
    final timeline = monthsToGoal == null
        ? 'no reliable timeline until expenses are below income'
        : 'about $monthsToGoal months';
    return 'Current savings rate is $percent%. With habit-specific changes, '
        'the ${_money(payload.savingsGoal)} goal is estimated at $timeline.';
  }

  String _habitRecommendation(OnboardingPayload payload) {
    return switch (payload.spendingHabit) {
      SpendingHabit.diningOut =>
        'Cap dining out with a weekly limit and redirect ${_money(180)} per month to the goal.',
      SpendingHabit.shopping =>
        'Use a 48-hour pause on non-essential shopping and move ${_money(150)} per month to savings.',
      SpendingHabit.subscriptions =>
        'Cancel or downgrade unused subscriptions and route ${_money(95)} per month to the goal.',
      SpendingHabit.travel =>
        'Create a travel sinking fund and reduce discretionary trips by ${_money(220)} per month.',
      SpendingHabit.mixed =>
        'Pick the two easiest discretionary categories and free up ${_money(125)} per month.',
    };
  }

  String _riskRecommendation(OnboardingPayload payload) {
    return switch (payload.riskPreference) {
      RiskPreference.conservative =>
        'Keep goal money in cash-like savings because the timeline is short and risk tolerance is low.',
      RiskPreference.balanced =>
        'Keep near-term goal money stable, then invest only surplus beyond the goal buffer.',
      RiskPreference.growth =>
        'Separate the goal fund from growth investments so market swings do not delay the target.',
    };
  }

  String _goalRecommendation(
    OnboardingPayload payload,
    double improvedMonthlySavings,
  ) {
    if (improvedMonthlySavings <= 0) {
      return 'First close the monthly deficit of ${_money(payload.monthlyExpenses - payload.monthlyIncome)} before funding the goal.';
    }
    return 'Automate ${_money(improvedMonthlySavings)} monthly after payday to make the plan measurable.';
  }

  List<String> _guardrails(OnboardingPayload payload) {
    final guardrails = <String>[];
    if (payload.monthlyIncome <= 0) {
      guardrails.add(
        'Income must be greater than zero before recommending a savings rate.',
      );
    }
    if (payload.monthlyExpenses >= payload.monthlyIncome) {
      guardrails.add(
        'Expenses are at or above income, so reduce fixed costs before increasing savings.',
      );
    }
    guardrails.add(
      'This is educational guidance only, not regulated financial advice.',
    );
    return guardrails;
  }

  String _money(double value) => '\$${value.round()}';
}
