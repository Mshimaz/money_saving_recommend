import '../models/onboarding_payload.dart';
import '../models/recommendation.dart';

class MockAiRecommendationService {
  AiRecommendation generate(OnboardingPayload payload) {
    return const AiRecommendation(
      summary: 'You can improve your savings by spending less and saving more.',
      suggestions: [
        'Create a monthly budget.',
        'Reduce unnecessary spending.',
        'Put extra money into savings.',
      ],
    );
  }
}
