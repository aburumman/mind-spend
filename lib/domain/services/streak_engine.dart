import 'dart:math' as math;

import '../models/budget_settings.dart';
import '../models/impulse_item.dart';
import '../models/transaction_item.dart';
import '../models/user_habit_state.dart';

/// Output bundle returned after resolving a Cooling-Off Vault item.
class VaultResolutionResult {
  const VaultResolutionResult({
    required this.updatedItem,
    required this.updatedHabitState,
    required this.updatedSettings,
    this.createdTransaction,
  });

  final ImpulseItem updatedItem;
  final UserHabitState updatedHabitState;
  final BudgetSettings updatedSettings;
  final TransactionItem? createdTransaction;
}

/// Pure-Dart domain engine enforcing MindSpend's forgiving habit psychology:
/// - Check-In Streaks reward honesty (not perfection)
/// - Monthly Splurge Passes reset cleanly each calendar month
/// - 72-Hour Silence Detector offers a zero-shame Fresh Slate while
///   preserving cumulative rescued savings and Dream Goal progress
/// - Vault resolutions update Dream Goal funding & activation quest progress
class StreakEngine {
  const StreakEngine();

  /// Minimum quiet calendar days before triggering the Fresh-Slate rescue.
  static const int freshSlateThresholdDays = 3;

  /// Normalizes [dateTime] to local midnight (date-only).
  DateTime normalizeDate(DateTime dateTime) =>
      DateTime(dateTime.year, dateTime.month, dateTime.day);

  /// Formats a `YYYY-MM` month key for Splurge Pass accounting.
  String monthKeyFor(DateTime dateTime) =>
      '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}';

  /// Calendar days elapsed since the last check-in, or null if never checked in.
  int? daysSinceLastCheckIn(UserHabitState state, DateTime now) {
    final last = state.lastCheckInDate;
    if (last == null) return null;
    return normalizeDate(now).difference(normalizeDate(last)).inDays;
  }

  /// True when a user has been quiet for >= 3 days and should receive the
  /// zero-shame "Fresh Slate" welcome-back prompt.
  bool needsFreshSlate(UserHabitState state, DateTime now) {
    final days = daysSinceLastCheckIn(state, now);
    return days != null && days >= freshSlateThresholdDays;
  }

  /// Records an evening Wind-Down check-in. Increments the forgiving Check-In
  /// Streak even if the user went over budget today.
  UserHabitState recordCheckIn(
    UserHabitState state, {
    required DateTime now,
    required bool isNoSpendDay,
  }) {
    final today = normalizeDate(now);
    final last = state.lastCheckInDate != null
        ? normalizeDate(state.lastCheckInDate!)
        : null;

    if (last == today) {
      // Idempotent on the same day, still ensures quest step is marked done.
      return state.copyWith(questCheckInDone: true);
    }

    final int nextStreak;
    if (last != null && today.difference(last).inDays == 1) {
      nextStreak = state.checkInStreakDays + 1;
    } else {
      nextStreak = 1;
    }

    return state.copyWith(
      checkInStreakDays: nextStreak,
      longestCheckInStreak: math.max(state.longestCheckInStreak, nextStreak),
      lastCheckInDate: today,
      noSpendDaysTotal: isNoSpendDay
          ? state.noSpendDaysTotal + 1
          : state.noSpendDaysTotal,
      questCheckInDone: true,
    );
  }

  /// Applies a zero-shame Fresh Slate reset for lapsed users while preserving
  /// all rescued savings, resisted item counts, and lifetime records.
  UserHabitState applyFreshSlate(
    UserHabitState state, {
    required DateTime now,
  }) {
    final today = normalizeDate(now);
    return state.copyWith(
      checkInStreakDays: 1,
      longestCheckInStreak: math.max(state.longestCheckInStreak, 1),
      lastCheckInDate: today,
      freshSlateCount: state.freshSlateCount + 1,
    );
  }

  /// Returns how many Monthly Splurge Passes remain in [now]'s calendar month.
  int remainingSplurgePasses({
    required UserHabitState state,
    required BudgetSettings settings,
    required DateTime now,
  }) {
    final currentKey = monthKeyFor(now);
    final used = state.splurgePassMonthKey == currentKey
        ? state.splurgePassesUsedThisMonth
        : 0;
    return (settings.monthlySplurgePassLimit - used).clamp(
      0,
      settings.monthlySplurgePassLimit,
    );
  }

  /// Consumes one Monthly Splurge Pass, auto-resetting if the month changed.
  /// Throws a [StateError] if no passes remain for the current month.
  UserHabitState consumeSplurgePass({
    required UserHabitState state,
    required BudgetSettings settings,
    required DateTime now,
  }) {
    final remaining = remainingSplurgePasses(
      state: state,
      settings: settings,
      now: now,
    );
    if (remaining <= 0) {
      throw StateError('No monthly Splurge Passes remaining.');
    }

    final currentKey = monthKeyFor(now);
    final previousUsed = state.splurgePassMonthKey == currentKey
        ? state.splurgePassesUsedThisMonth
        : 0;

    return state.copyWith(
      splurgePassMonthKey: currentKey,
      splurgePassesUsedThisMonth: previousUsed + 1,
    );
  }

  /// Marks Step 1 of the 3-Day "$100 Rescue" Quest complete when parking a
  /// real temptation in the 24h Cooling-Off Vault.
  UserHabitState markVaultParked(UserHabitState state) =>
      state.copyWith(questVaultParked: true);

  /// Marks Step 3 of the 3-Day Quest complete when adding a Home Widget or
  /// inviting a Vault Buddy.
  UserHabitState markWidgetOrBuddyCompleted(UserHabitState state) =>
      state.copyWith(questWidgetOrBuddyDone: true);

  /// Resolves an active [ImpulseItem] as either "Skip & Save" (funding the
  /// Dream Goal & rescue total) or "Buy Mindfully" (logging a guilt-free Want).
  VaultResolutionResult resolveVaultItem({
    required ImpulseItem item,
    required bool skipAndSave,
    required UserHabitState habitState,
    required BudgetSettings settings,
    required DateTime now,
    String? transactionId,
  }) {
    if (!item.isActive) {
      throw StateError('Vault item "${item.id}" has already been resolved.');
    }

    if (skipAndSave) {
      final updatedItem = item.copyWith(
        status: VaultStatus.skippedAndSaved,
        resolvedAt: now,
      );
      final updatedHabit = habitState.copyWith(
        totalRescuedCents: habitState.totalRescuedCents + item.priceCents,
        totalItemsResisted: habitState.totalItemsResisted + 1,
      );
      final updatedGoal = settings.dreamGoal.copyWith(
        savedAmountCents: settings.dreamGoal.savedAmountCents + item.priceCents,
      );
      return VaultResolutionResult(
        updatedItem: updatedItem,
        updatedHabitState: updatedHabit,
        updatedSettings: settings.copyWith(dreamGoal: updatedGoal),
      );
    }

    final updatedItem = item.copyWith(
      status: VaultStatus.boughtMindfully,
      resolvedAt: now,
    );
    final tx = TransactionItem(
      id: transactionId ?? 'vault_${item.id}_${now.millisecondsSinceEpoch}',
      title: item.title,
      amountCents: item.priceCents,
      intent: SpendIntent.want,
      trigger: item.trigger,
      source: CaptureSource.vaultBought,
      timestamp: now,
    );
    return VaultResolutionResult(
      updatedItem: updatedItem,
      updatedHabitState: habitState,
      updatedSettings: settings,
      createdTransaction: tx,
    );
  }
}
