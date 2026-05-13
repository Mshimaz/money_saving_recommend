# AI-Assisted Savings Recommendation Prototype

A minimal Flutter prototype that demonstrates how structured input payloads and backend-style validation can make AI-generated financial recommendations more specific, consistent, and actionable.

## What It Shows

- A simple onboarding form for income, expenses, savings goal, spending habit, and risk preference.
- Conversion of raw form values into a structured `OnboardingPayload`.
- A mock AI service that intentionally returns generic financial guidance.
- A validation/post-processing layer that calculates savings rate, estimates goal timeline, adds actionable recommendations, and adapts output to spending habits.
- Side-by-side comparison of generic AI output and validated/improved output.
- Two sample profiles with similar financial data that produce similar-but-not-identical recommendations.

## Project Structure

```text
lib/
  main.dart
  models/
    onboarding_payload.dart
    recommendation.dart
    sample_profile.dart
  screens/
    onboarding_screen.dart
  services/
    mock_ai_recommendation_service.dart
    recommendation_orchestrator.dart
    recommendation_validation_service.dart
```

## Setup

```bash
flutter pub get
flutter run
```

To run checks:

```bash
flutter analyze
flutter test
```

## AI Tools Used

This prototype was generated with Codex as an AI coding assistant. No real OpenAI, Firebase, or third-party AI service is integrated into the app.

## AI Generated vs Manually Reviewed

AI generated:

- Flutter scaffold adaptation
- UI wiring for the onboarding screen
- Model and service layer code
- Mock recommendation and validation logic
- README and widget tests

Manually reviewed:

- Architecture separation between UI, models, services, validation, and orchestration
- Validation calculations for savings rate and goal timeline
- Sample profiles and habit-specific recommendation differences
- Test and analyzer results

## Production Tradeoffs

This is intentionally not production-grade financial advice. In a real product:

- Validation should run on a trusted backend, not only in the client.
- User inputs need stronger schema validation, bounds checking, and abuse protection.
- Recommendations should include source attribution, confidence, and explainability.
- Financial advice may require compliance review, disclaimers, jurisdiction-specific rules, and audit logs.
- Sensitive financial data should be encrypted, access-controlled, minimized, and never sent to an AI provider without explicit consent and data-handling controls.
- AI output should be treated as untrusted text and passed through deterministic policy, safety, and quality checks before display.
