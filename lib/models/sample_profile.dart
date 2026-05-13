import 'onboarding_payload.dart';

class SampleProfile {
  const SampleProfile({required this.name, required this.payload});

  final String name;
  final OnboardingPayload payload;
}

const sampleProfiles = [
  SampleProfile(
    name: 'Profile A: Dining-heavy saver',
    payload: OnboardingPayload(
      monthlyIncome: 5200,
      monthlyExpenses: 4050,
      savingsGoal: 9000,
      spendingHabit: SpendingHabit.diningOut,
      riskPreference: RiskPreference.conservative,
    ),
  ),
  SampleProfile(
    name: 'Profile B: Subscription-heavy saver',
    payload: OnboardingPayload(
      monthlyIncome: 5150,
      monthlyExpenses: 3975,
      savingsGoal: 9000,
      spendingHabit: SpendingHabit.subscriptions,
      riskPreference: RiskPreference.balanced,
    ),
  ),
];
