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
        ],
      ),
    );
  }
}
