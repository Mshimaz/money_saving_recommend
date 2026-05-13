import 'package:flutter/material.dart';

import 'screens/onboarding_screen.dart';

void main() {
  runApp(const SavingsPrototypeApp());
}

class SavingsPrototypeApp extends StatelessWidget {
  const SavingsPrototypeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Savings Recommendation Prototype',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1F7A6D)),
        useMaterial3: true,
      ),
      home: const OnboardingScreen(),
    );
  }
}
