import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:student_behavior_app/main.dart';
import 'package:student_behavior_app/screens/splash_screen.dart';

void main() {
  testWidgets('App should render SplashScreen on startup', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: StudentBehaviorApp(),
      ),
    );

    // The app should start with the SplashScreen
    expect(find.byType(SplashScreen), findsOneWidget);
    
    // Check if the logo image or specific text might be present (depends on splash screen implementation)
    // We expect the app name 'EduConduct' to be present somewhere or at least the MaterialApp to be built.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
