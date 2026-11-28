import '../models/budget_settings.dart';
import '../models/recurring_subscription.dart';

/// Aggregated annual cost & cancellation savings summary from Vampire Radar.
class VampireRadarSummary {
  const VampireRadarSummary({
    required this.activeCount,
    required this.slayedCount,
    required this.activeMonthlyTotalCents,
    required this.activeAnnualTotalCents,
    required this.slayedAnnualSavingsCents,
    required this.biggestDrain,
  });

  final int activeCount;
  final int slayedCount;
  final int activeMonthlyTotalCents;
  final int activeAnnualTotalCents;
  final int slayedAnnualSavingsCents;
  final RecurringSubscription? biggestDrain;

  /// Percentage of [goal] that could be funded by slaying all active drains.
  int goalPercentCoveredByActive(DreamGoal goal) {
    if (goal.targetAmountCents <= 0) return 0;
    return ((activeAnnualTotalCents / goal.targetAmountCents) * 100)
        .round()
        .clamp(0, 100);
  }
}

/// Pure-Dart Subscription Vampire Radar calculator.
class VampireRadarEngine {
  const VampireRadarEngine();

  VampireRadarSummary analyze(List<RecurringSubscription> subscriptions) {
    var activeCount = 0;
    var slayedCount = 0;
    var activeAnnual = 0;
    var slayedAnnual = 0;
    RecurringSubscription? biggest;

    for (final sub in subscriptions) {
      if (sub.isActive) {
        activeCount++;
        final annual = sub.annualizedCostCents;
        activeAnnual += annual;
        if (biggest == null || annual > biggest.annualizedCostCents) {
          biggest = sub;
        }
      } else {
        slayedCount++;
        slayedAnnual += sub.annualizedCostCents;
      }
    }

    return VampireRadarSummary(
      activeCount: activeCount,
      slayedCount: slayedCount,
      activeMonthlyTotalCents: (activeAnnual / 12).round(),
      activeAnnualTotalCents: activeAnnual,
      slayedAnnualSavingsCents: slayedAnnual,
      biggestDrain: biggest,
    );
  }
}
