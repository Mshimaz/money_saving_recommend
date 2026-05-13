enum SpendingHabit {
  diningOut('Dining out'),
  shopping('Shopping'),
  subscriptions('Subscriptions'),
  travel('Travel'),
  mixed('Mixed spending');

  const SpendingHabit(this.label);

  final String label;
}

enum RiskPreference {
  conservative('Conservative'),
  balanced('Balanced'),
  growth('Growth');

  const RiskPreference(this.label);

  final String label;
}

class OnboardingPayload {
  const OnboardingPayload({
    required this.monthlyIncome,
    required this.monthlyExpenses,
    required this.savingsGoal,
    required this.spendingHabit,
    required this.riskPreference,
  });

  final double monthlyIncome;
  final double monthlyExpenses;
  final double savingsGoal;
  final SpendingHabit spendingHabit;
  final RiskPreference riskPreference;

  double get monthlySurplus => monthlyIncome - monthlyExpenses;

  Map<String, Object> toStructuredPayload() {
    return {
      'monthlyIncome': monthlyIncome,
      'monthlyExpenses': monthlyExpenses,
      'savingsGoal': savingsGoal,
      'spendingHabit': spendingHabit.name,
      'riskPreference': riskPreference.name,
      'monthlySurplus': monthlySurplus,
    };
  }
}
