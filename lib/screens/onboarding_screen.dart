import 'package:flutter/material.dart';

import '../models/onboarding_payload.dart';
import '../models/sample_profile.dart';
import '../services/recommendation_orchestrator.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _incomeController = TextEditingController(text: '5200');
  final _expensesController = TextEditingController(text: '4050');
  final _goalController = TextEditingController(text: '9000');
  final _orchestrator = RecommendationOrchestrator();

  SpendingHabit _spendingHabit = SpendingHabit.diningOut;
  RiskPreference _riskPreference = RiskPreference.conservative;
  RecommendationResult? _result;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  @override
  void dispose() {
    _incomeController.dispose();
    _expensesController.dispose();
    _goalController.dispose();
    super.dispose();
  }

  void _loadSample(SampleProfile profile) {
    final payload = profile.payload;
    _incomeController.text = payload.monthlyIncome.toStringAsFixed(0);
    _expensesController.text = payload.monthlyExpenses.toStringAsFixed(0);
    _goalController.text = payload.savingsGoal.toStringAsFixed(0);
    setState(() {
      _spendingHabit = payload.spendingHabit;
      _riskPreference = payload.riskPreference;
    });
    _generate();
  }

  void _generate() {
    if (!(_formKey.currentState?.validate() ?? true)) {
      return;
    }

    final payload = OnboardingPayload(
      monthlyIncome: double.parse(_incomeController.text),
      monthlyExpenses: double.parse(_expensesController.text),
      savingsGoal: double.parse(_goalController.text),
      spendingHabit: _spendingHabit,
      riskPreference: _riskPreference,
    );

    setState(() {
      _result = _orchestrator.generate(payload);
    });
  }

  String? _validateMoney(String? value) {
    final amount = double.tryParse(value ?? '');
    if (amount == null || amount < 0) {
      return 'Enter a positive number';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Savings Onboarding')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _InputSection(
              formKey: _formKey,
              incomeController: _incomeController,
              expensesController: _expensesController,
              goalController: _goalController,
              spendingHabit: _spendingHabit,
              riskPreference: _riskPreference,
              validateMoney: _validateMoney,
              onHabitChanged: (value) =>
                  setState(() => _spendingHabit = value ?? _spendingHabit),
              onRiskChanged: (value) =>
                  setState(() => _riskPreference = value ?? _riskPreference),
              onGenerate: _generate,
              onLoadSample: _loadSample,
            ),
            const SizedBox(height: 16),
            if (_result case final result?) ...[
              _PayloadCard(result: result),
              const SizedBox(height: 16),
              _ComparisonSection(result: result),
            ],
          ],
        ),
      ),
    );
  }
}

class _InputSection extends StatelessWidget {
  const _InputSection({
    required this.formKey,
    required this.incomeController,
    required this.expensesController,
    required this.goalController,
    required this.spendingHabit,
    required this.riskPreference,
    required this.validateMoney,
    required this.onHabitChanged,
    required this.onRiskChanged,
    required this.onGenerate,
    required this.onLoadSample,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController incomeController;
  final TextEditingController expensesController;
  final TextEditingController goalController;
  final SpendingHabit spendingHabit;
  final RiskPreference riskPreference;
  final String? Function(String?) validateMoney;
  final ValueChanged<SpendingHabit?> onHabitChanged;
  final ValueChanged<RiskPreference?> onRiskChanged;
  final VoidCallback onGenerate;
  final ValueChanged<SampleProfile> onLoadSample;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Onboarding payload',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final profile in sampleProfiles)
                    OutlinedButton(
                      onPressed: () => onLoadSample(profile),
                      child: Text(profile.name),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _MoneyField(
                label: 'Monthly income',
                controller: incomeController,
                validator: validateMoney,
              ),
              _MoneyField(
                label: 'Monthly expenses',
                controller: expensesController,
                validator: validateMoney,
              ),
              _MoneyField(
                label: 'Savings goal',
                controller: goalController,
                validator: validateMoney,
              ),
              DropdownButtonFormField<SpendingHabit>(
                value: spendingHabit,
                decoration: const InputDecoration(labelText: 'Spending habit'),
                items: SpendingHabit.values
                    .map(
                      (habit) => DropdownMenuItem(
                        value: habit,
                        child: Text(habit.label),
                      ),
                    )
                    .toList(),
                onChanged: onHabitChanged,
              ),
              DropdownButtonFormField<RiskPreference>(
                value: riskPreference,
                decoration: const InputDecoration(labelText: 'Risk preference'),
                items: RiskPreference.values
                    .map(
                      (risk) => DropdownMenuItem(
                        value: risk,
                        child: Text(risk.label),
                      ),
                    )
                    .toList(),
                onChanged: onRiskChanged,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onGenerate,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Generate recommendation'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoneyField extends StatelessWidget {
  const _MoneyField({
    required this.label,
    required this.controller,
    required this.validator,
  });

  final String label;
  final TextEditingController controller;
  final String? Function(String?) validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label, prefixText: '\$'),
      validator: validator,
    );
  }
}

class _PayloadCard extends StatelessWidget {
  const _PayloadCard({required this.result});

  final RecommendationResult result;

  @override
  Widget build(BuildContext context) {
    final payload = result.payload.toStructuredPayload();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Structured payload',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            for (final entry in payload.entries)
              Text('${entry.key}: ${entry.value}'),
          ],
        ),
      ),
    );
  }
}

class _ComparisonSection extends StatelessWidget {
  const _ComparisonSection({required this.result});

  final RecommendationResult result;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 760;
        final children = [
          _GenericRecommendationCard(result: result),
          _ValidatedRecommendationCard(result: result),
        ];

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: children.first),
              const SizedBox(width: 12),
              Expanded(child: children.last),
            ],
          );
        }

        return Column(
          children: [children.first, const SizedBox(height: 12), children.last],
        );
      },
    );
  }
}

class _GenericRecommendationCard extends StatelessWidget {
  const _GenericRecommendationCard({required this.result});

  final RecommendationResult result;

  @override
  Widget build(BuildContext context) {
    final recommendation = result.genericRecommendation;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Generic AI output',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(recommendation.summary),
            const SizedBox(height: 8),
            for (final suggestion in recommendation.suggestions)
              _BulletText(suggestion),
          ],
        ),
      ),
    );
  }
}

class _ValidatedRecommendationCard extends StatelessWidget {
  const _ValidatedRecommendationCard({required this.result});

  final RecommendationResult result;

  @override
  Widget build(BuildContext context) {
    final recommendation = result.validatedRecommendation;
    final timeline = recommendation.estimatedMonthsToGoal == null
        ? 'Needs expense reduction first'
        : '${recommendation.estimatedMonthsToGoal} months';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Validated output',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(recommendation.summary),
            const SizedBox(height: 12),
            Text(
              'Savings rate: ${(recommendation.savingsRate * 100).clamp(0, 100).toStringAsFixed(1)}%',
            ),
            Text('Timeline: $timeline'),
            const SizedBox(height: 8),
            for (final action in recommendation.actionItems)
              _BulletText(action),
            const Divider(height: 24),
            for (final guardrail in recommendation.guardrails)
              _BulletText(guardrail),
          ],
        ),
      ),
    );
  }
}

class _BulletText extends StatelessWidget {
  const _BulletText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• '),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
