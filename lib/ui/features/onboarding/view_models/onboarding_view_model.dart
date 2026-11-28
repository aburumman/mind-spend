import 'package:flutter/foundation.dart';

import '../../../../data/repositories/finance_repository.dart';
import '../../../../data/services/subscription_service.dart';
import '../../../../domain/models/budget_settings.dart';
import '../../../../domain/models/founding_wave.dart';
import '../../../../domain/models/impulse_item.dart';
import '../../../../domain/models/transaction_item.dart';

/// Quick-pick temptation archetypes shown on Step 1.
enum TemptationFocus {
  lateNightShopping(
    'Amazon / TikTok',
    'Late-night scroll-to-cart',
    '🛒',
    EmotionalTrigger.lateNightScroll,
  ),
  foodDelivery(
    'Food Delivery',
    'DoorDash & tired nights',
    '🍔',
    EmotionalTrigger.convenience,
  ),
  adhdDopamine(
    'Dopamine Loops',
    'ADHD / quick-hit treats',
    '⚡',
    EmotionalTrigger.boredom,
  ),
  socialWeekends(
    'Social & Weekends',
    'FOMO dinners & outings',
    '🥂',
    EmotionalTrigger.social,
  );

  const TemptationFocus(this.title, this.subtitle, this.emoji, this.trigger);

  final String title;
  final String subtitle;
  final String emoji;
  final EmotionalTrigger trigger;
}

/// Danger-zone windows used to tailor retention nudges.
enum DangerZoneWindow {
  lateNight('9 PM – 1 AM', '🌙'),
  weekends('Fri – Sun', '🎉'),
  payday('Payday', '💸'),
  workStress('Stressed', '😮‍💨');

  const DangerZoneWindow(this.label, this.emoji);

  final String label;
  final String emoji;
}

/// Starter real-temptation chips shown on Step 4.
class StarterTemptation {
  const StarterTemptation({
    required this.title,
    required this.emoji,
    required this.priceCents,
  });

  final String title;
  final String emoji;
  final int priceCents;
}

/// ViewModel orchestrating MindSpend's v2.5 Sub-90s Guest Onboarding flow,
/// real temptation parking, deferred push priming, pledge, and Founding Wave
/// Paywall.
class OnboardingViewModel extends ChangeNotifier {
  OnboardingViewModel({
    required this._repository,
    this._currentUserNumber = 74,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const int totalProgressSteps = 7;

  static const List<DreamGoal> presetGoals = <DreamGoal>[
    DreamGoal(
      id: 'kyoto_trip',
      title: 'Kyoto Trip',
      emoji: '✈️',
      targetAmountCents: 150000,
    ),
    DreamGoal(
      id: 'safety_net',
      title: 'Safety Net',
      emoji: '🛡️',
      targetAmountCents: 300000,
    ),
    DreamGoal(
      id: 'debt_freedom',
      title: 'Debt Freedom',
      emoji: '🔓',
      targetAmountCents: 200000,
    ),
    DreamGoal(
      id: 'invest_more',
      title: 'Invest More',
      emoji: '📈',
      targetAmountCents: 250000,
    ),
  ];

  static const List<StarterTemptation> starterTemptations = <StarterTemptation>[
    StarterTemptation(title: 'Amazon Cart Item', emoji: '🛒', priceCents: 4500),
    StarterTemptation(title: 'DoorDash Craving', emoji: '🍔', priceCents: 2800),
    StarterTemptation(title: 'Sneakers Drop', emoji: '👟', priceCents: 9500),
    StarterTemptation(title: 'Skincare Haul', emoji: '✨', priceCents: 6200),
  ];

  final FinanceRepository _repository;
  final int _currentUserNumber;
  final DateTime Function() _clock;

  int _step = 0;
  TemptationFocus _temptationFocus = TemptationFocus.lateNightShopping;
  DangerZoneWindow _dangerZone = DangerZoneWindow.lateNight;
  int _weeklyImpulseDollars = 45;
  DreamGoal _selectedGoal = presetGoals.first;
  int _dailyTargetCents = 5000;
  String _firstItemTitle = 'Amazon Cart Item';
  int _firstItemPriceCents = 4500;
  bool _vaultItemParked = false;
  int _windDownHour = 20;
  int _windDownMinute = 30;
  bool _pushPermissionGranted = false;
  bool _pledgeSigned = false;
  BillingCycle _selectedCycle = BillingCycle.annual;
  bool _isBusy = false;

  int get step => _step;
  TemptationFocus get temptationFocus => _temptationFocus;
  DangerZoneWindow get dangerZone => _dangerZone;
  int get weeklyImpulseDollars => _weeklyImpulseDollars;
  DreamGoal get selectedGoal => _selectedGoal;
  int get dailyTargetCents => _dailyTargetCents;
  String get firstItemTitle => _firstItemTitle;
  int get firstItemPriceCents => _firstItemPriceCents;
  bool get vaultItemParked => _vaultItemParked;
  int get windDownHour => _windDownHour;
  int get windDownMinute => _windDownMinute;
  bool get pushPermissionGranted => _pushPermissionGranted;
  bool get pledgeSigned => _pledgeSigned;
  BillingCycle get selectedCycle => _selectedCycle;
  bool get isBusy => _isBusy;
  int get currentUserNumber => _currentUserNumber;

  FoundingWavePlan get activeWave =>
      FoundingWavePricing.forUserNumber(_currentUserNumber);

  int get annualLeakDollars => _weeklyImpulseDollars * 52;

  /// Conservative 70% impulse rescue projection used on Leak & Paywall copy.
  int get projectedAnnualRescueDollars => (annualLeakDollars * 0.70).round();

  /// Approximate work-life hours leaked per year (benchmarked at $28/hr).
  int get annualLifeHoursCost => (annualLeakDollars / 28).round();

  int get activeWavePriceCents => _selectedCycle == BillingCycle.annual
      ? activeWave.annualPriceCents
      : activeWave.monthlyPriceCents;

  void goToStep(int nextStep) {
    final clamped = nextStep.clamp(0, totalProgressSteps);
    if (_step == clamped) return;
    _step = clamped;
    notifyListeners();
  }

  void nextStep() => goToStep(_step + 1);

  void previousStep() => goToStep(_step - 1);

  void selectTemptationFocus(TemptationFocus focus) {
    _temptationFocus = focus;
    notifyListeners();
  }

  void selectDangerZone(DangerZoneWindow window) {
    _dangerZone = window;
    notifyListeners();
  }

  void setWeeklyImpulseDollars(int dollars) {
    _weeklyImpulseDollars = dollars.clamp(15, 200);
    notifyListeners();
  }

  void selectGoal(DreamGoal goal) {
    _selectedGoal = goal;
    notifyListeners();
  }

  void selectDailyPresetCents(int cents) {
    _dailyTargetCents = cents.clamp(1000, 50000);
    notifyListeners();
  }

  void setFirstTemptation({required String title, required int priceCents}) {
    _firstItemTitle = title.trim().isEmpty ? 'Impulse Item' : title.trim();
    _firstItemPriceCents = priceCents.clamp(100, 500000);
    notifyListeners();
  }

  void setWindDownTime({required int hour, required int minute}) {
    _windDownHour = hour;
    _windDownMinute = minute;
    notifyListeners();
  }

  void selectBillingCycle(BillingCycle cycle) {
    _selectedCycle = cycle;
    notifyListeners();
  }

  /// Persists the user's real temptation into the 24h Cooling-Off Vault,
  /// arming the Hour-24 return push and starting the 3-Day Quest at 33%.
  Future<void> parkFirstTemptationAndContinue() async {
    await _ensureSettingsAndVaultSaved();
    nextStep();
  }

  Future<void> handleNotificationChoice({required bool enable}) async {
    if (enable) {
      _pushPermissionGranted = await _repository
          .requestNotificationPermission();
    } else {
      _pushPermissionGranted = false;
    }
    notifyListeners();
    nextStep();
  }

  void signCommitmentPledge() {
    _pledgeSigned = true;
    notifyListeners();
    nextStep();
  }

  /// Starts the active Founding Wave free trial (e.g., Wave 1: 60d free ->
  /// $2/mo or $19/yr) and completes onboarding.
  Future<void> claimFoundingWaveTrial() async {
    if (_isBusy) return;
    _isBusy = true;
    notifyListeners();
    try {
      await _ensureSettingsAndVaultSaved();
      await _repository.startFoundingWaveTrial(
        wave: activeWave,
        cycle: _selectedCycle,
        now: _clock(),
      );
      await _repository.completeOnboarding();
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  /// Enters Free Core directly with the 3-Day "$100 Rescue" Quest already
  /// endowed at 33% progress (Item #1 parked).
  Future<void> continueFreeWithQuest() async {
    if (_isBusy) return;
    _isBusy = true;
    notifyListeners();
    try {
      await _ensureSettingsAndVaultSaved();
      await _repository.completeOnboarding();
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> _ensureSettingsAndVaultSaved() async {
    final settings = BudgetSettings(
      dailyTargetCents: _dailyTargetCents,
      dreamGoal: _selectedGoal,
      windDownHour: _windDownHour,
      windDownMinute: _windDownMinute,
    );
    await _repository.saveSettings(settings);

    if (!_vaultItemParked) {
      final now = _clock();
      final item = ImpulseItem(
        id: 'onboarding_vault_${now.millisecondsSinceEpoch}',
        title: _firstItemTitle,
        priceCents: _firstItemPriceCents,
        createdAt: now,
        cooldownHours: 24,
        trigger: _temptationFocus.trigger,
      );
      await _repository.parkImpulse(item);
      _vaultItemParked = true;
    }
  }
}
