import '../models/budget_settings.dart';
import '../models/impulse_item.dart';
import '../models/recurring_subscription.dart';
import '../models/transaction_item.dart';
import '../models/user_habit_state.dart';
import 'vampire_radar_engine.dart';

/// Actionable suggestion surfaced by the on-device Spending Pattern Coach.
enum CoachActionType {
  enableWeekendBuffer,
  openVault,
  auditSubscriptions,
  keepMomentum,
}

/// Immutable on-device coaching insight card.
class CoachInsight {
  const CoachInsight({
    required this.id,
    required this.emoji,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.actionType,
  });

  final String id;
  final String emoji;
  final String title;
  final String message;
  final String actionLabel;
  final CoachActionType actionType;
}

/// 100% on-device behavioral spending pattern coach (zero cloud PII).
class SpendingPatternCoach {
  const SpendingPatternCoach({
    this._vampireEngine = const VampireRadarEngine(),
  });

  final VampireRadarEngine _vampireEngine;

  List<CoachInsight> generateInsights({
    required BudgetSettings settings,
    required List<TransactionItem> transactions,
    required List<ImpulseItem> impulseItems,
    required List<RecurringSubscription> subscriptions,
    required UserHabitState habitState,
  }) {
    final insights = <CoachInsight>[];
    final sym = settings.currencySymbol;

    // 1. Late-Night Shield Detection (9 PM – 4 AM)
    final wantEvents = <DateTime>[
      ...transactions
          .where((TransactionItem t) => t.intent == SpendIntent.want)
          .map((TransactionItem t) => t.timestamp),
      ...impulseItems.map((ImpulseItem i) => i.createdAt),
    ];
    if (wantEvents.length >= 2) {
      final lateNightCount = wantEvents
          .where((DateTime dt) => dt.hour >= 21 || dt.hour < 4)
          .length;
      final pct = ((lateNightCount / wantEvents.length) * 100).round();
      if (pct >= 50) {
        insights.add(
          CoachInsight(
            id: 'night_shield',
            emoji: '🌙',
            title: 'Late-Night Impulse Pattern ($pct%)',
            message:
                '$pct% of your wants & temptations happen after 9 PM. Try parking late-night finds for 48 hours instead of 24.',
            actionLabel: 'Open Vault',
            actionType: CoachActionType.openVault,
          ),
        );
      }
    }

    // 2. Weekend Spike Detection -> Suggest Smart Weekend Buffer
    if (!settings.weekendBufferEnabled && transactions.length >= 2) {
      var weekdayTotal = 0;
      final weekdayDays = <String>{};
      var weekendTotal = 0;
      final weekendDays = <String>{};

      for (final tx in transactions) {
        if (tx.isSplurgePassCovered) continue;
        final key =
            '${tx.timestamp.year}-${tx.timestamp.month}-${tx.timestamp.day}';
        if (tx.timestamp.weekday >= DateTime.friday) {
          weekendTotal += tx.amountCents;
          weekendDays.add(key);
        } else {
          weekdayTotal += tx.amountCents;
          weekdayDays.add(key);
        }
      }

      if (weekdayDays.isNotEmpty && weekendDays.isNotEmpty) {
        final weekdayAvg = weekdayTotal / weekdayDays.length;
        final weekendAvg = weekendTotal / weekendDays.length;
        if (weekdayAvg > 0 && weekendAvg >= weekdayAvg * 1.4) {
          final ratio = (weekendAvg / weekdayAvg).toStringAsFixed(1);
          insights.add(
            CoachInsight(
              id: 'weekend_spike',
              emoji: '🎉',
              title: 'Weekend Spending is ${ratio}x Weekdays',
              message: 'Enable Smart Weekend Buffer (0.85x Mon–Thu → 1.20x Fri–Sun) so weekends feel guilt-free while keeping the same weekly budget.',
              actionLabel: 'Enable Weekend Buffer',
              actionType: CoachActionType.enableWeekendBuffer,
            ),
          );
        }
      }
    }

    // 3. Vampire Subscription Drain Alert
    final vampireSummary = _vampireEngine.analyze(subscriptions);
    if (vampireSummary.activeAnnualTotalCents >= 12000) {
      final annualStr =
          '$sym${(vampireSummary.activeAnnualTotalCents / 100).toStringAsFixed(0)}';
      final goalPct = vampireSummary.goalPercentCoveredByActive(
        settings.dreamGoal,
      );
      insights.add(
        CoachInsight(
          id: 'vampire_alert',
          emoji: '🧛',
          title: 'Vampire Subscriptions: $annualStr/yr',
          message:
              'Your ${vampireSummary.activeCount} tracked recurring charge(s) total $annualStr/yr — equal to $goalPct% of your ${settings.dreamGoal.title} goal.',
          actionLabel: 'Audit Subscriptions',
          actionType: CoachActionType.auditSubscriptions,
        ),
      );
    }

    // 4. Positive Momentum Fallback (always ensure encouraging, calm tone)
    if (insights.isEmpty) {
      final rescued = (habitState.totalRescuedCents / 100).toStringAsFixed(0);
      insights.add(
        CoachInsight(
          id: 'calm_momentum',
          emoji: '🌿',
          title: 'Calm Spending Momentum',
          message: habitState.totalRescuedCents > 0
              ? 'You\'ve already rescued $sym$rescued toward ${settings.dreamGoal.title}. Keep checking in each evening!'
              : 'Park 1 tempting purchase in your 24h Vault or log a quick chip to unlock personalized pattern insights.',
          actionLabel: 'Open Vault',
          actionType: CoachActionType.keepMomentum,
        ),
      );
    }

    return List<CoachInsight>.unmodifiable(insights);
  }
}
