import 'package:flutter_test/flutter_test.dart';
import 'package:mindspend/main.dart';

void main() {
  testWidgets('MindSpendApp renders Milestone 1 Safe-to-Spend shell', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MindSpendApp());

    expect(find.text('MindSpend'), findsOneWidget);
    expect(find.textContaining('Daily Safe-to-Spend:'), findsOneWidget);
    expect(
      find.textContaining('Genesis Founders: 60 days free'),
      findsOneWidget,
    );
  });
}
