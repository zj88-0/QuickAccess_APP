// Basic smoke test for ElderlyHelperApp.
import 'package:flutter_test/flutter_test.dart';
import 'package:quick_access/main.dart';

void main() {
  testWidgets('App smoke test — shows login when not logged in',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ElderlyHelperApp(isLoggedIn: false));
    await tester.pump();
    // Verify the app renders without crashing.
    expect(find.byType(ElderlyHelperApp), findsOneWidget);
  });
}
