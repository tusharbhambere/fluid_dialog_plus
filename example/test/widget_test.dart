import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('App renders DemoPage', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Demo'), findsOneWidget);
  });

  testWidgets('Wizard returns a result via close', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Open wizard (showFluidDialog)'));
    await tester.pumpAndSettle();
    expect(find.text('Step 1: Pick a color'), findsOneWidget);

    await tester.tap(find.text('Blue'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2: Confirm'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Done'));
    await tester.pumpAndSettle();
    expect(find.text('You picked: Blue'), findsOneWidget);
  });

  testWidgets('Menu dialog navigates with push and pop', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Format'));
    await tester.pumpAndSettle();
    expect(find.text('Justify text'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
  });
}
