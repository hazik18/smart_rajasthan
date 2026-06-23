import 'package:flutter_test/flutter_test.dart';
import 'package:smart_rajasthan/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartApp());
    expect(find.byType(SmartApp), findsOneWidget);
  });
}
