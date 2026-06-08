import 'package:flutter_test/flutter_test.dart';
import 'package:irasasales_flutter/main.dart';

void main() {
  testWidgets('App boots to login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const IrasaSalesApp());
    await tester.pumpAndSettle();

    // Verify the login screen loads with the app branding
    expect(find.text('IRASA SALES'), findsOneWidget);
  });
}
