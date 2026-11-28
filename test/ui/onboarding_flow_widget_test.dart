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
    // Step 0 -> 1
    await tapButton(tester, find.byKey(const Key('onboarding_start_btn')));

    // Step 1 -> 2
    await tapButton(tester, find.byKey(const Key('onboarding_step1_next')));
    expect(find.byKey(const Key('annual_leak_value')), findsOneWidget);

    // Step 2 -> 3
    await tapButton(tester, find.byKey(const Key('onboarding_step2_next')));

    // Step 3 -> 4
    await tapButton(tester, find.byKey(const Key('onboarding_step3_next')));

    // Step 4 -> 5 (Park real temptation)
    await tapButton(tester, find.byKey(const Key('onboarding_park_vault_btn')));

    // Step 5 -> 6 (Deferred push priming)
    await tapButton(
      tester,
      find.byKey(const Key('onboarding_enable_push_btn')),
    );

    // Step 6 -> 7 (Commitment Pledge)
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

    expect(find.text('Wave 1 Pro'), findsOneWidget);
    expect(find.textContaining('COOLING-OFF VAULT (1 ACTIVE)'), findsOneWidget);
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

      expect(find.text('Free Core'), findsOneWidget);
      expect(
        find.textContaining('3-DAY "\$100 RESCUE" QUEST • 33% DONE'),
        findsOneWidget,
      );
    },
  );
}
