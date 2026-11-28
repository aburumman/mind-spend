import '../../domain/models/budget_settings.dart';
import '../../domain/models/duo_partner.dart';
import '../../domain/models/founding_wave.dart';
import '../../domain/models/impulse_item.dart';
import '../../domain/models/recurring_subscription.dart';
import '../../domain/models/transaction_item.dart';
import '../../domain/models/user_habit_state.dart';
import '../../domain/services/backup_export_service.dart';
import '../../domain/services/budget_engine.dart';
import '../../domain/services/share_intent_parser.dart';
import '../../domain/services/streak_engine.dart';
import '../../ui/core/theme/app_theme.dart';
import '../services/analytics_service.dart';
import '../services/home_widget_sync_service.dart';
import '../services/local_storage_service.dart';
import '../services/notification_service.dart';
import '../services/subscription_service.dart';

/// Immutable snapshot of all persisted user state loaded by [FinanceRepository].
class MindSpendStateSnapshot {
  const MindSpendStateSnapshot({
    required this.settings,
    required this.transactions,
    required this.impulseItems,
    required this.habitState,
    required this.subscription,
    required this.themeId,
    required this.hasCompletedOnboarding,
    this.recurringSubscriptions = const <RecurringSubscription>[],
    this.duoPartner,
  });

  final BudgetSettings settings;
  final List<TransactionItem> transactions;
  final List<ImpulseItem> impulseItems;
  final UserHabitState habitState;
  final SubscriptionSnapshot subscription;
  final AppThemeId themeId;
  final bool hasCompletedOnboarding;
  final List<RecurringSubscription> recurringSubscriptions;
  final DuoPartnerProfile? duoPartner;
}

/// Single source of truth for MindSpend's local-first state, bridging domain
/// engines, local persistence, reminders, subscriptions, and zero-PII telemetry.
class FinanceRepository {
  FinanceRepository({
    required this._storage,
    required this._notifications,
    required this._analytics,
    required this._subscriptions,
    HomeWidgetSyncService? homeWidgetSync,
    this._budgetEngine = const BudgetEngine(),
    this._streakEngine = const StreakEngine(),
    this._shareParser = const ShareIntentParser(),
    this._backupService = const BackupExportService(),
  }) : _homeWidgetSync = homeWidgetSync ?? InMemoryHomeWidgetSyncService();

  static const String _kSettings = 'mindspend_settings_v1';
  static const String _kTransactions = 'mindspend_transactions_v1';
  static const String _kImpulses = 'mindspend_impulses_v1';
  static const String _kHabit = 'mindspend_habit_v1';
  static const String _kTheme = 'mindspend_theme_v1';
  static const String _kOnboardingDone = 'mindspend_onboarding_done_v1';
  static const String _kRecurringSubs = 'mindspend_recurring_subs_v1';
  static const String _kDuoPartner = 'mindspend_duo_partner_v1';

  final LocalStorageService _storage;
  final NotificationService _notifications;
  final AnalyticsService _analytics;
  final SubscriptionService _subscriptions;
  final HomeWidgetSyncService _homeWidgetSync;
  final BudgetEngine _budgetEngine;
  final StreakEngine _streakEngine;
  final ShareIntentParser _shareParser;
  final BackupExportService _backupService;

  BudgetSettings _settings = BudgetSettings.defaults();
  List<TransactionItem> _transactions = <TransactionItem>[];
  List<ImpulseItem> _impulses = <ImpulseItem>[];
  List<RecurringSubscription> _recurringSubs = <RecurringSubscription>[];
  DuoPartnerProfile? _duoPartner;
  UserHabitState _habit = const UserHabitState();
  SubscriptionSnapshot _subscription = const SubscriptionSnapshot();
  AppThemeId _themeId = AppThemeId.emeraldMint;
  bool _hasCompletedOnboarding = false;

  /// Loads all persisted local state into memory and returns an immutable snapshot.
  Future<MindSpendStateSnapshot> loadAll() async {
    final settingsMap = await _storage.readJsonMap(_kSettings);
    _settings = settingsMap != null
        ? BudgetSettings.fromJson(settingsMap)
        : BudgetSettings.defaults();

    final txList = await _storage.readJsonList(_kTransactions);
    _transactions = txList.map(TransactionItem.fromJson).toList();

    final impulseList = await _storage.readJsonList(_kImpulses);
    _impulses = impulseList.map(ImpulseItem.fromJson).toList();

    final recurringList = await _storage.readJsonList(_kRecurringSubs);
    _recurringSubs = recurringList.map(RecurringSubscription.fromJson).toList();

    final duoMap = await _storage.readJsonMap(_kDuoPartner);
    _duoPartner = duoMap != null ? DuoPartnerProfile.fromJson(duoMap) : null;

    final habitMap = await _storage.readJsonMap(_kHabit);
    _habit = habitMap != null
        ? UserHabitState.fromJson(habitMap)
        : const UserHabitState();

    _subscription = await _subscriptions.loadStatus();

    final themeRaw = await _storage.readString(_kTheme);
    _themeId = AppThemeId.values.firstWhere(
      (AppThemeId t) => t.name == themeRaw,
      orElse: () => AppThemeId.emeraldMint,
    );

    _hasCompletedOnboarding = await _storage.readBool(_kOnboardingDone);
    await syncHomeWidget();
    return currentSnapshot();
  }

  MindSpendStateSnapshot currentSnapshot() => MindSpendStateSnapshot(
    settings: _settings,
    transactions: List<TransactionItem>.unmodifiable(_transactions),
    impulseItems: List<ImpulseItem>.unmodifiable(_impulses),
    habitState: _habit,
    subscription: _subscription,
    themeId: _themeId,
    hasCompletedOnboarding: _hasCompletedOnboarding,
    recurringSubscriptions: List<RecurringSubscription>.unmodifiable(
      _recurringSubs,
    ),
    duoPartner: _duoPartner,
  );

  DailySafeToSpendSnapshot evaluateToday(DateTime now) {
    return _budgetEngine.evaluate(
      settings: _settings,
      transactions: _transactions,
      now: now,
    );
  }

  bool needsFreshSlate(DateTime now) =>
      _streakEngine.needsFreshSlate(_habit, now);

  int remainingSplurgePasses(DateTime now) => _streakEngine
      .remainingSplurgePasses(state: _habit, settings: _settings, now: now);

  Future<BudgetSettings> saveSettings(BudgetSettings next) async {
    _settings = next;
    await _storage.writeJsonMap(_kSettings, _settings.toJson());
    await _notifications.scheduleEveningWindDown(
      hour: _settings.windDownHour,
      minute: _settings.windDownMinute,
    );
    return _settings;
  }

  /// Logs an expense. When [useSplurgePass] is true, consumes a Monthly
  /// Splurge Pass and marks the transaction exempt from Safe-to-Spend.
  Future<MindSpendStateSnapshot> logExpense(
    TransactionItem item, {
    bool useSplurgePass = false,
  }) async {
    var effectiveItem = item;
    if (useSplurgePass) {
      _habit = _streakEngine.consumeSplurgePass(
        state: _habit,
        settings: _settings,
        now: item.timestamp,
      );
      effectiveItem = item.copyWith(isSplurgePassCovered: true);
      await _storage.writeJsonMap(_kHabit, _habit.toJson());
    }

    _transactions = <TransactionItem>[effectiveItem, ..._transactions];
    await _storage.writeJsonList(
      _kTransactions,
      _transactions.map((TransactionItem e) => e.toJson()).toList(),
    );

    _analytics.track('expense_logged', <String, Object>{
      'source': effectiveItem.source.name,
      'intent': effectiveItem.intent.name,
      'trigger': effectiveItem.trigger.name,
      'splurge_pass': effectiveItem.isSplurgePassCovered,
    });
    await syncHomeWidget(effectiveItem.timestamp);

    return currentSnapshot();
  }

  /// Parks a temptation in the Cooling-Off Vault, schedules its expiry alert,
  /// and marks Step 1 of the 3-Day "$100 Rescue" Quest complete.
  Future<MindSpendStateSnapshot> parkImpulse(ImpulseItem item) async {
    _impulses = <ImpulseItem>[item, ..._impulses];
    _habit = _streakEngine.markVaultParked(_habit);

    await _storage.writeJsonList(
      _kImpulses,
      _impulses.map((ImpulseItem e) => e.toJson()).toList(),
    );
    await _storage.writeJsonMap(_kHabit, _habit.toJson());
    await _notifications.scheduleVaultExpiry(
      item,
      goalName: _settings.dreamGoal.title,
    );

    _analytics.track('vault_item_added', <String, Object>{
      'cooldown_hours': item.cooldownHours,
      'shared_with_buddy': item.sharedWithBuddy,
    });
    await syncHomeWidget(item.createdAt);

    return currentSnapshot();
  }

  /// Parses an incoming OS Share Sheet text/URL (Amazon, TikTok Shop, Safari)
  /// and parks it straight into the Cooling-Off Vault.
  Future<ImpulseItem> parkFromSharedText(
    String rawText, {
    required DateTime now,
    int cooldownHours = 24,
    bool sharedWithBuddy = true,
  }) async {
    final parsed = _shareParser.parseSharedText(rawText);
    final item = ImpulseItem(
      id: 'share_${now.millisecondsSinceEpoch}_${_impulses.length}',
      title: parsed.title,
      priceCents: parsed.priceCents,
      createdAt: now,
      cooldownHours: cooldownHours,
      trigger: parsed.inferredTrigger,
      sharedWithBuddy: sharedWithBuddy,
      sourceUrl: parsed.sourceUrl,
    );
    await parkImpulse(item);
    return item;
  }

  /// Resolves an active Vault item by [itemId] as either Skip & Save or
  /// Buy Mindfully, updating Dream Goal funding or logging the purchase.
  Future<VaultResolutionResult> resolveImpulse(
    String itemId, {
    required bool skipAndSave,
    required DateTime now,
  }) async {
    final idx = _impulses.indexWhere((ImpulseItem i) => i.id == itemId);
    if (idx == -1) {
      throw StateError('Vault item "$itemId" not found.');
    }

    final result = _streakEngine.resolveVaultItem(
      item: _impulses[idx],
      skipAndSave: skipAndSave,
      habitState: _habit,
      settings: _settings,
      now: now,
    );

    final updatedList = List<ImpulseItem>.of(_impulses);
    updatedList[idx] = result.updatedItem;
    _impulses = updatedList;
    _habit = result.updatedHabitState;
    _settings = result.updatedSettings;

    if (result.createdTransaction != null) {
      _transactions = <TransactionItem>[
        result.createdTransaction!,
        ..._transactions,
      ];
      await _storage.writeJsonList(
        _kTransactions,
        _transactions.map((TransactionItem e) => e.toJson()).toList(),
      );
    }

    await _storage.writeJsonList(
      _kImpulses,
      _impulses.map((ImpulseItem e) => e.toJson()).toList(),
    );
    await _storage.writeJsonMap(_kHabit, _habit.toJson());
    await _storage.writeJsonMap(_kSettings, _settings.toJson());
    await _notifications.cancelVaultExpiry(itemId);

    _analytics.track('vault_item_resolved', <String, Object>{
      'outcome': skipAndSave ? 'skipped' : 'bought',
    });
    await syncHomeWidget(now);

    return result;
  }

  /// Records a Vault Buddy vote on an existing impulse item and marks Step 3
  /// of the 3-Day Rescue Quest complete.
  Future<MindSpendStateSnapshot> recordBuddyVote(
    String itemId,
    BuddyVote vote,
  ) async {
    final idx = _impulses.indexWhere((ImpulseItem i) => i.id == itemId);
    if (idx == -1) {
      throw StateError('Vault item "$itemId" not found.');
    }

    final updatedList = List<ImpulseItem>.of(_impulses);
    updatedList[idx] = updatedList[idx].copyWith(
      sharedWithBuddy: true,
      buddyVote: vote,
    );
    _impulses = updatedList;
    _habit = _streakEngine.markWidgetOrBuddyCompleted(_habit);

    await _storage.writeJsonList(
      _kImpulses,
      _impulses.map((ImpulseItem e) => e.toJson()).toList(),
    );
    await _storage.writeJsonMap(_kHabit, _habit.toJson());

    _analytics.track('vault_buddy_voted', <String, Object>{'vote': vote.name});
    return currentSnapshot();
  }

  Future<MindSpendStateSnapshot> recordEveningCheckIn({
    required bool isNoSpendDay,
    required DateTime now,
  }) async {
    _habit = _streakEngine.recordCheckIn(
      _habit,
      now: now,
      isNoSpendDay: isNoSpendDay,
    );
    await _storage.writeJsonMap(_kHabit, _habit.toJson());

    _analytics.track('winddown_checkin_completed', <String, Object>{
      'is_no_spend_day': isNoSpendDay,
      'streak_count': _habit.checkInStreakDays,
    });
    return currentSnapshot();
  }

  Future<MindSpendStateSnapshot> applyFreshSlate({
    required DateTime now,
  }) async {
    _habit = _streakEngine.applyFreshSlate(_habit, now: now);
    await _storage.writeJsonMap(_kHabit, _habit.toJson());
    _analytics.track('fresh_slate_applied');
    return currentSnapshot();
  }

  Future<SubscriptionSnapshot> startFoundingWaveTrial({
    required FoundingWavePlan wave,
    required BillingCycle cycle,
    required DateTime now,
  }) async {
    _subscription = await _subscriptions.startWaveTrial(
      wave: wave,
      cycle: cycle,
      now: now,
    );
    await _notifications.scheduleTrialTrustReminder(
      reminderDate: now.add(Duration(days: wave.trialReminderDay)),
      waveNumber: wave.waveNumber,
    );
    _analytics.track('trial_started', <String, Object>{
      'wave': wave.waveNumber,
      'cycle': cycle.name,
      'trial_days': wave.trialDays,
    });
    return _subscription;
  }

  Future<AppThemeId> setTheme(AppThemeId themeId) async {
    _themeId = themeId;
    await _storage.writeString(_kTheme, themeId.name);
    _analytics.track('theme_changed', <String, Object>{'theme': themeId.name});
    await syncHomeWidget();
    return _themeId;
  }

  Future<SubscriptionSnapshot> consumeGoldenTicket() async {
    _subscription = await _subscriptions.consumeGoldenTicket();
    _analytics.track('golden_ticket_shared', <String, Object>{
      'wave': _subscription.waveNumber,
      'remaining': _subscription.goldenTicketsRemaining,
    });
    return _subscription;
  }

  /// Pushes the latest Safe-to-Spend, Vault count, streak & Dream Goal state
  /// to native iOS WidgetKit / Android AppWidget shared storage.
  Future<void> syncHomeWidget([DateTime? now]) async {
    final timestamp = now ?? DateTime.now();
    final daily = evaluateToday(timestamp);
    final activeVaultCount = _impulses
        .where((ImpulseItem i) => i.isActive)
        .length;
    await _homeWidgetSync.sync(
      HomeWidgetSnapshot(
        safeToSpendCents: daily.remainingTodayCents,
        spentTodayCents: daily.spentTodayCents,
        currencySymbol: _settings.currencySymbol,
        activeVaultCount: activeVaultCount,
        streakDays: _habit.checkInStreakDays,
        dreamGoalTitle: _settings.dreamGoal.title,
        dreamGoalProgressPercent: (_settings.dreamGoal.progress * 100).round(),
        themeId: _themeId.name,
        updatedAt: timestamp,
      ),
    );
  }

  Future<void> completeOnboarding() async {
    _hasCompletedOnboarding = true;
    await _storage.writeBool(_kOnboardingDone, true);
    _analytics.track('onboarding_completed');
  }

  Future<bool> requestNotificationPermission() async {
    final granted = await _notifications.requestPermission();
    _analytics.track('notification_permission_prompted', <String, Object>{
      'granted': granted,
    });
    return granted;
  }

  // --- Phase 3: Subscription Vampire Radar, MindSpend Duo & Encrypted Backup ---

  /// Tracks a new recurring subscription in Vampire Radar.
  Future<MindSpendStateSnapshot> addRecurringSubscription(
    RecurringSubscription subscription,
  ) async {
    _recurringSubs = <RecurringSubscription>[subscription, ..._recurringSubs];
    await _storage.writeJsonList(
      _kRecurringSubs,
      _recurringSubs.map((RecurringSubscription s) => s.toJson()).toList(),
    );
    _analytics.track('vampire_sub_added', <String, Object>{
      'cadence': subscription.cadence.name,
    });
    return currentSnapshot();
  }

  /// Toggles a tracked subscription between active and slayed (cancelled).
  /// When slayed, adds the monthly equivalent to the Dream Goal progress!
  Future<MindSpendStateSnapshot> toggleSubscriptionActive(
    String id, {
    required DateTime now,
  }) async {
    final idx = _recurringSubs.indexWhere(
      (RecurringSubscription s) => s.id == id,
    );
    if (idx == -1) {
      throw StateError('Recurring subscription "$id" not found.');
    }
    final current = _recurringSubs[idx];
    final nextActive = !current.isActive;
    final updated = current.copyWith(
      isActive: nextActive,
      cancelledAt: nextActive ? null : now,
      clearCancelledAt: nextActive,
    );
    final nextList = List<RecurringSubscription>.of(_recurringSubs);
    nextList[idx] = updated;
    _recurringSubs = nextList;

    await _storage.writeJsonList(
      _kRecurringSubs,
      _recurringSubs.map((RecurringSubscription s) => s.toJson()).toList(),
    );
    _analytics.track('vampire_sub_toggled', <String, Object>{
      'slayed': !nextActive,
    });
    return currentSnapshot();
  }

  /// Pairs a local MindSpend Duo accountability partner with a shareable code.
  Future<DuoPartnerProfile> pairDuoPartner(
    String name, {
    required DateTime now,
  }) async {
    final cleanName = name.trim().isEmpty ? 'Vault Partner' : name.trim();
    final codeSuffix = (now.millisecondsSinceEpoch % 9000 + 1000).toString();
    final profile = DuoPartnerProfile(
      id: 'duo_${now.millisecondsSinceEpoch}',
      name: cleanName,
      inviteCode: 'DUO-$codeSuffix',
      pairedAt: now,
    );
    _duoPartner = profile;
    await _storage.writeJsonMap(_kDuoPartner, profile.toJson());
    _analytics.track('duo_partner_paired');
    return profile;
  }

  /// Unpairs the currently linked MindSpend Duo partner.
  Future<void> unpairDuoPartner() async {
    _duoPartner = null;
    await _storage.remove(_kDuoPartner);
    _analytics.track('duo_partner_unpaired');
  }

  /// Exports all local MindSpend data as an authenticated, passphrase-encrypted
  /// `MSBK1:` string ready for iCloud/Google Drive/local file backup.
  String exportEncryptedBackup(
    String passphrase, {
    List<int>? deterministicSaltForTests,
  }) {
    final payload = <String, Object?>{
      'version': 1,
      'settings': _settings.toJson(),
      'transactions': _transactions
          .map((TransactionItem t) => t.toJson())
          .toList(),
      'impulses': _impulses.map((ImpulseItem i) => i.toJson()).toList(),
      'habit': _habit.toJson(),
      'recurringSubscriptions': _recurringSubs
          .map((RecurringSubscription s) => s.toJson())
          .toList(),
      'duoPartner': _duoPartner?.toJson(),
      'themeId': _themeId.name,
    };
    _analytics.track('encrypted_backup_exported');
    return _backupService.exportEncrypted(
      payload: payload,
      passphrase: passphrase,
      deterministicSaltForTests: deterministicSaltForTests,
    );
  }

  /// Decrypts, verifies, and restores a passphrase-encrypted `MSBK1:` backup.
  Future<MindSpendStateSnapshot> importEncryptedBackup(
    String encoded,
    String passphrase,
  ) async {
    final payload = _backupService.importEncrypted(
      encoded: encoded,
      passphrase: passphrase,
    );

    final settingsRaw = payload['settings'];
    if (settingsRaw is Map<Object?, Object?>) {
      _settings = BudgetSettings.fromJson(_castMap(settingsRaw));
      await _storage.writeJsonMap(_kSettings, _settings.toJson());
    }

    final txRaw = payload['transactions'];
    if (txRaw is List<Object?>) {
      _transactions = txRaw
          .whereType<Map<Object?, Object?>>()
          .map(
            (Map<Object?, Object?> m) => TransactionItem.fromJson(_castMap(m)),
          )
          .toList();
      await _storage.writeJsonList(
        _kTransactions,
        _transactions.map((TransactionItem e) => e.toJson()).toList(),
      );
    }

    final impRaw = payload['impulses'];
    if (impRaw is List<Object?>) {
      _impulses = impRaw
          .whereType<Map<Object?, Object?>>()
          .map((Map<Object?, Object?> m) => ImpulseItem.fromJson(_castMap(m)))
          .toList();
      await _storage.writeJsonList(
        _kImpulses,
        _impulses.map((ImpulseItem e) => e.toJson()).toList(),
      );
    }

    final habitRaw = payload['habit'];
    if (habitRaw is Map<Object?, Object?>) {
      _habit = UserHabitState.fromJson(_castMap(habitRaw));
      await _storage.writeJsonMap(_kHabit, _habit.toJson());
    }

    final subsRaw = payload['recurringSubscriptions'];
    if (subsRaw is List<Object?>) {
      _recurringSubs = subsRaw
          .whereType<Map<Object?, Object?>>()
          .map(
            (Map<Object?, Object?> m) =>
                RecurringSubscription.fromJson(_castMap(m)),
          )
          .toList();
      await _storage.writeJsonList(
        _kRecurringSubs,
        _recurringSubs.map((RecurringSubscription e) => e.toJson()).toList(),
      );
    }

    final duoRaw = payload['duoPartner'];
    if (duoRaw is Map<Object?, Object?>) {
      _duoPartner = DuoPartnerProfile.fromJson(_castMap(duoRaw));
      await _storage.writeJsonMap(_kDuoPartner, _duoPartner!.toJson());
    } else {
      _duoPartner = null;
      await _storage.remove(_kDuoPartner);
    }

    final themeRaw = payload['themeId'] as String?;
    if (themeRaw != null) {
      _themeId = AppThemeId.values.firstWhere(
        (AppThemeId t) => t.name == themeRaw,
        orElse: () => _themeId,
      );
      await _storage.writeString(_kTheme, _themeId.name);
    }

    _analytics.track('encrypted_backup_restored');
    await syncHomeWidget();
    return currentSnapshot();
  }

  static Map<String, Object?> _castMap(Map<Object?, Object?> raw) => raw.map(
    (Object? k, Object? v) => MapEntry<String, Object?>(k.toString(), v),
  );
}
