import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App renders DemoPage', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Demo'), findsOneWidget);
  });
}
