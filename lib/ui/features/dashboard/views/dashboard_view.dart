import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/transaction_item.dart';
import '../../../core/theme/app_theme.dart';
import '../../home/view_models/home_view_model.dart';

/// Today Dashboard: Safe-to-Spend hero card, 1-Tap Quick-Log chips,
/// Evening Wind-Down Check-In, 3-Day Quest, Dream Goal tank & recent activity.
class DashboardView extends StatelessWidget {
  const DashboardView({
    super.key,
    required this.viewModel,
    required this.onOpenVault,
  });

  final HomeViewModel viewModel;
  final VoidCallback onOpenVault;

  static String _money(int cents, {String symbol = r'$'}) {
    final negative = cents < 0;
    final abs = cents.abs();
    return '${negative ? '-' : ''}$symbol${(abs / 100).toStringAsFixed(2)}';
  }

  Future<void> _showCustomLogSheet(BuildContext context) async {
    final p = context.palette;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (BuildContext sheetCtx) {
        return _CustomLogSheet(
          remainingSplurgePasses: viewModel.remainingSplurgePasses,
          onSubmit:
              ({
                required String title,
                required int amountCents,
                required SpendIntent intent,
                required EmotionalTrigger trigger,
                required bool useSplurgePass,
              }) async {
                await viewModel.logExpense(
                  title: title,
                  amountCents: amountCents,
                  intent: intent,
                  trigger: trigger,
                  source: CaptureSource.manual,
                  useSplurgePass: useSplurgePass,
                );
                if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
              },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final state = viewModel.snapshot;
    final daily = viewModel.dailyBudget;
    final habit = state.habitState;
    final goal = state.settings.dreamGoal;
    final sym = state.settings.currencySymbol;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // Header with Streak + Splurge Passes
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'MINDSPEND',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                        color: p.accent,
                      ),
                    ),
                    Semantics(
                      header: true,
                      child: Text(
                        'Today\'s Guardrail',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _StatusPill(
                label: '🔥 ${habit.checkInStreakDays}d',
                semanticsLabel:
                    '${habit.checkInStreakDays}-day check-in streak',
                bg: p.warningSoft,
                fg: p.warningAccent,
              ),
              const SizedBox(width: 6),
              _StatusPill(
                label: '🎟️ ${viewModel.remainingSplurgePasses}',
                semanticsLabel:
                    '${viewModel.remainingSplurgePasses} splurge passes remaining',
                bg: p.vaultSoft,
                fg: p.vaultAccent,
              ),
            ],
          ),

          if (viewModel.needsFreshSlate) ...<Widget>[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.warningSoft,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: p.warningAccent.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Busy week? Tap for a zero-guilt Fresh Slate — your '
                      '${_money(habit.totalRescuedCents, symbol: sym)} saved is safe.',
                      style: TextStyle(fontSize: 12, color: p.textPrimary),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: viewModel.applyFreshSlate,
                    child: const Text('Fresh Slate'),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Hero Safe-to-Spend Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[p.heroGradientStart, p.heroGradientEnd],
              ),
              border: Border.all(color: p.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'DAILY SAFE-TO-SPEND',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                          color: p.accent,
                        ),
                      ),
                    ),
                    if (state.settings.weekendBufferEnabled)
                      _StatusPill(
                        label: 'Weekend Buffer On',
                        bg: p.accentSoft,
                        fg: p.accent,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _money(daily.remainingTodayCents, symbol: sym),
                  key: const Key('dashboard_safe_to_spend'),
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w800,
                    color: daily.isOverBudgetToday
                        ? p.warningAccent
                        : p.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: daily.spentRatio.clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: p.borderSubtle,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      daily.isOverBudgetToday ? p.warningAccent : p.accent,
                    ),
                    semanticsLabel: 'Daily Safe-to-Spend usage',
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Spent: ${_money(daily.spentTodayCents, symbol: sym)}',
                        style: TextStyle(fontSize: 12, color: p.textMuted),
                      ),
                    ),
                    Text(
                      'Target: ${_money(daily.effectiveAllowanceCents, symbol: sym)}',
                      style: TextStyle(fontSize: 12, color: p.textMuted),
                    ),
                  ],
                ),
                if (daily.isOverBudgetToday) ...<Widget>[
                  const SizedBox(height: 10),
                  Semantics(
                    container: true,
                    liveRegion: true,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: p.warningSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'No stress — Auto-Smoothing gently trims just '
                        '${_money(daily.tomorrowSmoothingImpactCents.abs(), symbol: sym)}/day '
                        'starting tomorrow.',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: p.warningAccent,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 1-Tap Quick-Log Chips
          Text(
            '1-Tap Quick-Log (< 3 seconds)',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: p.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              ActionChip(
                key: const Key('chip_coffee_5'),
                label: const Text('☕ +\$5 Coffee'),
                onPressed: () => viewModel.logExpense(
                  title: 'Coffee',
                  amountCents: 500,
                  intent: SpendIntent.want,
                  trigger: EmotionalTrigger.convenience,
                ),
              ),
              ActionChip(
                key: const Key('chip_meal_15'),
                label: const Text('🥗 +\$15 Meal'),
                onPressed: () => viewModel.logExpense(
                  title: 'Quick Meal',
                  amountCents: 1500,
                  intent: SpendIntent.need,
                ),
              ),
              ActionChip(
                key: const Key('chip_treat_25'),
                label: const Text('✨ +\$25 Treat'),
                onPressed: () => viewModel.logExpense(
                  title: 'Treat',
                  amountCents: 2500,
                  intent: SpendIntent.want,
                  trigger: EmotionalTrigger.boredom,
                ),
              ),
              ActionChip(
                key: const Key('chip_custom_log'),
                label: const Text('＋ Custom'),
                onPressed: () => _showCustomLogSheet(context),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Evening Wind-Down Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.surfaceCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '🌙 EVENING WIND-DOWN CHECK-IN',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: p.accent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Honest check-ins keep your streak alive — even on splurge days.',
                  style: TextStyle(fontSize: 12, color: p.textMuted),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: FilledButton(
                        key: const Key('winddown_nospend_btn'),
                        onPressed: () =>
                            viewModel.recordEveningCheckIn(isNoSpendDay: true),
                        child: const Text('🎉 No-Spend Day!'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      key: const Key('winddown_honest_btn'),
                      onPressed: () =>
                          viewModel.recordEveningCheckIn(isNoSpendDay: false),
                      child: const Text('Checked In'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 3-Day "$100 Rescue" Quest (for Free users until complete)
          if (!state.subscription.isPro && !habit.isQuestComplete) ...<Widget>[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: p.surfaceCard,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: p.accent.withValues(alpha: 0.45)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '🚀 3-DAY "\$100 RESCUE" QUEST',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: p.accent,
                          ),
                        ),
                      ),
                      Text(
                        '${(habit.questProgress * 100).round()}% Done',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: p.accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: habit.questProgress,
                      minHeight: 6,
                      backgroundColor: p.borderSubtle,
                      valueColor: AlwaysStoppedAnimation<Color>(p.accent),
                      semanticsLabel: '3-Day Rescue Quest progress',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Semantics(
                    label:
                        '${habit.questVaultParked ? "Completed" : "Not completed"}: 1. Park 1 real temptation in Vault',
                    excludeSemantics: true,
                    child: Text(
                      '${habit.questVaultParked ? '✅' : '⬜'} 1. Park 1 real temptation in Vault',
                      style: TextStyle(fontSize: 12, color: p.textPrimary),
                    ),
                  ),
                  Semantics(
                    label:
                        '${habit.questCheckInDone ? "Completed" : "Not completed"}: 2. Complete 1 Evening Wind-Down',
                    excludeSemantics: true,
                    child: Text(
                      '${habit.questCheckInDone ? '✅' : '⬜'} 2. Complete 1 Evening Wind-Down',
                      style: TextStyle(fontSize: 12, color: p.textPrimary),
                    ),
                  ),
                  Semantics(
                    label:
                        '${habit.questWidgetOrBuddyDone ? "Completed" : "Not completed"}: 3. Get 1 Vault Buddy vote',
                    excludeSemantics: true,
                    child: Text(
                      '${habit.questWidgetOrBuddyDone ? '✅' : '⬜'} 3. Get 1 Vault Buddy vote',
                      style: TextStyle(fontSize: 12, color: p.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 14),

          // Dream Goal Progress Tank
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: p.surfaceCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.borderSubtle),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '${goal.emoji} ${goal.title} Fund',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: onOpenVault,
                      child: Text(
                        'Vault (${viewModel.activeVaultItems.length}) →',
                        style: TextStyle(
                          color: p.vaultAccent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: goal.progress,
                    minHeight: 8,
                    backgroundColor: p.borderSubtle,
                    valueColor: AlwaysStoppedAnimation<Color>(p.accent),
                    semanticsLabel: '${goal.title} savings goal progress',
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_money(goal.savedAmountCents, symbol: sym)} rescued of '
                  '${_money(goal.targetAmountCents, symbol: sym)} '
                  '(${(goal.progress * 100).round()}%)',
                  style: TextStyle(fontSize: 12, color: p.textMuted),
                ),
              ],
            ),
          ),

          if (viewModel.recentTransactions.isNotEmpty) ...<Widget>[
            const SizedBox(height: 18),
            Text(
              'Recent Activity',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: p.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            for (final tx in viewModel.recentTransactions.take(5))
              MergeSemantics(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: p.surfaceCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.borderSubtle),
                  ),
                  child: Row(
                    children: <Widget>[
                      Semantics(
                        label: tx.intent == SpendIntent.need ? 'Need' : 'Want',
                        excludeSemantics: true,
                        child: Text(
                          tx.intent == SpendIntent.need ? '🥖' : '⭐',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              tx.title,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                color: p.textPrimary,
                              ),
                            ),
                            if (tx.isSplurgePassCovered)
                              Text(
                                '🎟️ Splurge Pass Covered',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: p.vaultAccent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        '-${_money(tx.amountCents, symbol: sym)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  static String _triggerLabel(EmotionalTrigger t) => t.displayLabel;
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.bg,
    required this.fg,
    this.semanticsLabel,
  });

  final String label;
  final Color bg;
  final Color fg;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: semanticsLabel != null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: fg,
          ),
        ),
      ),
    );
  }
}

class _CustomLogSheet extends StatefulWidget {
  const _CustomLogSheet({
    required this.remainingSplurgePasses,
    required this.onSubmit,
  });

  final int remainingSplurgePasses;
  final Future<void> Function({
    required String title,
    required int amountCents,
    required SpendIntent intent,
    required EmotionalTrigger trigger,
    required bool useSplurgePass,
  })
  onSubmit;

  @override
  State<_CustomLogSheet> createState() => _CustomLogSheetState();
}

class _CustomLogSheetState extends State<_CustomLogSheet> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _amountCtrl = TextEditingController();
  SpendIntent _intent = SpendIntent.want;
  EmotionalTrigger _trigger = EmotionalTrigger.none;
  bool _useSplurge = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          22,
          18,
          22,
          20 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Quick-Log Expense',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: p.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  flex: 2,
                  child: TextField(
                    key: const Key('custom_log_title'),
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'What did you buy?',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    key: const Key('custom_log_amount'),
                    controller: _amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Amount (\$)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: <Widget>[
                ChoiceChip(
                  label: const Text('🥖 Need'),
                  selected: _intent == SpendIntent.need,
                  onSelected: (_) => setState(() => _intent = SpendIntent.need),
                ),
                ChoiceChip(
                  label: const Text('⭐ Want'),
                  selected: _intent == SpendIntent.want,
                  onSelected: (_) => setState(() => _intent = SpendIntent.want),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children:
                  <EmotionalTrigger>[
                    EmotionalTrigger.none,
                    EmotionalTrigger.convenience,
                    EmotionalTrigger.stress,
                    EmotionalTrigger.social,
                    EmotionalTrigger.boredom,
                  ].map((EmotionalTrigger t) {
                    return ChoiceChip(
                      label: Text(DashboardView._triggerLabel(t)),
                      selected: _trigger == t,
                      onSelected: (_) => setState(() => _trigger = t),
                    );
                  }).toList(),
            ),
            if (widget.remainingSplurgePasses > 0) ...<Widget>[
              const SizedBox(height: 10),
              Material(
                type: MaterialType.transparency,
                child: SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Use Splurge Pass (${widget.remainingSplurgePasses} left)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: p.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    'Guilt-free spend — exempt from Safe-to-Spend',
                    style: TextStyle(fontSize: 11, color: p.textMuted),
                  ),
                  value: _useSplurge,
                  onChanged: (bool v) => setState(() => _useSplurge = v),
                ),
              ),
            ],
            const SizedBox(height: 14),
            FilledButton(
              key: const Key('custom_log_submit'),
              onPressed: () {
                final parsed = double.tryParse(_amountCtrl.text.trim());
                if (parsed == null || parsed <= 0) return;
                widget.onSubmit(
                  title: _titleCtrl.text,
                  amountCents: (parsed * 100).round(),
                  intent: _intent,
                  trigger: _trigger,
                  useSplurgePass: _useSplurge,
                );
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('Save Expense'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
