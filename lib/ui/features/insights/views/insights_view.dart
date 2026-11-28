import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/recurring_subscription.dart';
import '../../../../domain/models/transaction_item.dart';
import '../../../../domain/services/spending_pattern_coach.dart';
import '../../../core/theme/app_theme.dart';
import '../../home/view_models/home_view_model.dart';

/// Insights, On-Device Pattern Coach, Subscription Vampire Radar,
/// and Viral Sunday Impulse Rescue Receipt screen.
class InsightsView extends StatelessWidget {
  const InsightsView({super.key, required this.viewModel, this.onOpenVault});

  final HomeViewModel viewModel;
  final VoidCallback? onOpenVault;

  static String _money(int cents, {String symbol = r'$'}) =>
      '$symbol${(cents / 100).toStringAsFixed(2)}';

  Future<void> _openAddSubscriptionSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddSubscriptionSheet(
        currencySymbol: viewModel.snapshot.settings.currencySymbol,
        onSave:
            ({
              required String name,
              required int amountCents,
              required RecurringCadence cadence,
            }) => viewModel.addSubscription(
              name: name,
              amountCents: amountCents,
              cadence: cadence,
            ),
      ),
    );
  }

  Future<void> _handleCoachAction(
    BuildContext context,
    CoachInsight insight,
  ) async {
    switch (insight.actionType) {
      case CoachActionType.enableWeekendBuffer:
        await viewModel.toggleWeekendBuffer(true);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Smart Weekend Buffer enabled (0.85x / 1.20x)!'),
            ),
          );
        }
      case CoachActionType.openVault:
      case CoachActionType.keepMomentum:
        onOpenVault?.call();
      case CoachActionType.auditSubscriptions:
        await _openAddSubscriptionSheet(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final state = viewModel.snapshot;
    final daily = viewModel.dailyBudget;
    final receipt = viewModel.sundayReceipt;
    final coachInsights = viewModel.coachInsights;
    final vampireSummary = viewModel.vampireSummary;
    final subs = viewModel.recurringSubscriptions;
    final sym = state.settings.currencySymbol;
    final triggers = viewModel.spendByTriggerCents.entries.toList()
      ..sort(
        (
          MapEntry<EmotionalTrigger, int> a,
          MapEntry<EmotionalTrigger, int> b,
        ) => b.value.compareTo(a.value),
      );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'INSIGHTS & RESCUE RECEIPT',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.0,
              color: p.accent,
            ),
          ),
          Semantics(
            header: true,
            child: Text(
              'Your Mindful Pulse',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: p.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Thermal Paper Sunday Impulse Rescue Receipt Card
          Container(
            key: const Key('sunday_receipt_card'),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: p.surfaceElevated,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: p.accent.withValues(alpha: 0.45)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  '🧾 SUNDAY IMPULSE RESCUE RECEIPT',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                    color: p.accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  receipt.spendingArchetype,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
                const Divider(height: 24),
                _ReceiptRow(
                  label: 'Items Resisted',
                  value: '${receipt.itemsResistedCount}',
                  palette: p,
                ),
                _ReceiptRow(
                  label: 'Total Rescued',
                  value: _money(receipt.totalRescuedCents, symbol: sym),
                  palette: p,
                  highlight: true,
                ),
                _ReceiptRow(
                  label: 'Check-In Streak',
                  value: '🔥 ${receipt.checkInStreakDays} day(s)',
                  palette: p,
                ),
                _ReceiptRow(
                  label: 'Dream Goal Funded',
                  value:
                      '${receipt.dreamGoal.emoji} ${(receipt.dreamGoal.progress * 100).round()}%',
                  palette: p,
                ),
                const Divider(height: 24),
                FilledButton.icon(
                  key: const Key('share_receipt_btn'),
                  onPressed: () async {
                    final text = receipt.toShareableText(currencySymbol: sym);
                    await Clipboard.setData(ClipboardData(text: text));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Impulse Rescue Receipt copied — ready for IG Stories / TikTok!',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.share, size: 18),
                  label: const Text('Copy & Share Receipt'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Need vs Want Pulse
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
                  'Monthly Need vs. Want Balance',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: 1.0 - daily.monthWantRatio,
                    minHeight: 10,
                    backgroundColor: p.vaultSoft,
                    valueColor: AlwaysStoppedAnimation<Color>(p.accent),
                    semanticsLabel: 'Monthly Needs versus Wants balance',
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        '🥖 Needs: ${_money(daily.monthNeedCents, symbol: sym)}',
                        style: TextStyle(fontSize: 12, color: p.textMuted),
                      ),
                    ),
                    Text(
                      '⭐ Wants: ${_money(daily.monthWantCents, symbol: sym)}',
                      style: TextStyle(fontSize: 12, color: p.textMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // On-Device Spending Pattern Coach
          Container(
            key: const Key('pattern_coach_card'),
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
                  'ON-DEVICE PATTERN COACH • 100% PRIVATE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: p.accent,
                  ),
                ),
                const SizedBox(height: 10),
                for (final insight in coachInsights)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      key: Key('coach_insight_${insight.id}'),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: p.surfaceElevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: p.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '${insight.emoji} ${insight.title}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: p.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            insight.message,
                            style: TextStyle(fontSize: 12, color: p.textMuted),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton(
                            key: Key('coach_action_${insight.id}'),
                            onPressed: () =>
                                _handleCoachAction(context, insight),
                            child: Text(insight.actionLabel),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Subscription Vampire Radar
          Container(
            key: const Key('vampire_radar_card'),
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
                        '🧛 Subscription Vampire Radar',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '${_money(vampireSummary.activeMonthlyTotalCents, symbol: sym)}/mo',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: p.vaultAccent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  vampireSummary.activeCount == 0
                      ? 'Track recurring apps & boxes to see their true annual Dream Goal cost.'
                      : '${vampireSummary.activeCount} active (${_money(vampireSummary.activeAnnualTotalCents, symbol: sym)}/yr = ${vampireSummary.goalPercentCoveredByActive(state.settings.dreamGoal)}% of ${state.settings.dreamGoal.title})'
                            '${vampireSummary.slayedAnnualSavingsCents > 0 ? ' • Slayed: ${_money(vampireSummary.slayedAnnualSavingsCents, symbol: sym)}/yr saved!' : ''}',
                  style: TextStyle(fontSize: 12, color: p.textMuted),
                ),
                const SizedBox(height: 10),
                for (final sub in subs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      key: Key('vampire_sub_${sub.id}'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: p.surfaceElevated,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: sub.isActive
                              ? p.borderSubtle
                              : p.accent.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  sub.isActive ? sub.name : '✅ ${sub.name}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: p.textPrimary,
                                    decoration: sub.isActive
                                        ? null
                                        : TextDecoration.lineThrough,
                                  ),
                                ),
                                Text(
                                  '${_money(sub.amountCents, symbol: sym)} ${sub.cadence.displayLabel.toLowerCase()} • ${_money(sub.annualizedCostCents, symbol: sym)}/yr',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: p.textMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton(
                            key: Key('vampire_toggle_${sub.id}'),
                            onPressed: () =>
                                viewModel.toggleSubscriptionSlayed(sub.id),
                            child: Text(sub.isActive ? 'Slay' : 'Restore'),
                          ),
                        ],
                      ),
                    ),
                  ),
                FilledButton.icon(
                  key: const Key('vampire_add_btn'),
                  onPressed: () => _openAddSubscriptionSheet(context),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Track Recurring Subscription'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Emotional Triggers Breakdown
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
                  'Top Spending Triggers This Month',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                if (triggers.isEmpty)
                  Text(
                    'Log a few quick chips or resolve Vault items to uncover your trigger patterns.',
                    style: TextStyle(fontSize: 12, color: p.textMuted),
                  )
                else
                  for (final entry in triggers.take(4))
                    MergeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                entry.key.displayLabel,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: p.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              _money(entry.value, symbol: sym),
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: p.vaultAccent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AddSubscriptionSheet extends StatefulWidget {
  const _AddSubscriptionSheet({
    required this.currencySymbol,
    required this.onSave,
  });

  final String currencySymbol;
  final Future<void> Function({
    required String name,
    required int amountCents,
    required RecurringCadence cadence,
  })
  onSave;

  @override
  State<_AddSubscriptionSheet> createState() => _AddSubscriptionSheetState();
}

class _AddSubscriptionSheetState extends State<_AddSubscriptionSheet> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController(
    text: '14.99',
  );
  RecurringCadence _cadence = RecurringCadence.monthly;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Track Recurring Subscription',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: p.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('vampire_name_field'),
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Service Name',
              hintText: 'e.g., Streaming Bundle, Box Club',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const Key('vampire_price_field'),
            controller: _priceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Amount (${widget.currencySymbol})',
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: RecurringCadence.values.map((RecurringCadence c) {
              return ChoiceChip(
                label: Text(c.displayLabel),
                selected: _cadence == c,
                onSelected: (_) => setState(() => _cadence = c),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          FilledButton(
            key: const Key('vampire_save_btn'),
            onPressed: () async {
              final parsed =
                  double.tryParse(_priceController.text.trim()) ?? 14.99;
              final cents = (parsed * 100).round().clamp(100, 10000000);
              await widget.onSave(
                name: _nameController.text,
                amountCents: cents,
                cadence: _cadence,
              );
              if (context.mounted) Navigator.of(context).pop();
            },
            child: const Text('Add to Vampire Radar'),
          ),
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.value,
    required this.palette,
    this.highlight = false,
  });

  final String label;
  final String value;
  final MindSpendPalette palette;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: palette.textMuted),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: highlight ? 16 : 13,
              fontWeight: FontWeight.w800,
              color: highlight ? palette.accent : palette.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
