import '../models/onboarding_payload.dart';
import '../models/recommendation.dart';
import 'mock_ai_recommendation_service.dart';
import 'recommendation_validation_service.dart';

class RecommendationResult {
  const RecommendationResult({
    required this.payload,
    required this.genericRecommendation,
    required this.validatedRecommendation,
  });

  final OnboardingPayload payload;
  final AiRecommendation genericRecommendation;
  final ValidatedRecommendation validatedRecommendation;
}

class RecommendationOrchestrator {
  RecommendationOrchestrator({
    MockAiRecommendationService? aiService,
    RecommendationValidationService? validationService,
  }) : _aiService = aiService ?? MockAiRecommendationService(),
       _validationService =
           validationService ?? RecommendationValidationService();

  final MockAiRecommendationService _aiService;
  final RecommendationValidationService _validationService;

  RecommendationResult generate(OnboardingPayload payload) {
    final aiRecommendation = _aiService.generate(payload);
    final validatedRecommendation = _validationService.validate(
      payload: payload,
      aiRecommendation: aiRecommendation,
    );

    return RecommendationResult(
      payload: payload,
      genericRecommendation: aiRecommendation,
      validatedRecommendation: validatedRecommendation,
    );
  }
}
