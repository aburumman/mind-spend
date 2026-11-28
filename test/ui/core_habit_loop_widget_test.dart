import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindspend/main.dart';

void main() {
  Future<void> tapSafe(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'core habit loop: quick-log, wind-down, vault park/buddy/skip, receipt & settings',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(MindSpendApp.inMemory(skipOnboarding: true));

      // 1. Dashboard: initial Safe-to-Spend is $50.00; tap +$5 Coffee -> $45.00
      expect(find.byKey(const Key('dashboard_safe_to_spend')), findsOneWidget);
      expect(find.text(r'$50.00'), findsOneWidget);

      await tapSafe(tester, find.byKey(const Key('chip_coffee_5')));
      expect(find.text(r'$45.00'), findsOneWidget);

      // Evening Wind-Down Check-In increments forgiving streak to 1d
      await tapSafe(tester, find.byKey(const Key('winddown_nospend_btn')));
      expect(find.text('🔥 1d'), findsOneWidget);

      // 2. Navigate to Vault tab -> park a $95 temptation
      await tester.tap(find.text('Vault'));
      await tester.pumpAndSettle();

      await tapSafe(tester, find.byKey(const Key('vault_add_btn')));
      await tester.enterText(
        find.byKey(const Key('vault_park_title')),
        'Retro Console',
      );
      await tester.enterText(find.byKey(const Key('vault_park_price')), '95');
      await tapSafe(tester, find.byKey(const Key('vault_park_submit')));

      expect(find.text('Retro Console'), findsOneWidget);

      // Simulate Vault Buddy vote
      await tapSafe(tester, find.text('🔥 Talk Me Out'));
      expect(find.text('🔥 Buddy voted: Talk You Out of It!'), findsOneWidget);

      // Resolve with Skip & Save -> $95.00 Rescued!
      await tapSafe(tester, find.text('🎉 Skip & Save'));
      expect(find.text(r'$95.00 Rescued'), findsOneWidget);

      // 3. Insights tab -> Sunday Impulse Rescue Receipt shows $95.00
      await tester.tap(find.text('Insights'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('sunday_receipt_card')), findsOneWidget);
      expect(find.text(r'$95.00'), findsOneWidget);

      // 4. Settings tab -> switch Theme Studio + enable Weekend Buffer
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();

      await tapSafe(tester, find.text('🥐 Warm Oatmeal'));
      expect(
        find.textContaining('Theme Studio (Warm Oatmeal)'),
        findsOneWidget,
      );

      await tapSafe(
        tester,
        find.byKey(const Key('settings_weekend_buffer_switch')),
      );
      await tapSafe(
        tester,
        find.byKey(const Key('settings_upgrade_wave1_btn')),
      );
      expect(find.textContaining('WAVE 1 FOUNDING MEMBER'), findsOneWidget);
    },
  );
}
