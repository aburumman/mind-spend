import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/transaction_item.dart';
import '../../../core/theme/app_theme.dart';
import '../../home/view_models/home_view_model.dart';

/// Insights & Viral Sunday Impulse Rescue Receipt screen.
class InsightsView extends StatelessWidget {
  const InsightsView({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  static String _money(int cents, {String symbol = r'$'}) =>
      '$symbol${(cents / 100).toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final state = viewModel.snapshot;
    final daily = viewModel.dailyBudget;
    final receipt = viewModel.sundayReceipt;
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
