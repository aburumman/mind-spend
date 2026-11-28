import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/impulse_item.dart';
import '../../../../domain/models/transaction_item.dart';
import '../../../core/theme/app_theme.dart';
import '../../home/view_models/home_view_model.dart';

/// 24h/48h/72h Cooling-Off Vault with Vault Buddy voting & Skip-and-Save
/// Dream Goal funding.
class ImpulseVaultView extends StatelessWidget {
  const ImpulseVaultView({super.key, required this.viewModel});

  final HomeViewModel viewModel;

  static String _money(int cents, {String symbol = r'$'}) =>
      '$symbol${(cents / 100).toStringAsFixed(2)}';

  Future<void> _showParkSheet(BuildContext context) async {
    final p = context.palette;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (BuildContext sheetCtx) {
        return _ParkTemptationSheet(
          onSubmit:
              ({
                required String title,
                required int priceCents,
                required int cooldownHours,
                required EmotionalTrigger trigger,
                required bool sharedWithBuddy,
              }) async {
                await viewModel.parkTemptation(
                  title: title,
                  priceCents: priceCents,
                  cooldownHours: cooldownHours,
                  trigger: trigger,
                  sharedWithBuddy: sharedWithBuddy,
                );
                if (sheetCtx.mounted) Navigator.of(sheetCtx).pop();
              },
        );
      },
    );
  }

  Future<void> _showShareLinkSheet(BuildContext context) async {
    final p = context.palette;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: p.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (BuildContext sheetCtx) {
        return _ShareLinkSheet(
          onSubmit: (String rawText) async {
            await viewModel.parkFromSharedLink(rawText);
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
    final sym = state.settings.currencySymbol;
    final active = viewModel.activeVaultItems;
    final rescued = viewModel.rescuedVaultItems;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'COOLING-OFF VAULT',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: p.vaultAccent,
                      ),
                    ),
                    Text(
                      '${_money(state.habitState.totalRescuedCents, symbol: sym)} Rescued',
                      key: const Key('vault_total_rescued'),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                key: const Key('vault_paste_link_btn'),
                onPressed: () => _showShareLinkSheet(context),
                icon: const Icon(Icons.link, size: 18),
                label: const Text('Link'),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                key: const Key('vault_add_btn'),
                onPressed: () => _showParkSheet(context),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Park'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (active.isEmpty)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: p.surfaceCard,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: p.borderSubtle),
              ),
              child: Column(
                children: <Widget>[
                  const Text('⏳', style: TextStyle(fontSize: 32)),
                  const SizedBox(height: 8),
                  Text(
                    'Vault is clear',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Next time you feel tempted online, park it here for 24 hours.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: p.textMuted),
                  ),
                ],
              ),
            )
          else
            for (final item in active)
              _ActiveVaultCard(
                item: item,
                now: viewModel.now,
                currencySymbol: sym,
                palette: p,
                onBuddyVote: (BuddyVote vote) =>
                    viewModel.recordBuddyVote(item.id, vote),
                onCopyBuddyLink: () async {
                  final uri = viewModel.buddyVoteShareUri(item);
                  await Clipboard.setData(ClipboardData(text: uri.toString()));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Vault Buddy vote link copied: $uri'),
                      ),
                    );
                  }
                },
                onSkipAndSave: () =>
                    viewModel.resolveVaultItem(item.id, skipAndSave: true),
                onBuyMindfully: () =>
                    viewModel.resolveVaultItem(item.id, skipAndSave: false),
              ),
          if (rescued.isNotEmpty) ...<Widget>[
            const SizedBox(height: 18),
            Text(
              'Resisted & Rescued (${rescued.length})',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: p.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            for (final item in rescued)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: p.surfaceCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: p.borderSubtle),
                ),
                child: Row(
                  children: <Widget>[
                    const Text('🎉', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '+${_money(item.priceCents, symbol: sym)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: p.accent,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _ActiveVaultCard extends StatelessWidget {
  const _ActiveVaultCard({
    required this.item,
    required this.now,
    required this.currencySymbol,
    required this.palette,
    required this.onBuddyVote,
    required this.onCopyBuddyLink,
    required this.onSkipAndSave,
    required this.onBuyMindfully,
  });

  final ImpulseItem item;
  final DateTime now;
  final String currencySymbol;
  final MindSpendPalette palette;
  final ValueChanged<BuddyVote> onBuddyVote;
  final VoidCallback onCopyBuddyLink;
  final VoidCallback onSkipAndSave;
  final VoidCallback onBuyMindfully;

  @override
  Widget build(BuildContext context) {
    final remaining = item.remainingAt(now);
    final timerLabel = remaining == Duration.zero
        ? '✅ Cooldown complete!'
        : '⏳ ${remaining.inHours}h ${remaining.inMinutes % 60}m cooling off';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.vaultAccent.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      timerLabel,
                      semanticsLabel: remaining == Duration.zero
                          ? 'Cooldown complete'
                          : '${remaining.inHours} hours ${remaining.inMinutes % 60} minutes cooling off',
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.vaultAccent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$currencySymbol${(item.priceCents / 100).toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: palette.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Vault Buddy Accountability Strip
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: palette.vaultSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.buddyVote == BuddyVote.none
                      ? '👯 Vault Buddy Vote (Preview)'
                      : item.buddyVote == BuddyVote.talkOutOfIt
                      ? '🔥 Buddy voted: Talk You Out of It!'
                      : '✅ Buddy voted: Actually Worth It',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: palette.vaultAccent,
                  ),
                ),
                if (item.buddyVote == BuddyVote.none) ...<Widget>[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: <Widget>[
                      ActionChip(
                        key: Key('buddy_talk_out_${item.id}'),
                        label: const Text('🔥 Talk Me Out'),
                        onPressed: () => onBuddyVote(BuddyVote.talkOutOfIt),
                      ),
                      ActionChip(
                        label: const Text('✅ Worth It'),
                        onPressed: () => onBuddyVote(BuddyVote.worthIt),
                      ),
                      ActionChip(
                        key: Key('buddy_copy_link_${item.id}'),
                        label: const Text('🔗 Copy Buddy Link'),
                        onPressed: onCopyBuddyLink,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: Semantics(
                  label: 'Skip and save ${item.title}',
                  child: FilledButton(
                    key: Key('vault_skip_${item.id}'),
                    onPressed: onSkipAndSave,
                    child: const Text('🎉 Skip & Save'),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                label: 'Buy ${item.title} mindfully',
                child: OutlinedButton(
                  key: Key('vault_buy_${item.id}'),
                  onPressed: onBuyMindfully,
                  child: const Text('Buy Mindfully'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ParkTemptationSheet extends StatefulWidget {
  const _ParkTemptationSheet({required this.onSubmit});

  final Future<void> Function({
    required String title,
    required int priceCents,
    required int cooldownHours,
    required EmotionalTrigger trigger,
    required bool sharedWithBuddy,
  })
  onSubmit;

  @override
  State<_ParkTemptationSheet> createState() => _ParkTemptationSheetState();
}

class _ParkTemptationSheetState extends State<_ParkTemptationSheet> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _priceCtrl = TextEditingController();
  int _cooldownHours = 24;
  EmotionalTrigger _trigger = EmotionalTrigger.lateNightScroll;
  bool _shareWithBuddy = true;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _priceCtrl.dispose();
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
              'Park a Temptation',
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
                    key: const Key('vault_park_title'),
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Item tempting you',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    key: const Key('vault_park_price'),
                    controller: _priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Price (\$)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: <int>[24, 48, 72].map((int hrs) {
                return ChoiceChip(
                  label: Text('${hrs}h Cool-Off'),
                  selected: _cooldownHours == hrs,
                  onSelected: (_) => setState(() => _cooldownHours = hrs),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children:
                  <EmotionalTrigger>[
                    EmotionalTrigger.lateNightScroll,
                    EmotionalTrigger.saleFomo,
                    EmotionalTrigger.boredom,
                    EmotionalTrigger.stress,
                  ].map((EmotionalTrigger t) {
                    return ChoiceChip(
                      label: Text(t.displayLabel),
                      selected: _trigger == t,
                      onSelected: (_) => setState(() => _trigger = t),
                    );
                  }).toList(),
            ),
            const SizedBox(height: 10),
            Material(
              type: MaterialType.transparency,
              child: SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Ask Vault Buddy to Vote',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: p.textPrimary,
                  ),
                ),
                subtitle: Text(
                  'Buddy sees only this item — never your balances',
                  style: TextStyle(fontSize: 11, color: p.textMuted),
                ),
                value: _shareWithBuddy,
                onChanged: (bool v) => setState(() => _shareWithBuddy = v),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('vault_park_submit'),
              onPressed: () {
                final parsed = double.tryParse(_priceCtrl.text.trim());
                if (parsed == null || parsed <= 0) return;
                widget.onSubmit(
                  title: _titleCtrl.text,
                  priceCents: (parsed * 100).round(),
                  cooldownHours: _cooldownHours,
                  trigger: _trigger,
                  sharedWithBuddy: _shareWithBuddy,
                );
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('⏳ Park in Vault'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareLinkSheet extends StatefulWidget {
  const _ShareLinkSheet({required this.onSubmit});

  final Future<void> Function(String rawText) onSubmit;

  @override
  State<_ShareLinkSheet> createState() => _ShareLinkSheetState();
}

class _ShareLinkSheetState extends State<_ShareLinkSheet> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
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
              'Share-to-Vault Link Parser',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: p.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Paste any Amazon, TikTok Shop, or browser share text — we auto-extract the item name, price, and URL.',
              style: TextStyle(fontSize: 12, color: p.textMuted),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('share_link_input'),
              controller: _controller,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Shared text or product URL',
                hintText:
                    'e.g. Sony Headphones \$349 https://www.amazon.com/dp/...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton(
              key: const Key('share_link_submit'),
              onPressed: () {
                final text = _controller.text.trim();
                if (text.isEmpty) return;
                widget.onSubmit(text);
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('⏳ Parse & Park in 24h Vault'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
