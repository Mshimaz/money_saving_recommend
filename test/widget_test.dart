import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:savings_onboarding/main.dart';
import 'package:savings_onboarding/models/sample_profile.dart';
import 'package:savings_onboarding/services/recommendation_orchestrator.dart';

void main() {
  setUp(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.physicalSize = const Size(
      1200,
      1600,
    );
    binding.platformDispatcher.views.first.devicePixelRatio = 1;
  });

  tearDown(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.resetPhysicalSize();
    binding.platformDispatcher.views.first.resetDevicePixelRatio();
  });

  testWidgets('shows generic and validated recommendations', (tester) async {
    await tester.pumpWidget(const SavingsPrototypeApp());

    expect(find.text('AI Savings Onboarding'), findsOneWidget);
    expect(find.text('Generic AI output'), findsOneWidget);
    expect(find.text('Validated output'), findsOneWidget);
    expect(find.textContaining('Savings rate:'), findsOneWidget);
    expect(find.textContaining('Timeline:'), findsOneWidget);
  });

  test('sample profiles produce distinct validated advice', () {
    final orchestrator = RecommendationOrchestrator();
    final first = orchestrator.generate(sampleProfiles.first.payload);
    final second = orchestrator.generate(sampleProfiles.last.payload);

    expect(
      first.genericRecommendation.summary,
      equals(second.genericRecommendation.summary),
    );
    expect(
      first.validatedRecommendation.summary,
      isNot(equals(second.validatedRecommendation.summary)),
    );
    expect(
      second.validatedRecommendation.actionItems.first,
      contains('subscriptions'),
    );
  });
}
