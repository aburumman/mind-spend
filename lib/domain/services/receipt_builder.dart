import '../models/budget_settings.dart';
import '../models/impulse_item.dart';
import '../models/transaction_item.dart';
import '../models/user_habit_state.dart';

/// Shareable Sunday Impulse Rescue Receipt summary.
class ImpulseRescueReceipt {
  const ImpulseRescueReceipt({
    required this.generatedAt,
    required this.resistedItems,
    required this.totalRescuedCents,
    required this.topWeaknessTrigger,
    required this.spendingArchetype,
    required this.dreamGoal,
    required this.checkInStreakDays,
    required this.noSpendDaysTotal,
  });

  final DateTime generatedAt;
  final List<ImpulseItem> resistedItems;
  final int totalRescuedCents;
  final EmotionalTrigger topWeaknessTrigger;
  final String spendingArchetype;
  final DreamGoal dreamGoal;
  final int checkInStreakDays;
  final int noSpendDaysTotal;

  int get itemsResistedCount => resistedItems.length;

  /// Formatted plain-text receipt suitable for sharing to Stories / messages.
  String toShareableText({String currencySymbol = r'$'}) {
    final total = (totalRescuedCents / 100).toStringAsFixed(2);
    final goalPct = (dreamGoal.progress * 100).round();
    final buffer = StringBuffer()
      ..writeln('==============================')
      ..writeln('  FURLO IMPULSE RECEIPT   ')
      ..writeln('==============================')
      ..writeln('Archetype : $spendingArchetype')
      ..writeln('Resisted  : $itemsResistedCount item(s)')
      ..writeln('Rescued   : $currencySymbol$total')
      ..writeln(
        'Streak    : $checkInStreakDays day(s) | No-Spend: $noSpendDaysTotal',
      )
      ..writeln(
        'Goal      : ${dreamGoal.emoji} ${dreamGoal.title} ($goalPct% funded)',
      )
      ..writeln('------------------------------')
      ..writeln('enclined.com/furlo');
    return buffer.toString();
  }
}

/// Pure-Dart builder generating the viral Sunday Impulse Rescue Receipt.
class ReceiptBuilder {
  const ReceiptBuilder();

  ImpulseRescueReceipt build({
    required List<ImpulseItem> impulseItems,
    required UserHabitState habitState,
    required BudgetSettings settings,
    required DateTime now,
  }) {
    final resisted = impulseItems
        .where((ImpulseItem i) => i.status == VaultStatus.skippedAndSaved)
        .toList();

    final triggerCounts = <EmotionalTrigger, int>{};
    for (final item in resisted) {
      triggerCounts[item.trigger] = (triggerCounts[item.trigger] ?? 0) + 1;
    }

    var topTrigger = EmotionalTrigger.lateNightScroll;
    var bestCount = 0;
    for (final entry in triggerCounts.entries) {
      if (entry.value > bestCount) {
        bestCount = entry.value;
        topTrigger = entry.key;
      }
    }

    final archetype = _archetypeFor(
      topTrigger: topTrigger,
      resistedCount: resisted.length,
      noSpendDays: habitState.noSpendDaysTotal,
    );

    return ImpulseRescueReceipt(
      generatedAt: now,
      resistedItems: List<ImpulseItem>.unmodifiable(resisted),
      totalRescuedCents: habitState.totalRescuedCents,
      topWeaknessTrigger: topTrigger,
      spendingArchetype: archetype,
      dreamGoal: settings.dreamGoal,
      checkInStreakDays: habitState.checkInStreakDays,
      noSpendDaysTotal: habitState.noSpendDaysTotal,
    );
  }

  static String _archetypeFor({
    required EmotionalTrigger topTrigger,
    required int resistedCount,
    required int noSpendDays,
  }) {
    if (noSpendDays >= 5) return 'Zero-Spend Zen Master';
    if (resistedCount == 0) return 'Mindful Beginner';
    return switch (topTrigger) {
      EmotionalTrigger.lateNightScroll => 'Late-Night Scroll Ninja',
      EmotionalTrigger.convenience => 'Delivery Shield Pro',
      EmotionalTrigger.saleFomo => 'FOMO Immunity Guard',
      EmotionalTrigger.stress => 'Calm Reset Strategist',
      EmotionalTrigger.boredom => 'Dopamine Redirector',
      EmotionalTrigger.social => 'Intentional Socializer',
      EmotionalTrigger.celebration => 'Guilt-Free Celebrator',
      EmotionalTrigger.none => 'Mindful Spending Guardian',
    };
  }
}
