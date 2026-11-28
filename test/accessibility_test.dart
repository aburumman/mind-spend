import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindspend/main.dart';
import 'package:mindspend/ui/core/theme/app_theme.dart';

void main() {
  for (final themeId in AppThemeId.values) {
    testWidgets('AppShell meets Flutter a11y guidelines in ${themeId.name}', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final handle = tester.ensureSemantics();
      try {
        final app = MindSpendApp.inMemory(skipOnboarding: true);
        await app.themeController.selectTheme(themeId);
        await tester.pumpWidget(app);
        await tester.pumpAndSettle();

        for (final tab in const <String>[
          'Today',
          'Vault',
          'Insights',
          'Settings',
        ]) {
          await tester.tap(find.text(tab));
          await tester.pumpAndSettle();

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
      } finally {
        handle.dispose();
      }
    });
  }

  testWidgets('Onboarding welcome meets Flutter a11y guidelines', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(MindSpendApp.inMemory(initialUserNumber: 74));
      await tester.pumpAndSettle();

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    } finally {
      handle.dispose();
    }
  });
}
