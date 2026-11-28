import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindspend/main.dart';

void main() {
  Future<void> tapButton(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> walkToPaywall(WidgetTester tester) async {
    await tapButton(tester, find.byKey(const Key('onboarding_start_btn')));
    await tapButton(tester, find.byKey(const Key('onboarding_step1_next')));
    expect(find.byKey(const Key('annual_leak_value')), findsOneWidget);
    await tapButton(tester, find.byKey(const Key('onboarding_step2_next')));
    await tapButton(tester, find.byKey(const Key('onboarding_step3_next')));
    await tapButton(tester, find.byKey(const Key('onboarding_park_vault_btn')));
    await tapButton(
      tester,
      find.byKey(const Key('onboarding_enable_push_btn')),
    );
    await tapButton(tester, find.byKey(const Key('onboarding_quick_sign_btn')));
  }

  testWidgets('full onboarding happy path claims Wave 1 60-day trial', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MindSpendApp.inMemory(initialUserNumber: 74));

    await walkToPaywall(tester);

    expect(find.textContaining('WAVE 1 • 26 SPOTS LEFT'), findsOneWidget);
    expect(find.textContaining('Claim 60 Days Free'), findsOneWidget);

    await tapButton(tester, find.byKey(const Key('paywall_claim_trial_btn')));

    // Lands in the 4-tab AppShell with 1 parked Vault item active
    expect(find.text("Today's Guardrail"), findsOneWidget);
    expect(find.text('Vault (1) →'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.textContaining('WAVE 1 FOUNDING MEMBER'), findsOneWidget);
  });

  testWidgets(
    'dismissing paywall opens Wave-Lock sheet and enters Free 3-Day Quest',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(MindSpendApp.inMemory(initialUserNumber: 74));

      await walkToPaywall(tester);

      await tapButton(tester, find.byKey(const Key('paywall_dismiss_btn')));
      expect(find.textContaining('60 Days Free — Zero Risk'), findsOneWidget);

      await tapButton(tester, find.text('Continue Free → Start 3-Day Quest'));

      expect(find.text("Today's Guardrail"), findsOneWidget);
      expect(find.textContaining('3-DAY "\$100 RESCUE" QUEST'), findsOneWidget);
      expect(find.text('33% Done'), findsOneWidget);
    },
  );
}
