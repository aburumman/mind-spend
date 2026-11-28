import 'package:flutter_test/flutter_test.dart';
import 'package:mindspend/main.dart';

void main() {
  testWidgets(
    'MindSpendApp renders Safe-to-Spend shell and switches themes live',
    (WidgetTester tester) async {
      await tester.pumpWidget(MindSpendApp.inMemory(skipOnboarding: true));

      expect(find.text('MindSpend'), findsOneWidget);
      expect(find.textContaining('DAILY SAFE-TO-SPEND'), findsOneWidget);
      expect(
        find.textContaining('Theme Studio (Emerald Mint)'),
        findsOneWidget,
      );

      await tester.tap(find.text('🥐 Warm Oatmeal'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Theme Studio (Warm Oatmeal)'),
        findsOneWidget,
      );

      await tester.tap(find.text('⚡ Neon Cyber'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Theme Studio (Neon Cyber)'), findsOneWidget);
    },
  );
}
