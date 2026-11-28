import 'package:flutter_test/flutter_test.dart';
import 'package:mindspend/domain/models/budget_settings.dart';
import 'package:mindspend/domain/models/transaction_item.dart';
import 'package:mindspend/domain/services/budget_engine.dart';

void main() {
  group('BudgetEngine', () {
    const engine = BudgetEngine();

    test(
      'computes flat daily Safe-to-Spend when no prior overspend exists',
      () {
        final settings = BudgetSettings.defaults(); // $50.00/day
        final today = DateTime(2026, 11, 1, 14, 0);
        final transactions = <TransactionItem>[
          TransactionItem(
            id: 'tx_1',
            title: 'Coffee',
            amountCents: 550,
            intent: SpendIntent.want,
            timestamp: DateTime(2026, 11, 1, 9, 0),
          ),
          TransactionItem(
            id: 'tx_2',
            title: 'Lunch',
            amountCents: 1450,
            intent: SpendIntent.need,
            timestamp: DateTime(2026, 11, 1, 12, 30),
          ),
        ];

        final snapshot = engine.evaluate(
          settings: settings,
          transactions: transactions,
          now: today,
        );

        expect(snapshot.baseAllowanceCents, equals(5000));
        expect(snapshot.carryoverAdjustmentCents, equals(0));
        expect(snapshot.effectiveAllowanceCents, equals(5000));
        expect(snapshot.spentTodayCents, equals(2000));
        expect(snapshot.remainingTodayCents, equals(3000));
        expect(snapshot.isOverBudgetToday, isFalse);
        expect(snapshot.tomorrowSmoothingImpactCents, equals(0));
        expect(snapshot.monthNeedCents, equals(1450));
        expect(snapshot.monthWantCents, equals(550));
      },
    );

    test('auto-smooths prior overspend gently across smoothingWindowDays', () {
      // $50/day target, 10-day smoothing window.
      // Day 1 (Nov 1): spent $70 ($20 over).
      // Day 2 (Nov 2): 29 days left -> smoothed across min(29, 10) = 10 days
      // -> -$2.00/day (-200 cents), so Day 2 allowance is $48.00 (4800 cents).
      final settings = BudgetSettings.defaults();
      final transactions = <TransactionItem>[
        TransactionItem(
          id: 'tx_day1',
          title: 'Dinner + Drinks',
          amountCents: 7000,
          intent: SpendIntent.want,
          timestamp: DateTime(2026, 11, 1, 20, 0),
        ),
      ];

      final snapshot = engine.evaluate(
        settings: settings,
        transactions: transactions,
        now: DateTime(2026, 11, 2, 10, 0),
      );

      expect(snapshot.carryoverAdjustmentCents, equals(-200));
      expect(snapshot.effectiveAllowanceCents, equals(4800));
      expect(snapshot.remainingTodayCents, equals(4800));
    });

    test('caps smoothing divisor to remaining days near end of month', () {
      // Nov has 30 days. On Nov 29, only 2 days remain (Nov 29 & Nov 30).
      // Prior 28 days allowance = 28 * $50 = $1,400.
      // Prior spend = $1,420 ($20 overspend) -> amortized over 2 days = -$10/day.
      final settings = BudgetSettings.defaults();
      final transactions = <TransactionItem>[
        TransactionItem(
          id: 'tx_bulk',
          title: 'Prior Month-to-Date Spend',
          amountCents: 142000,
          intent: SpendIntent.want,
          timestamp: DateTime(2026, 11, 20, 12, 0),
        ),
      ];

      final snapshot = engine.evaluate(
        settings: settings,
        transactions: transactions,
        now: DateTime(2026, 11, 29, 9, 0),
      );

      expect(snapshot.carryoverAdjustmentCents, equals(-1000));
      expect(snapshot.effectiveAllowanceCents, equals(4000));
    });

    test(
      'conserves exact weekly budget when Smart Weekend Buffer is enabled',
      () {
        final settings = BudgetSettings.defaults().copyWith(
          dailyTargetCents: 5000, // $50/day -> $350/week
          weekendBufferEnabled: true,
        );

        // Monday Nov 2, 2026 through Sunday Nov 8, 2026
        var weeklyTotal = 0;
        for (var day = 2; day <= 8; day++) {
          final dt = DateTime(2026, 11, day);
          final allowance = engine.baseAllowanceForDate(settings, dt);
          if (dt.weekday <= DateTime.thursday) {
            expect(allowance, equals(4250)); // 0.85 * $50 = $42.50
          } else {
            expect(allowance, equals(6000)); // 1.20 * $50 = $60.00
          }
          weeklyTotal += allowance;
        }

        expect(weeklyTotal, equals(35000)); // Exact $350.00 conservation
      },
    );

    test(
      'excludes Splurge-Pass-covered purchases from Safe-to-Spend penalty',
      () {
        final settings = BudgetSettings.defaults();
        final transactions = <TransactionItem>[
          TransactionItem(
            id: 'tx_bday',
            title: 'Birthday Dinner',
            amountCents: 12000,
            intent: SpendIntent.want,
            trigger: EmotionalTrigger.celebration,
            isSplurgePassCovered: true,
            timestamp: DateTime(2026, 11, 1, 21, 0),
          ),
          TransactionItem(
            id: 'tx_coffee',
            title: 'Latte',
            amountCents: 600,
            intent: SpendIntent.want,
            timestamp: DateTime(2026, 11, 1, 9, 0),
          ),
        ];

        final snapshot = engine.evaluate(
          settings: settings,
          transactions: transactions,
          now: DateTime(2026, 11, 1, 22, 0),
        );

        expect(snapshot.spentTodayCents, equals(600));
        expect(snapshot.splurgeExemptTodayCents, equals(12000));
        expect(snapshot.remainingTodayCents, equals(4400));
        expect(snapshot.isOverBudgetToday, isFalse);
      },
    );

    test('previews tomorrow smoothing impact when over budget today', () {
      final settings = BudgetSettings.defaults(); // $50/day, window 10 days
      final transactions = <TransactionItem>[
        TransactionItem(
          id: 'tx_big',
          title: 'Concert Tickets',
          amountCents: 8000, // $30 over today
          intent: SpendIntent.want,
          timestamp: DateTime(2026, 11, 1, 15, 0),
        ),
      ];

      final snapshot = engine.evaluate(
        settings: settings,
        transactions: transactions,
        now: DateTime(2026, 11, 1, 16, 0),
      );

      expect(snapshot.isOverBudgetToday, isTrue);
      expect(snapshot.overspendTodayCents, equals(3000));
      expect(snapshot.tomorrowSmoothingImpactCents, equals(-300)); // -$3/day
    });

    test('does not grant phantom rollover when starting mid-month with no prior activity', () {
      final settings = BudgetSettings.defaults(); // $50/day
      final snapshot = engine.evaluate(
        settings: settings,
        transactions: const <TransactionItem>[],
        now: DateTime(2026, 11, 15, 10, 0),
      );

      expect(snapshot.carryoverAdjustmentCents, equals(0));
      expect(snapshot.effectiveAllowanceCents, equals(5000));
      expect(snapshot.remainingTodayCents, equals(5000));
    });
  });
}
