// test/widget_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:geotech_quiz/main.dart';

void main() {
  testWidgets('App should load welcome screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SuperQuizApp());

    // Verify that "SUPER QUIZ" is present
    expect(find.text('SUPER'), findsOneWidget);
    expect(find.text('QUIZ'), findsOneWidget);
  });
}
