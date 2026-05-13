class AiRecommendation {
  const AiRecommendation({required this.summary, required this.suggestions});

  final String summary;
  final List<String> suggestions;
}

class ValidatedRecommendation {
  const ValidatedRecommendation({
    required this.summary,
    required this.savingsRate,
    required this.estimatedMonthsToGoal,
    required this.actionItems,
    required this.guardrails,
  });

  final String summary;
  final double savingsRate;
  final int? estimatedMonthsToGoal;
  final List<String> actionItems;
  final List<String> guardrails;
}
