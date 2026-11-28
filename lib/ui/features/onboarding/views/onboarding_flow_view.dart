import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/services/subscription_service.dart';
import '../../../../domain/models/budget_settings.dart';
import '../../../../domain/models/founding_wave.dart';
import '../../../core/theme/app_theme.dart';
import '../view_models/onboarding_view_model.dart';

/// Complete v2.5 Sub-90s Guest Onboarding & Founding Wave Paywall View.
class OnboardingFlowView extends StatefulWidget {
  const OnboardingFlowView({
    super.key,
    required this.viewModel,
    required this.onCompleted,
  });

  final OnboardingViewModel viewModel;
  final VoidCallback onCompleted;

  @override
  State<OnboardingFlowView> createState() => _OnboardingFlowViewState();
}

class _OnboardingFlowViewState extends State<OnboardingFlowView> {
  late final TextEditingController _itemTitleController;
  late final TextEditingController _itemPriceController;

  OnboardingViewModel get _vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _itemTitleController = TextEditingController(text: _vm.firstItemTitle);
    _itemPriceController = TextEditingController(
      text: (_vm.firstItemPriceCents / 100).round().toString(),
    );
  }

  @override
  void dispose() {
    _itemTitleController.dispose();
    _itemPriceController.dispose();
    super.dispose();
  }

  Future<void> _claimTrial() async {
    await _vm.claimFoundingWaveTrial();
    if (mounted) widget.onCompleted();
  }

  Future<void> _continueFree() async {
    await _vm.continueFreeWithQuest();
    if (mounted) widget.onCompleted();
  }

  Future<void> _showWaveLockSheet(BuildContext context) async {
    final p = context.palette;
    final wave = _vm.activeWave;
    final monthlyDollars = _formatDollars(wave.monthlyPriceCents);

    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: p.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (BuildContext sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'LOCK YOUR FOUNDING RATE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: p.warningAccent,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${wave.trialDays} Days Free — Zero Risk',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Once Wave ${wave.waveNumber} fills, the locked $monthlyDollars/mo '
                  'rate closes forever. Claim your free trial now, or start our '
                  'Free 3-Day "\$100 Rescue" Quest.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: p.textMuted),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () => Navigator.of(sheetCtx).pop('claim'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      'Claim ${wave.trialDays} Days Free ($monthlyDollars/mo Locked)',
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(sheetCtx).pop('free'),
                  child: Text(
                    'Continue Free → Start 3-Day Quest',
                    style: TextStyle(
                      color: p.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (action == 'claim') {
      await _claimTrial();
    } else if (action == 'free') {
      await _continueFree();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return ListenableBuilder(
      listenable: _vm,
      builder: (BuildContext context, _) {
        return Scaffold(
          backgroundColor: p.canvas,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  children: <Widget>[
                    if (_vm.step > 0) _buildProgressHeader(p),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
                        child: _buildCurrentStep(context, p),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProgressHeader(MindSpendPalette p) {
    final progress = _vm.step / OnboardingViewModel.totalProgressSteps;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 22, 4),
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              TextButton.icon(
                onPressed: _vm.previousStep,
                icon: Icon(Icons.chevron_left, color: p.textMuted),
                label: Text(
                  'Back',
                  style: TextStyle(
                    color: p.textMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Semantics(
                container: true,
                liveRegion: true,
                child: Text(
                  'Step ${_vm.step} of ${OnboardingViewModel.totalProgressSteps}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: p.accent,
                  ),
                ),
              ),
            ],
          ),
          ExcludeSemantics(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 5,
                backgroundColor: p.borderSubtle,
                valueColor: AlwaysStoppedAnimation<Color>(p.accent),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentStep(BuildContext context, MindSpendPalette p) {
    return switch (_vm.step) {
      0 => _buildGuestWelcomeStep(p),
      1 => _buildDiagnosisStep(p),
      2 => _buildLeakAndGoalStep(p),
      3 => _buildSmartPresetsStep(p),
      4 => _buildParkRealTemptationStep(p),
      5 => _buildNotificationPrimingStep(p),
      6 => _buildCommitmentPledgeStep(p),
      _ => _buildFoundingWavePaywallStep(context, p),
    };
  }

  Widget _buildGuestWelcomeStep(MindSpendPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: 16),
        Center(
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: p.accentSoft,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: p.accent.withValues(alpha: 0.4)),
            ),
            alignment: Alignment.center,
            child: const Text('🛡️', style: TextStyle(fontSize: 32)),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'GUEST MODE • ZERO LOGIN • ZERO BANK SYNC',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
            color: p.accent,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Pause impulse buys.\nKeep what makes you happy.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            height: 1.15,
            fontWeight: FontWeight.w800,
            color: p.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'In under 90 seconds, park your first real temptation and get one calm daily Safe-to-Spend number.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: p.textMuted),
        ),
        const SizedBox(height: 22),
        _InfoRowCard(
          emoji: '⚡',
          title: 'Start Anonymously in 1 Tap',
          subtitle: 'No email, no password, no bank credentials.',
          palette: p,
        ),
        const SizedBox(height: 10),
        _InfoRowCard(
          emoji: '⏳',
          title: '24-Hour Cooling-Off Vault',
          subtitle: '74% of online urges disappear once you sleep on them.',
          palette: p,
        ),
        const SizedBox(height: 10),
        _InfoRowCard(
          emoji: '🔥',
          title: 'Zero-Shame Forgiving Streaks',
          subtitle: 'Auto-smoothing recovery + 2 guilt-free Splurge Passes/mo.',
          palette: p,
        ),
        const SizedBox(height: 26),
        FilledButton(
          key: const Key('onboarding_start_btn'),
          onPressed: _vm.nextStep,
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('Build My Plan in 60s →'),
          ),
        ),
      ],
    );
  }

  Widget _buildDiagnosisStep(MindSpendPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _StepHeading(
          eyebrow: 'QUICK DIAGNOSIS • 1-TAP',
          title: 'Where do impulse buys sneak up on you?',
          palette: p,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: TemptationFocus.values.map((TemptationFocus focus) {
            final selected = _vm.temptationFocus == focus;
            return SizedBox(
              width: 196,
              child: _SelectableCard(
                selected: selected,
                palette: p,
                onTap: () => _vm.selectTemptationFocus(focus),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(focus.emoji, style: const TextStyle(fontSize: 20)),
                    const SizedBox(height: 6),
                    Text(
                      focus.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: p.textPrimary,
                      ),
                    ),
                    Text(
                      focus.subtitle,
                      style: TextStyle(fontSize: 11, color: p.textMuted),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        Text(
          'When is your biggest Danger Zone?',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: p.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: DangerZoneWindow.values.map((DangerZoneWindow w) {
            return ChoiceChip(
              label: Text('${w.emoji} ${w.label}'),
              selected: _vm.dangerZone == w,
              onSelected: (_) => _vm.selectDangerZone(w),
            );
          }).toList(),
        ),
        const SizedBox(height: 26),
        FilledButton(
          key: const Key('onboarding_step1_next'),
          onPressed: _vm.nextStep,
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('See My Hidden Leak →'),
          ),
        ),
      ],
    );
  }

  Widget _buildLeakAndGoalStep(MindSpendPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _StepHeading(
          eyebrow: 'COST OF INACTION + OPPORTUNITY REFRAME',
          title: 'Your Annual Impulse Leak',
          palette: p,
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: p.warningSoft,
            border: Border.all(color: p.warningAccent.withValues(alpha: 0.45)),
          ),
          child: Column(
            children: <Widget>[
              Text(
                'QUIETLY LEAKED PER YEAR',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: p.warningAccent,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '\$${_vm.annualLeakDollars}/yr',
                key: const Key('annual_leak_value'),
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: p.textPrimary,
                ),
              ),
              Text(
                '≈ ${_vm.annualLifeHoursCost} work hours every year',
                style: TextStyle(fontSize: 13, color: p.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: p.surfaceCard,
            border: Border.all(color: p.borderSubtle),
          ),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Avg impulse spend / week',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '\$${_vm.weeklyImpulseDollars}/wk',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: p.accent,
                    ),
                  ),
                ],
              ),
              Semantics(
                label: 'Average impulse spend per week',
                child: Slider(
                  value: _vm.weeklyImpulseDollars.toDouble(),
                  min: 15,
                  max: 150,
                  divisions: 27,
                  label: '\$${_vm.weeklyImpulseDollars}/wk',
                  semanticFormatterCallback: (double v) =>
                      '\$${v.round()} per week',
                  activeColor: p.accent,
                  onChanged: (double v) =>
                      _vm.setWeeklyImpulseDollars(v.round()),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'What should that \$${_vm.projectedAnnualRescueDollars} rescue fund?',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: p.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: OnboardingViewModel.presetGoals.map((DreamGoal goal) {
            return ChoiceChip(
              label: Text('${goal.emoji} ${goal.title}'),
              selected: _vm.selectedGoal.id == goal.id,
              onSelected: (_) => _vm.selectGoal(goal),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('onboarding_step2_next'),
          onPressed: _vm.nextStep,
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text("Let's Rescue This Money →"),
          ),
        ),
      ],
    );
  }

  Widget _buildSmartPresetsStep(MindSpendPalette p) {
    const presets = <(String, String, int, bool)>[
      (
        '🌿 Chill Saver',
        'Tighter guardrail for fast goal progress',
        3000,
        false,
      ),
      (
        '⭐ Balanced Guardrail',
        'Room for coffee & lunches without guilt',
        5000,
        true,
      ),
      (
        '✨ Flexible Lifestyle',
        'Higher daily headroom + weekend buffer',
        7500,
        false,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _StepHeading(
          eyebrow: 'ZERO SPREADSHEET SETUP',
          title: 'Pick your calm Daily Safe-to-Spend',
          subtitle: 'Skip income & rent forms. Adjust anytime in Settings.',
          palette: p,
        ),
        const SizedBox(height: 16),
        for (final preset in presets) ...<Widget>[
          _SelectableCard(
            selected: _vm.dailyTargetCents == preset.$3,
            palette: p,
            onTap: () => _vm.selectDailyPresetCents(preset.$3),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(
                            preset.$1,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: p.textPrimary,
                            ),
                          ),
                          if (preset.$4)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: p.accentSoft,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Recommended',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: p.accent,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        preset.$2,
                        style: TextStyle(fontSize: 12, color: p.textMuted),
                      ),
                    ],
                  ),
                ),
                Text(
                  '\$${preset.$3 ~/ 100}/d',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: _vm.dailyTargetCents == preset.$3
                        ? p.accent
                        : p.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('onboarding_step3_next'),
          onPressed: _vm.nextStep,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text('Lock In \$${_vm.dailyTargetCents ~/ 100}/day →'),
          ),
        ),
      ],
    );
  }

  Widget _buildParkRealTemptationStep(MindSpendPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _StepHeading(
          eyebrow: 'REAL MICRO-WIN • ARMS DAY-1 RETURN',
          title: 'Park 1 real thing tempting you right now',
          subtitle: 'Put 1 real cart item or craving on ice for 24 hours.',
          palette: p,
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: OnboardingViewModel.starterTemptations.map((
            StarterTemptation t,
          ) {
            final selected =
                _vm.firstItemTitle == t.title &&
                _vm.firstItemPriceCents == t.priceCents;
            return ChoiceChip(
              label: Text('${t.emoji} ${t.title} \$${t.priceCents ~/ 100}'),
              selected: selected,
              onSelected: (_) {
                _itemTitleController.text = t.title;
                _itemPriceController.text = (t.priceCents ~/ 100).toString();
                _vm.setFirstTemptation(
                  title: t.title,
                  priceCents: t.priceCents,
                );
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              flex: 2,
              child: TextField(
                controller: _itemTitleController,
                decoration: const InputDecoration(
                  labelText: 'Item or craving',
                  border: OutlineInputBorder(),
                ),
                onChanged: (String v) => _vm.setFirstTemptation(
                  title: v,
                  priceCents: _vm.firstItemPriceCents,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _itemPriceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Price (\$)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (String v) {
                  final parsed = int.tryParse(v.trim());
                  if (parsed != null && parsed > 0) {
                    _vm.setFirstTemptation(
                      title: _vm.firstItemTitle,
                      priceCents: parsed * 100,
                    );
                  }
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: p.vaultSoft,
            border: Border.all(color: p.vaultAccent.withValues(alpha: 0.45)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '⏳ 24-HOUR COOLING-OFF VAULT',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: p.vaultAccent,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      _vm.firstItemTitle,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                    ),
                  ),
                  Text(
                    _formatDollars(_vm.firstItemPriceCents),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: p.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Skip tomorrow → funds ${_vm.selectedGoal.emoji} ${_vm.selectedGoal.title}',
                style: TextStyle(fontSize: 12, color: p.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        FilledButton(
          key: const Key('onboarding_park_vault_btn'),
          onPressed: _vm.parkFirstTemptationAndContinue,
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('⏳ Park in 24h Vault →'),
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationPrimingStep(MindSpendPalette p) {
    final dollars = _formatDollars(_vm.firstItemPriceCents);
    const times = <(String, int, int)>[
      ('8:00 PM', 20, 0),
      ('8:30 PM', 20, 30),
      ('9:30 PM', 21, 30),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _StepHeading(
          eyebrow: 'VALUE-FIRST NOTIFICATION PRIMING',
          title: 'Want to claim your $dollars win tomorrow?',
          subtitle: 'We only send high-signal nudges: your 24h Vault unlock + a 15-second Evening Wind-Down.',
          palette: p,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: p.surfaceElevated,
            border: Border.all(color: p.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '🛡️ MINDSPEND • IN 24 HOURS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: p.accent,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '24h passed on "${_vm.firstItemTitle}" ($dollars)',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: p.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Still want it, or keep $dollars for ${_vm.selectedGoal.title}?',
                style: TextStyle(fontSize: 12, color: p.textMuted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Pick your 15-second Wind-Down time:',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: p.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          children: times.map(((String, int, int) t) {
            final selected =
                _vm.windDownHour == t.$2 && _vm.windDownMinute == t.$3;
            return ChoiceChip(
              label: Text(t.$1),
              selected: selected,
              onSelected: (_) => _vm.setWindDownTime(hour: t.$2, minute: t.$3),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        FilledButton(
          key: const Key('onboarding_enable_push_btn'),
          onPressed: () => _vm.handleNotificationChoice(enable: true),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('🔔 Yes, Remind Me in 24h'),
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => _vm.handleNotificationChoice(enable: false),
          child: Text('Not now', style: TextStyle(color: p.textMuted)),
        ),
      ],
    );
  }

  Widget _buildCommitmentPledgeStep(MindSpendPalette p) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _StepHeading(
          eyebrow: 'BEHAVIORAL LOCK-IN • +22% D7 RETENTION',
          title: 'Sign your MindSpend Pledge',
          palette: p,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: p.surfaceCard,
            border: Border.all(color: p.borderSubtle),
          ),
          child: Text(
            '"For the next 7 days, I commit to parking online temptations in my '
            '24-Hour Vault, checking in honestly without shame, and funding my '
            '${_vm.selectedGoal.emoji} ${_vm.selectedGoal.title}."',
            style: TextStyle(fontSize: 15, height: 1.5, color: p.textPrimary),
          ),
        ),
        const SizedBox(height: 24),
        Center(
          child: _CommitmentPledgeButton(
            palette: p,
            onSigned: _vm.signCommitmentPledge,
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          key: const Key('onboarding_quick_sign_btn'),
          onPressed: _vm.signCommitmentPledge,
          child: Text(
            'Tap to Sign Pledge →',
            style: TextStyle(color: p.accent, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  Widget _buildFoundingWavePaywallStep(
    BuildContext context,
    MindSpendPalette p,
  ) {
    final FoundingWavePlan wave = _vm.activeWave;
    final spotsLeft = wave.spotsRemaining(_vm.currentUserNumber);
    final annualDollars = _formatDollars(wave.annualPriceCents);
    final monthlyDollars = _formatDollars(wave.monthlyPriceCents);
    final effectiveMonthly =
        '\$${(wave.annualPriceCents / 1200).toStringAsFixed(2)}/mo';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Expanded(
              child: Text(
                spotsLeft != null
                    ? '🔥 WAVE ${wave.waveNumber} • $spotsLeft SPOTS LEFT'
                    : '🌿 WAVE ${wave.waveNumber} • ${wave.displayName.toUpperCase()}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                  color: p.accent,
                ),
              ),
            ),
            IconButton(
              key: const Key('paywall_dismiss_btn'),
              onPressed: () => _showWaveLockSheet(context),
              icon: Icon(Icons.close, color: p.textMuted),
              tooltip: 'Dismiss paywall',
            ),
          ],
        ),
        Text(
          'Rescue \$${_vm.projectedAnnualRescueDollars}/yr toward '
          '${_vm.selectedGoal.emoji} ${_vm.selectedGoal.title}',
          style: TextStyle(
            fontSize: 22,
            height: 1.2,
            fontWeight: FontWeight.w800,
            color: p.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: p.surfaceCard,
            border: Border.all(color: p.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _TimelinePoint(
                emoji: '🔓',
                title: 'Today (\$0):',
                detail: wave.goldenTicketsGranted > 0
                    ? 'Full Pro + ${wave.goldenTicketsGranted} Golden Ticket friend invites.'
                    : 'Unlimited Vaults, Widgets, Share-to-Vault & all 4 themes.',
                palette: p,
              ),
              const SizedBox(height: 10),
              _TimelinePoint(
                emoji: '🔔',
                title: 'Day ${wave.trialReminderDay} Heads-Up:',
                detail: 'We remind you 3 days before billing. Cancel in 1 tap.',
                palette: p,
              ),
              const SizedBox(height: 10),
              _TimelinePoint(
                emoji: '🔒',
                title: 'Day ${wave.trialDays}:',
                detail:
                    'Locked-for-life ${_vm.selectedCycle == BillingCycle.annual ? '$annualDollars/yr' : '$monthlyDollars/mo'}. Never increases.',
                palette: p,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _SelectableCard(
          selected: _vm.selectedCycle == BillingCycle.annual,
          palette: p,
          onTap: () => _vm.selectBillingCycle(BillingCycle.annual),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Locked Annual (2 Mos Free)',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                    ),
                    Text(
                      '${wave.trialDays} Days Free • $effectiveMonthly billed yearly',
                      style: TextStyle(fontSize: 12, color: p.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$annualDollars/yr',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: p.accent,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _SelectableCard(
          selected: _vm.selectedCycle == BillingCycle.monthly,
          palette: p,
          onTap: () => _vm.selectBillingCycle(BillingCycle.monthly),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Locked Monthly',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                    ),
                    Text(
                      '${wave.trialDays} Days Free • Grandfathered forever',
                      style: TextStyle(fontSize: 12, color: p.textMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$monthlyDollars/mo',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: p.textPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        FilledButton(
          key: const Key('paywall_claim_trial_btn'),
          onPressed: _vm.isBusy ? null : _claimTrial,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text('Claim ${wave.trialDays} Days Free (\$0 Today)'),
          ),
        ),
        const SizedBox(height: 6),
        TextButton(
          key: const Key('paywall_continue_free_btn'),
          onPressed: _vm.isBusy ? null : () => _showWaveLockSheet(context),
          child: Text(
            'Maybe later — explore Free Core',
            style: TextStyle(color: p.textMuted, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  static String _formatDollars(int cents) {
    if (cents % 100 == 0) {
      return '\$${cents ~/ 100}';
    }
    return '\$${(cents / 100).toStringAsFixed(2)}';
  }
}

class _StepHeading extends StatelessWidget {
  const _StepHeading({
    required this.eyebrow,
    required this.title,
    required this.palette,
    this.subtitle,
  });

  final String eyebrow;
  final String title;
  final String? subtitle;
  final MindSpendPalette palette;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          eyebrow,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
            color: palette.accent,
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 22,
              height: 1.2,
              fontWeight: FontWeight.w800,
              color: palette.textPrimary,
            ),
          ),
        ),
        if (subtitle != null) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            subtitle!,
            style: TextStyle(fontSize: 13, color: palette.textMuted),
          ),
        ],
      ],
    );
  }
}

class _InfoRowCard extends StatelessWidget {
  const _InfoRowCard({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.palette,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final MindSpendPalette palette;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: palette.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.borderSubtle),
        ),
        child: Row(
          children: <Widget>[
            ExcludeSemantics(
              child: Text(emoji, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      color: palette.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: palette.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectableCard extends StatelessWidget {
  const _SelectableCard({
    required this.selected,
    required this.palette,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final MindSpendPalette palette;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: MergeSemantics(
        child: Material(
          color: selected ? palette.accentSoft : palette.surfaceCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: selected ? palette.accent : palette.borderSubtle,
              width: selected ? 1.8 : 1.0,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: <Widget>[
                    Expanded(child: child),
                    const SizedBox(width: 8),
                    ExcludeSemantics(
                      child: Icon(
                        selected
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        size: 20,
                        color: selected ? palette.accent : palette.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimelinePoint extends StatelessWidget {
  const _TimelinePoint({
    required this.emoji,
    required this.title,
    required this.detail,
    required this.palette,
  });

  final String emoji;
  final String title;
  final String detail;
  final MindSpendPalette palette;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ExcludeSemantics(
            child: Text(emoji, style: const TextStyle(fontSize: 16)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                style: TextStyle(fontSize: 13, color: palette.textMuted),
                children: <InlineSpan>[
                  TextSpan(
                    text: '$title ',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: palette.textPrimary,
                    ),
                  ),
                  TextSpan(text: detail),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CommitmentPledgeButton extends StatefulWidget {
  const _CommitmentPledgeButton({
    required this.palette,
    required this.onSigned,
  });

  final MindSpendPalette palette;
  final VoidCallback onSigned;

  @override
  State<_CommitmentPledgeButton> createState() =>
      _CommitmentPledgeButtonState();
}

class _CommitmentPledgeButtonState extends State<_CommitmentPledgeButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 1200),
        )..addStatusListener((AnimationStatus status) {
          if (status == AnimationStatus.completed) {
            widget.onSigned();
          }
        });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return Semantics(
      button: true,
      label: 'Sign MindSpend commitment pledge',
      hint: 'Press and hold, or tap to sign',
      onTap: widget.onSigned,
      onLongPress: widget.onSigned,
      excludeSemantics: true,
      child: FocusableActionDetector(
        shortcuts: const <ShortcutActivator, Intent>{
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onSigned();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTap: widget.onSigned,
          onLongPressStart: (_) => _controller.forward(),
          onLongPressEnd: (_) {
            if (!_controller.isCompleted) _controller.reverse();
          },
          child: AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, _) {
              return SizedBox(
                width: 132,
                height: 132,
                child: Stack(
                  alignment: Alignment.center,
                  children: <Widget>[
                    SizedBox(
                      width: 132,
                      height: 132,
                      child: CircularProgressIndicator(
                        value: _controller.value,
                        strokeWidth: 5,
                        backgroundColor: p.borderSubtle,
                        valueColor: AlwaysStoppedAnimation<Color>(p.accent),
                      ),
                    ),
                    Container(
                      width: 112,
                      height: 112,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: p.accentSoft,
                        border: Border.all(
                          color: p.accent.withValues(alpha: 0.45),
                        ),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              _controller.isCompleted ? '✅' : '👆',
                              style: const TextStyle(fontSize: 28),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _controller.isAnimating
                                  ? 'HOLDING...'
                                  : 'PRESS & HOLD',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: p.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
