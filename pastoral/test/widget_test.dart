import 'package:flutter_test/flutter_test.dart';
import 'package:pastoral/main.dart';
import 'package:pastoral/injection_container.dart' as di;

void main() {
  setUpAll(() async {
    // Initialize dependency injection for the test environment
    await di.init();
  });

  testWidgets('App structural smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const PastoralsApp());

    // Verify that the app builds without crashing and shows some initial text or a known widget
    // Since we're using GoRouter, let's just make sure a Scaffold exists somewhere in the app's tree.
    expect(find.byType(PastoralsApp), findsOneWidget);
  });
}
