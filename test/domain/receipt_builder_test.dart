import 'package:flutter_test/flutter_test.dart';
import 'package:mindspend/domain/models/budget_settings.dart';
import 'package:mindspend/domain/models/impulse_item.dart';
import 'package:mindspend/domain/models/transaction_item.dart';
import 'package:mindspend/domain/models/user_habit_state.dart';
import 'package:mindspend/domain/services/receipt_builder.dart';

void main() {
  group('ReceiptBuilder', () {
    const builder = ReceiptBuilder();

    test('generates archetype, totals, and shareable text with mindspend.app watermark', () {
      final now = DateTime(2026, 11, 22, 18, 0);
      final items = <ImpulseItem>[
        ImpulseItem(
          id: 'i1',
          title: 'Late-night Hoodie',
          priceCents: 8500,
          createdAt: DateTime(2026, 11, 18, 23, 30),
          trigger: EmotionalTrigger.lateNightScroll,
          status: VaultStatus.skippedAndSaved,
        ),
        ImpulseItem(
          id: 'i2',
          title: 'Desk Lamp',
          priceCents: 4500,
          createdAt: DateTime(2026, 11, 20, 23, 45),
          trigger: EmotionalTrigger.lateNightScroll,
          status: VaultStatus.skippedAndSaved,
        ),
      ];
      final settings = BudgetSettings.defaults().copyWith(
        dreamGoal: BudgetSettings.defaults().dreamGoal.copyWith(
          savedAmountCents: 13000,
        ),
      );
      const habit = UserHabitState(
        checkInStreakDays: 6,
        noSpendDaysTotal: 3,
        totalRescuedCents: 13000,
        totalItemsResisted: 2,
      );

      final receipt = builder.build(
        impulseItems: items,
        habitState: habit,
        settings: settings,
        now: now,
      );

      expect(receipt.itemsResistedCount, equals(2));
      expect(receipt.totalRescuedCents, equals(13000));
      expect(receipt.spendingArchetype, equals('Late-Night Scroll Ninja'));

      final text = receipt.toShareableText();
      expect(text, contains('MINDSPEND IMPULSE RECEIPT'));
      expect(text, contains(r'$130.00'));
      expect(text, contains('mindspend.app'));
    });
  });
}
