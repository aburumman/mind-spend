import 'dart:math' as math;

import '../models/budget_settings.dart';
import '../models/transaction_item.dart';

/// Immutable snapshot of today's Daily Safe-to-Spend state and monthly pulse.
class DailySafeToSpendSnapshot {
  const DailySafeToSpendSnapshot({
    required this.date,
    required this.baseAllowanceCents,
    required this.carryoverAdjustmentCents,
    required this.effectiveAllowanceCents,
    required this.spentTodayCents,
    required this.splurgeExemptTodayCents,
    required this.remainingTodayCents,
    required this.tomorrowSmoothingImpactCents,
    required this.monthNeedCents,
    required this.monthWantCents,
  });

  final DateTime date;

  /// Today's baseline target after Smart Weekend Buffer weighting (if enabled).
  final int baseAllowanceCents;

  /// Positive rollover from prior underspending or negative Auto-Smoothing
  /// trim from prior overspending in the current calendar month.
  final int carryoverAdjustmentCents;

  /// Effective spendable target for today before today's expenses.
  final int effectiveAllowanceCents;

  /// Non-splurge-pass spending logged today.
  final int spentTodayCents;

  /// Spending logged today covered by a guilt-free Monthly Splurge Pass.
  final int splurgeExemptTodayCents;

  /// `effectiveAllowanceCents - spentTodayCents` (may be negative if over).
  final int remainingTodayCents;

  /// If over budget today, the gentle daily deduction that will be amortized
  /// across upcoming days (always <= 0). Zero when on/under budget.
  final int tomorrowSmoothingImpactCents;

  final int monthNeedCents;
  final int monthWantCents;

  bool get isOverBudgetToday => remainingTodayCents < 0;

  int get overspendTodayCents =>
      remainingTodayCents < 0 ? -remainingTodayCents : 0;

  /// Spending utilization in [0.0, 1.0+] for progress indicators.
  double get spentRatio {
    if (effectiveAllowanceCents <= 0) {
      return spentTodayCents > 0 ? 1.0 : 0.0;
    }
    return spentTodayCents / effectiveAllowanceCents;
  }

  /// Fraction of total monthly spending classified as Wants (0.0..1.0).
  double get monthWantRatio {
    final total = monthNeedCents + monthWantCents;
    if (total <= 0) return 0.0;
    return monthWantCents / total;
  }
}

/// Pure-Dart domain engine computing Daily Safe-to-Spend, Smart Weekend
/// Buffers, and zero-shame Auto-Smoothing overspend recovery.
class BudgetEngine {
  const BudgetEngine();

  /// Mon-Thu weekday multiplier when Smart Weekend Buffer is active.
  /// Conserves weekly budget: 4 * 0.85 + 3 * 1.20 = 7.00.
  static const double weekdayWeight = 0.85;

  /// Fri-Sun weekend multiplier when Smart Weekend Buffer is active.
  static const double weekendWeight = 1.20;

  /// Returns the number of calendar days in the month of [date].
  int daysInMonth(DateTime date) => DateTime(date.year, date.month + 1, 0).day;

  /// Computes the baseline allowance for a specific calendar [date], applying
  /// Smart Weekend Buffer weighting if enabled.
  int baseAllowanceForDate(BudgetSettings settings, DateTime date) {
    if (!settings.weekendBufferEnabled) {
      return settings.dailyTargetCents;
    }
    final isWeekend = date.weekday >= DateTime.friday;
    final weight = isWeekend ? weekendWeight : weekdayWeight;
    return (settings.dailyTargetCents * weight).round();
  }

  /// Evaluates today's [DailySafeToSpendSnapshot] using all [transactions].
  DailySafeToSpendSnapshot evaluate({
    required BudgetSettings settings,
    required List<TransactionItem> transactions,
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final totalDays = daysInMonth(today);
    final remainingDaysIncludingToday = math.max(1, totalDays - today.day + 1);

    var priorCountedSpentCents = 0;
    var hasPriorTransactions = false;
    var spentTodayCents = 0;
    var splurgeExemptTodayCents = 0;
    var monthNeedCents = 0;
    var monthWantCents = 0;

    for (final tx in transactions) {
      if (tx.timestamp.year != today.year ||
          tx.timestamp.month != today.month) {
        continue;
      }

      if (tx.intent == SpendIntent.need) {
        monthNeedCents += tx.amountCents;
      } else {
        monthWantCents += tx.amountCents;
      }

      final txDay = tx.timestamp.day;
      if (txDay < today.day) {
        hasPriorTransactions = true;
        if (!tx.isSplurgePassCovered) {
          priorCountedSpentCents += tx.amountCents;
        }
      } else if (txDay == today.day) {
        if (tx.isSplurgePassCovered) {
          splurgeExemptTodayCents += tx.amountCents;
        } else {
          spentTodayCents += tx.amountCents;
        }
      }
    }

    // Only accrue prior-day rollover/smoothing when the user actually has
    // prior-day activity in the current month (prevents phantom rollover when
    // a new user starts mid-month on e.g. the 15th).
    var priorAllowanceCents = 0;
    if (hasPriorTransactions) {
      for (var day = 1; day < today.day; day++) {
        priorAllowanceCents += baseAllowanceForDate(
          settings,
          DateTime(today.year, today.month, day),
        );
      }
    }

    // Prior-day delta: negative means overspent earlier in the month;
    // positive means underspent surplus rolled forward gently.
    final priorNetDeltaCents = priorAllowanceCents - priorCountedSpentCents;
    final int carryoverAdjustmentCents;
    if (priorNetDeltaCents < 0) {
      final window = math.max(1, settings.smoothingWindowDays);
      final divisor = math.min(remainingDaysIncludingToday, window);
      carryoverAdjustmentCents = (priorNetDeltaCents / divisor).round();
    } else if (priorNetDeltaCents > 0) {
      carryoverAdjustmentCents =
          (priorNetDeltaCents / remainingDaysIncludingToday).round();
    } else {
      carryoverAdjustmentCents = 0;
    }

    final baseTodayCents = baseAllowanceForDate(settings, today);
    final effectiveAllowanceCents = math.max(
      0,
      baseTodayCents + carryoverAdjustmentCents,
    );
    final remainingTodayCents = effectiveAllowanceCents - spentTodayCents;

    // Preview gentle daily impact if the user is over budget today.
    var tomorrowSmoothingImpactCents = 0;
    if (remainingTodayCents < 0) {
      final daysAfterToday = math.max(1, totalDays - today.day);
      final window = math.max(1, settings.smoothingWindowDays);
      final divisor = math.min(daysAfterToday, window);
      tomorrowSmoothingImpactCents = (remainingTodayCents / divisor).round();
    }

    return DailySafeToSpendSnapshot(
      date: today,
      baseAllowanceCents: baseTodayCents,
      carryoverAdjustmentCents: carryoverAdjustmentCents,
      effectiveAllowanceCents: effectiveAllowanceCents,
      spentTodayCents: spentTodayCents,
      splurgeExemptTodayCents: splurgeExemptTodayCents,
      remainingTodayCents: remainingTodayCents,
      tomorrowSmoothingImpactCents: tomorrowSmoothingImpactCents,
      monthNeedCents: monthNeedCents,
      monthWantCents: monthWantCents,
    );
  }
}
