import 'package:flutter_test/flutter_test.dart';
import 'package:mindspend/domain/models/budget_settings.dart';
import 'package:mindspend/domain/models/impulse_item.dart';
import 'package:mindspend/domain/models/transaction_item.dart';
import 'package:mindspend/domain/models/user_habit_state.dart';

void main() {
  group('Domain model JSON serialization', () {
    test('BudgetSettings and DreamGoal round-trip cleanly', () {
      final original = BudgetSettings.defaults().copyWith(
        dailyTargetCents: 6500,
        weekendBufferEnabled: true,
        dreamGoal: const DreamGoal(
          id: 'safety_net',
          title: '6-Month Safety Net',
          emoji: '🛡️',
          targetAmountCents: 500000,
          savedAmountCents: 125000,
        ),
      );

      final decoded = BudgetSettings.fromJson(original.toJson());
      expect(decoded, equals(original));
      expect(decoded.dreamGoal.progress, closeTo(0.25, 0.0001));
      expect(decoded.dreamGoal.remainingCents, equals(375000));
    });

    test('TransactionItem round-trips cleanly', () {
      final tx = TransactionItem(
        id: 'tx_99',
        title: 'Late-night DoorDash',
        amountCents: 2850,
        intent: SpendIntent.want,
        trigger: EmotionalTrigger.stress,
        source: CaptureSource.widget,
        isSplurgePassCovered: true,
        timestamp: DateTime(2026, 11, 20, 23, 15),
      );

      expect(TransactionItem.fromJson(tx.toJson()), equals(tx));
    });

    test('ImpulseItem round-trips cleanly and evaluates cooldown expiry', () {
      final created = DateTime(2026, 11, 20, 22, 0);
      final item = ImpulseItem(
        id: 'imp_1',
        title: 'Mechanical Keyboard',
        priceCents: 14900,
        createdAt: created,
        cooldownHours: 48,
        sharedWithBuddy: true,
        buddyVote: BuddyVote.talkOutOfIt,
        sourceUrl: 'https://example.com/kb',
      );

      final decoded = ImpulseItem.fromJson(item.toJson());
      expect(decoded, equals(item));
      expect(
        decoded.isReadyToResolve(created.add(const Duration(hours: 24))),
        isFalse,
      );
      expect(
        decoded.isReadyToResolve(created.add(const Duration(hours: 48))),
        isTrue,
      );
      expect(
        decoded.remainingAt(created.add(const Duration(hours: 12))),
        equals(const Duration(hours: 36)),
      );
    });

    test('UserHabitState round-trips cleanly', () {
      final habit = UserHabitState(
        checkInStreakDays: 12,
        longestCheckInStreak: 15,
        lastCheckInDate: DateTime(2026, 11, 27),
        noSpendDaysTotal: 7,
        splurgePassesUsedThisMonth: 1,
        splurgePassMonthKey: '2026-11',
        totalRescuedCents: 31200,
        totalItemsResisted: 5,
        freshSlateCount: 1,
        questVaultParked: true,
        questCheckInDone: true,
        questWidgetOrBuddyDone: false,
      );

      expect(UserHabitState.fromJson(habit.toJson()), equals(habit));
    });
  });
}
