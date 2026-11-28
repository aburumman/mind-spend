import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/budget_settings.dart';
import '../../../../domain/models/founding_wave.dart';
import '../../../core/theme/app_theme.dart';
import '../../home/view_models/home_view_model.dart';
import '../../onboarding/view_models/onboarding_view_model.dart';

/// Settings screen: 4-Theme Studio, Daily Allowance & Weekend Buffer controls,
/// Dream Goal switcher, and Founding Wave membership status.
class SettingsView extends StatelessWidget {
  const SettingsView({
    super.key,
    required this.viewModel,
    required this.themeController,
  });

  final HomeViewModel viewModel;
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final state = viewModel.snapshot;
    final settings = state.settings;
    final sub = state.subscription;
    final dailyDollars = (settings.dailyTargetCents / 100).round();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'SETTINGS & THEME STUDIO',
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
              'Personalize MindSpend',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: p.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 4-Theme Studio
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
                  'Theme Studio (${themeController.currentSpec.name})',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: AppThemeEngine.allSpecs.map((AppThemeSpec spec) {
                    return ChoiceChip(
                      label: Text('${spec.emoji} ${spec.name}'),
                      selected: spec.id == themeController.currentTheme,
                      onSelected: (_) => themeController.selectTheme(spec.id),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Daily Budget & Smart Weekend Buffer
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
                        'Daily Safe-to-Spend Target',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '\$$dailyDollars/day',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: p.accent,
                      ),
                    ),
                  ],
                ),
                Semantics(
                  label: 'Daily Safe-to-Spend Target',
                  child: Slider(
                    value: dailyDollars.toDouble().clamp(15, 200),
                    min: 15,
                    max: 200,
                    divisions: 37,
                    label: '\$$dailyDollars/day',
                    semanticFormatterCallback: (double v) =>
                        '\$${v.round()} per day',
                    activeColor: p.accent,
                    onChanged: (double v) =>
                        viewModel.updateDailyTargetCents(v.round() * 100),
                  ),
                ),
                Material(
                  type: MaterialType.transparency,
                  child: SwitchListTile.adaptive(
                    key: const Key('settings_weekend_buffer_switch'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      'Smart Weekend Buffer',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      '0.85x Mon–Thu, 1.20x Fri–Sun (exact weekly total)',
                      style: TextStyle(fontSize: 11, color: p.textMuted),
                    ),
                    value: settings.weekendBufferEnabled,
                    onChanged: viewModel.toggleWeekendBuffer,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Dream Goal Switcher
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
                  'Dream Goal Anchor',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: OnboardingViewModel.presetGoals.map((
                    DreamGoal preset,
                  ) {
                    final selected = settings.dreamGoal.id == preset.id;
                    return ChoiceChip(
                      label: Text('${preset.emoji} ${preset.title}'),
                      selected: selected,
                      onSelected: (_) => viewModel.updateDreamGoal(
                        preset.copyWith(
                          savedAmountCents: settings.dreamGoal.savedAmountCents,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Founding Wave Membership Card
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
                Text(
                  sub.isPro
                      ? '🔥 WAVE ${sub.waveNumber} FOUNDING MEMBER'
                      : 'FREE CORE PLAN',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: p.accent,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  sub.isPro
                      ? '${sub.wavePlan.displayName} • ${sub.goldenTicketsRemaining} Golden Ticket(s) left'
                      : 'Lock Wave 1: 60 Days Free → \$2/mo (or \$19/yr) forever',
                  style: TextStyle(fontSize: 13, color: p.textPrimary),
                ),
                if (!sub.isPro) ...<Widget>[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      FilledButton(
                        key: const Key('settings_upgrade_wave1_btn'),
                        onPressed: () => viewModel.upgradeToWave(
                          wave: FoundingWavePricing.wave1,
                        ),
                        child: const Text('Claim 60 Days Free (Wave 1)'),
                      ),
                      OutlinedButton(
                        key: const Key('settings_stripe_web_btn'),
                        onPressed: () => viewModel.openStripeWaveCheckout(
                          wave: FoundingWavePricing.wave1,
                        ),
                        child: const Text('Web Checkout'),
                      ),
                    ],
                  ),
                ] else ...<Widget>[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      if (sub.goldenTicketsRemaining > 0)
                        FilledButton.icon(
                          key: const Key('settings_share_ticket_btn'),
                          onPressed: () async {
                            final uri = await viewModel
                                .claimAndBuildGoldenTicketUri();
                            await Clipboard.setData(
                              ClipboardData(text: uri.toString()),
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Golden Ticket link copied: $uri',
                                  ),
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.card_giftcard, size: 18),
                          label: const Text('Copy Golden Ticket'),
                        ),
                      OutlinedButton(
                        key: const Key('settings_manage_plan_btn'),
                        onPressed: viewModel.openManageSubscription,
                        child: const Text('Manage Plan'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 14),

          // MindSpend Duo Accountability Partner Card
          Container(
            key: const Key('settings_duo_card'),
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
                  'MINDSPEND DUO • SHARED ACCOUNTABILITY',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: p.accent,
                  ),
                ),
                const SizedBox(height: 6),
                if (state.duoPartner == null) ...<Widget>[
                  Text(
                    'Pair a partner or accountability buddy to share Vault votes and Dream Goal milestones — zero bank logins required.',
                    style: TextStyle(fontSize: 13, color: p.textMuted),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.icon(
                    key: const Key('settings_pair_duo_btn'),
                    onPressed: () => _openPairDuoSheet(context),
                    icon: const Icon(Icons.favorite_outline, size: 18),
                    label: const Text('Pair Duo Partner'),
                  ),
                ] else ...<Widget>[
                  Text(
                    '🤝 Paired with ${state.duoPartner!.name}',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Invite Code: ${state.duoPartner!.inviteCode}',
                    style: TextStyle(fontSize: 12, color: p.textMuted),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      FilledButton.icon(
                        key: const Key('settings_copy_duo_code_btn'),
                        onPressed: () async {
                          final code = state.duoPartner!.inviteCode;
                          await Clipboard.setData(ClipboardData(text: code));
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Duo invite code copied: $code'),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.copy, size: 18),
                        label: const Text('Copy Duo Code'),
                      ),
                      OutlinedButton(
                        key: const Key('settings_unpair_duo_btn'),
                        onPressed: viewModel.unpairDuoPartner,
                        child: const Text('Unpair'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Zero-Trust Encrypted Portable Backup Card
          Container(
            key: const Key('settings_backup_card'),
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
                  'ENCRYPTED LOCAL BACKUP',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: p.accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Export a passphrase-encrypted MSBK1 backup for iCloud, Google Drive, or offline safekeeping — your data stays 100% yours.',
                  style: TextStyle(fontSize: 13, color: p.textMuted),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  key: const Key('settings_open_backup_btn'),
                  onPressed: () => _openBackupSheet(context),
                  icon: const Icon(Icons.lock_outline, size: 18),
                  label: const Text('Export / Restore Encrypted Backup'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openPairDuoSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _PairDuoPartnerSheet(
        onPair: (String name) => viewModel.pairDuoPartner(name),
      ),
    );
  }

  Future<void> _openBackupSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _EncryptedBackupSheet(
        onExport: viewModel.exportEncryptedBackup,
        onImport: (String encoded, String passphrase) async {
          await viewModel.importEncryptedBackup(encoded, passphrase);
          themeController.selectTheme(viewModel.snapshot.themeId);
        },
      ),
    );
  }
}

class _PairDuoPartnerSheet extends StatefulWidget {
  const _PairDuoPartnerSheet({required this.onPair});

  final Future<void> Function(String name) onPair;

  @override
  State<_PairDuoPartnerSheet> createState() => _PairDuoPartnerSheetState();
}

class _PairDuoPartnerSheetState extends State<_PairDuoPartnerSheet> {
  final TextEditingController _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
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
            'Pair MindSpend Duo Partner',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: p.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('duo_partner_name_field'),
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Partner or Buddy Name',
              hintText: 'e.g., Alex',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            key: const Key('duo_partner_confirm_btn'),
            onPressed: () async {
              await widget.onPair(_nameController.text);
              if (context.mounted) Navigator.of(context).pop();
            },
            child: const Text('Generate Duo Invite Code'),
          ),
        ],
      ),
    );
  }
}

class _EncryptedBackupSheet extends StatefulWidget {
  const _EncryptedBackupSheet({required this.onExport, required this.onImport});

  final String Function(String passphrase) onExport;
  final Future<void> Function(String encoded, String passphrase) onImport;

  @override
  State<_EncryptedBackupSheet> createState() => _EncryptedBackupSheetState();
}

class _EncryptedBackupSheetState extends State<_EncryptedBackupSheet> {
  final TextEditingController _passphraseController = TextEditingController();
  final TextEditingController _payloadController = TextEditingController();
  String? _statusMessage;
  bool _isError = false;

  @override
  void dispose() {
    _passphraseController.dispose();
    _payloadController.dispose();
    super.dispose();
  }

  Future<void> _handleExport() async {
    try {
      final exported = widget.onExport(_passphraseController.text);
      setState(() {
        _payloadController.text = exported;
        _isError = false;
        _statusMessage = 'Encrypted MSBK1 backup generated & copied!';
      });
      await Clipboard.setData(ClipboardData(text: exported));
    } on ArgumentError catch (e) {
      setState(() {
        _isError = true;
        _statusMessage =
            e.message?.toString() ?? 'Enter at least 4 characters.';
      });
    }
  }

  Future<void> _handleImport() async {
    try {
      await widget.onImport(
        _payloadController.text,
        _passphraseController.text,
      );
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Encrypted MindSpend backup restored!')),
        );
      }
    } on FormatException catch (e) {
      setState(() {
        _isError = true;
        _statusMessage = e.message;
      });
    }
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
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Encrypted Local Backup',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: p.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('backup_passphrase_field'),
              controller: _passphraseController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Backup Passphrase (min 4 chars)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('backup_payload_field'),
              controller: _payloadController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Encrypted MSBK1 Payload',
                hintText:
                    'Generated automatically on Export, or paste to Restore',
                border: OutlineInputBorder(),
              ),
            ),
            if (_statusMessage != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                _statusMessage!,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _isError ? p.warningAccent : p.accent,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                FilledButton(
                  key: const Key('backup_export_btn'),
                  onPressed: _handleExport,
                  child: const Text('Encrypt & Copy'),
                ),
                OutlinedButton(
                  key: const Key('backup_import_btn'),
                  onPressed: _handleImport,
                  child: const Text('Decrypt & Restore'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
