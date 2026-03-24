// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:campus_event_app/main.dart';

void main() {
  testWidgets('renders campus events dashboard', (WidgetTester tester) async {
    await tester.pumpWidget(const CampusEventsApp());
    await tester.pumpAndSettle();

    expect(find.text('Campus Event'), findsOneWidget);
    expect(find.text('Upcoming campus events'), findsOneWidget);
    expect(find.text('Firebase demo mode'), findsOneWidget);
  });
}
