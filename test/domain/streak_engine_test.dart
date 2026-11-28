import 'package:flutter_test/flutter_test.dart';
import 'package:mindspend/domain/models/budget_settings.dart';
import 'package:mindspend/domain/models/impulse_item.dart';
import 'package:mindspend/domain/models/transaction_item.dart';
import 'package:mindspend/domain/models/user_habit_state.dart';
import 'package:mindspend/domain/services/streak_engine.dart';

void main() {
  group('StreakEngine', () {
    const engine = StreakEngine();

    test('increments forgiving check-in streak on consecutive days and stays idempotent same day', () {
      var state = const UserHabitState();

      state = engine.recordCheckIn(
        state,
        now: DateTime(2026, 11, 1, 20, 30),
        isNoSpendDay: true,
      );
      expect(state.checkInStreakDays, equals(1));
      expect(state.noSpendDaysTotal, equals(1));
      expect(state.questCheckInDone, isTrue);

      // Second tap on same day should not double-count.
      state = engine.recordCheckIn(
        state,
        now: DateTime(2026, 11, 1, 22, 0),
        isNoSpendDay: true,
      );
      expect(state.checkInStreakDays, equals(1));
      expect(state.noSpendDaysTotal, equals(1));

      // Next day check-in (even if NOT a no-spend day) still extends streak!
      state = engine.recordCheckIn(
        state,
        now: DateTime(2026, 11, 2, 20, 30),
        isNoSpendDay: false,
      );
      expect(state.checkInStreakDays, equals(2));
      expect(state.longestCheckInStreak, equals(2));
      expect(state.noSpendDaysTotal, equals(1));
    });

    test(
      'triggers Fresh-Slate rescue at 72h silence and preserves rescued total',
      () {
        final prior = UserHabitState(
          checkInStreakDays: 8,
          longestCheckInStreak: 8,
          lastCheckInDate: DateTime(2026, 11, 1),
          noSpendDaysTotal: 5,
          totalRescuedCents: 24500,
          totalItemsResisted: 4,
        );

        expect(
          engine.needsFreshSlate(prior, DateTime(2026, 11, 3, 20, 0)),
          isFalse,
        );
        expect(
          engine.needsFreshSlate(prior, DateTime(2026, 11, 4, 9, 0)),
          isTrue,
        );

        final recovered = engine.applyFreshSlate(
          prior,
          now: DateTime(2026, 11, 4, 9, 0),
        );

        expect(recovered.checkInStreakDays, equals(1));
        expect(recovered.freshSlateCount, equals(1));
        expect(recovered.totalRescuedCents, equals(24500));
        expect(recovered.totalItemsResisted, equals(4));
        expect(recovered.longestCheckInStreak, equals(8));
        expect(recovered.noSpendDaysTotal, equals(5));
      },
    );

    test('enforces Monthly Splurge Pass limit and resets automatically on new month', () {
      final settings = BudgetSettings.defaults(); // 2 passes/month
      var state = const UserHabitState();
      final nov10 = DateTime(2026, 11, 10, 19, 0);

      expect(
        engine.remainingSplurgePasses(
          state: state,
          settings: settings,
          now: nov10,
        ),
        equals(2),
      );

      state = engine.consumeSplurgePass(
        state: state,
        settings: settings,
        now: nov10,
      );
      state = engine.consumeSplurgePass(
        state: state,
        settings: settings,
        now: DateTime(2026, 11, 20, 19, 0),
      );
      expect(
        engine.remainingSplurgePasses(
          state: state,
          settings: settings,
          now: DateTime(2026, 11, 25),
        ),
        equals(0),
      );
      expect(
        () => engine.consumeSplurgePass(
          state: state,
          settings: settings,
          now: DateTime(2026, 11, 25),
        ),
        throwsStateError,
      );

      // Next month resets automatically to 2 passes.
      final dec1 = DateTime(2026, 12, 1, 12, 0);
      expect(
        engine.remainingSplurgePasses(
          state: state,
          settings: settings,
          now: dec1,
        ),
        equals(2),
      );
      state = engine.consumeSplurgePass(
        state: state,
        settings: settings,
        now: dec1,
      );
      expect(state.splurgePassMonthKey, equals('2026-12'));
      expect(state.splurgePassesUsedThisMonth, equals(1));
    });

    test(
      'resolving Vault item as Skip & Save funds Dream Goal and rescue total',
      () {
        final settings = BudgetSettings.defaults();
        const habit = UserHabitState();
        final item = ImpulseItem(
          id: 'v_1',
          title: 'Noise-Canceling Buds',
          priceCents: 8900,
          createdAt: DateTime(2026, 11, 1, 23, 0),
        );

        final result = engine.resolveVaultItem(
          item: item,
          skipAndSave: true,
          habitState: habit,
          settings: settings,
          now: DateTime(2026, 11, 2, 23, 5),
        );

        expect(result.updatedItem.status, equals(VaultStatus.skippedAndSaved));
        expect(result.updatedHabitState.totalRescuedCents, equals(8900));
        expect(result.updatedHabitState.totalItemsResisted, equals(1));
        expect(result.updatedSettings.dreamGoal.savedAmountCents, equals(8900));
        expect(result.createdTransaction, isNull);
      },
    );

    test(
      'resolving Vault item as Buy Mindfully logs guilt-free Want transaction',
      () {
        final settings = BudgetSettings.defaults();
        const habit = UserHabitState();
        final item = ImpulseItem(
          id: 'v_2',
          title: 'Running Shoes',
          priceCents: 11000,
          trigger: EmotionalTrigger.social,
          createdAt: DateTime(2026, 11, 1, 18, 0),
        );

        final result = engine.resolveVaultItem(
          item: item,
          skipAndSave: false,
          habitState: habit,
          settings: settings,
          now: DateTime(2026, 11, 2, 19, 0),
          transactionId: 'tx_shoes',
        );

        expect(result.updatedItem.status, equals(VaultStatus.boughtMindfully));
        expect(result.updatedHabitState.totalRescuedCents, equals(0));
        expect(result.createdTransaction, isNotNull);
        expect(result.createdTransaction!.id, equals('tx_shoes'));
        expect(result.createdTransaction!.amountCents, equals(11000));
        expect(
          result.createdTransaction!.source,
          equals(CaptureSource.vaultBought),
        );
      },
    );

    test('tracks v2.5 3-Day Rescue Quest endowed progress cleanly', () {
      var state = const UserHabitState();
      expect(state.questProgress, equals(0.0));

      state = engine.markVaultParked(state);
      expect(state.questCompletedSteps, equals(1));
      expect(state.questProgress, closeTo(0.333, 0.01));

      state = engine.recordCheckIn(
        state,
        now: DateTime(2026, 11, 1, 20, 30),
        isNoSpendDay: true,
      );
      expect(state.questCompletedSteps, equals(2));

      state = engine.markWidgetOrBuddyCompleted(state);
      expect(state.isQuestComplete, isTrue);
      expect(state.questProgress, equals(1.0));
    });
  });
}
