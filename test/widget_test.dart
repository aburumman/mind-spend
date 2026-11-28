import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindspend/main.dart';

void main() {
  testWidgets('MindSpendApp renders 4-tab shell and switches themes live', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MindSpendApp.inMemory(skipOnboarding: true));

    expect(find.text("Today's Guardrail"), findsOneWidget);
    expect(find.textContaining('DAILY SAFE-TO-SPEND'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Theme Studio (Emerald Mint)'), findsOneWidget);

    await tester.tap(find.text('🥐 Warm Oatmeal'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Theme Studio (Warm Oatmeal)'), findsOneWidget);

    await tester.tap(find.text('⚡ Neon Cyber'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Theme Studio (Neon Cyber)'), findsOneWidget);
  });
}
