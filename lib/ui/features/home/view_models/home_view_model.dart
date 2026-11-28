import 'package:flutter/foundation.dart';

import '../../../../data/repositories/finance_repository.dart';
import '../../../../data/services/billing_bridge_service.dart';
import '../../../../data/services/subscription_service.dart';
import '../../../../domain/models/budget_settings.dart';
import '../../../../domain/models/founding_wave.dart';
import '../../../../domain/models/impulse_item.dart';
import '../../../../domain/models/transaction_item.dart';
import '../../../../domain/services/budget_engine.dart';
import '../../../../domain/services/receipt_builder.dart';
import '../../../../domain/services/streak_engine.dart';

/// Coordinates state and user actions across Today, Vault, Insights, and Settings.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required this._repository,
    this._receiptBuilder = const ReceiptBuilder(),
    this._billingBridge = const UrlLauncherBillingBridge(),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final FinanceRepository _repository;
  final ReceiptBuilder _receiptBuilder;
  final BillingBridgeService _billingBridge;
  final DateTime Function() _clock;

  DateTime get now => _clock();

  MindSpendStateSnapshot get snapshot => _repository.currentSnapshot();

  DailySafeToSpendSnapshot get dailyBudget => _repository.evaluateToday(now);

  bool get needsFreshSlate => _repository.needsFreshSlate(now);

  int get remainingSplurgePasses => _repository.remainingSplurgePasses(now);

  List<ImpulseItem> get activeVaultItems => snapshot.impulseItems
      .where((ImpulseItem i) => i.isActive)
      .toList(growable: false);

  List<ImpulseItem> get rescuedVaultItems => snapshot.impulseItems
      .where((ImpulseItem i) => i.status == VaultStatus.skippedAndSaved)
      .toList(growable: false);

  List<TransactionItem> get recentTransactions =>
      snapshot.transactions.take(15).toList(growable: false);

  ImpulseRescueReceipt get sundayReceipt => _receiptBuilder.build(
    impulseItems: snapshot.impulseItems,
    habitState: snapshot.habitState,
    settings: snapshot.settings,
    now: now,
  );

  /// Aggregated monthly spend (in cents) grouped by [EmotionalTrigger].
  Map<EmotionalTrigger, int> get spendByTriggerCents {
    final current = now;
    final map = <EmotionalTrigger, int>{};
    for (final tx in snapshot.transactions) {
      if (tx.timestamp.year != current.year ||
          tx.timestamp.month != current.month) {
        continue;
      }
      map[tx.trigger] = (map[tx.trigger] ?? 0) + tx.amountCents;
    }
    return map;
  }

  Future<void> logExpense({
    required String title,
    required int amountCents,
    SpendIntent intent = SpendIntent.want,
    EmotionalTrigger trigger = EmotionalTrigger.none,
    CaptureSource source = CaptureSource.quickChip,
    bool useSplurgePass = false,
  }) async {
    final timestamp = now;
    final tx = TransactionItem(
      id: 'tx_${timestamp.millisecondsSinceEpoch}_${snapshot.transactions.length}',
      title: title.trim().isEmpty ? 'Quick Expense' : title.trim(),
      amountCents: amountCents.clamp(1, 10000000),
      intent: intent,
      trigger: trigger,
      source: source,
      timestamp: timestamp,
    );
    await _repository.logExpense(tx, useSplurgePass: useSplurgePass);
    notifyListeners();
  }

  Future<void> parkTemptation({
    required String title,
    required int priceCents,
    int cooldownHours = 24,
    EmotionalTrigger trigger = EmotionalTrigger.lateNightScroll,
    bool sharedWithBuddy = false,
  }) async {
    final timestamp = now;
    final item = ImpulseItem(
      id: 'imp_${timestamp.millisecondsSinceEpoch}_${snapshot.impulseItems.length}',
      title: title.trim().isEmpty ? 'Impulse Temptation' : title.trim(),
      priceCents: priceCents.clamp(100, 10000000),
      createdAt: timestamp,
      cooldownHours: cooldownHours,
      trigger: trigger,
      sharedWithBuddy: sharedWithBuddy,
    );
    await _repository.parkImpulse(item);
    notifyListeners();
  }

  Future<VaultResolutionResult> resolveVaultItem(
    String itemId, {
    required bool skipAndSave,
  }) async {
    final result = await _repository.resolveImpulse(
      itemId,
      skipAndSave: skipAndSave,
      now: now,
    );
    notifyListeners();
    return result;
  }

  Future<void> recordBuddyVote(String itemId, BuddyVote vote) async {
    await _repository.recordBuddyVote(itemId, vote);
    notifyListeners();
  }

  Future<void> recordEveningCheckIn({required bool isNoSpendDay}) async {
    await _repository.recordEveningCheckIn(
      isNoSpendDay: isNoSpendDay,
      now: now,
    );
    notifyListeners();
  }

  Future<void> applyFreshSlate() async {
    await _repository.applyFreshSlate(now: now);
    notifyListeners();
  }

  Future<void> updateDailyTargetCents(int dailyTargetCents) async {
    await _repository.saveSettings(
      snapshot.settings.copyWith(dailyTargetCents: dailyTargetCents),
    );
    notifyListeners();
  }

  Future<void> toggleWeekendBuffer(bool enabled) async {
    await _repository.saveSettings(
      snapshot.settings.copyWith(weekendBufferEnabled: enabled),
    );
    notifyListeners();
  }

  Future<void> updateDreamGoal(DreamGoal nextGoal) async {
    await _repository.saveSettings(
      snapshot.settings.copyWith(dreamGoal: nextGoal),
    );
    notifyListeners();
  }

  Future<void> upgradeToWave({
    required FoundingWavePlan wave,
    BillingCycle cycle = BillingCycle.annual,
  }) async {
    await _repository.startFoundingWaveTrial(
      wave: wave,
      cycle: cycle,
      now: now,
    );
    notifyListeners();
  }

  Future<ImpulseItem> parkFromSharedLink(String rawText) async {
    final item = await _repository.parkFromSharedText(rawText, now: now);
    notifyListeners();
    return item;
  }

  Uri buddyVoteShareUri(ImpulseItem item) =>
      _billingBridge.buildBuddyVoteShareUri(item);

  Future<Uri> claimAndBuildGoldenTicketUri() async {
    final updated = await _repository.consumeGoldenTicket();
    notifyListeners();
    return _billingBridge.buildGoldenTicketInviteUri(
      waveNumber: updated.waveNumber,
      referralCode: 'FOUNDER-W${updated.waveNumber}',
    );
  }

  Future<bool> openStripeWaveCheckout({
    required FoundingWavePlan wave,
    BillingCycle cycle = BillingCycle.annual,
  }) {
    final uri = _billingBridge.buildWaveCheckoutUri(wave: wave, cycle: cycle);
    return _billingBridge.launchExternalUri(uri);
  }

  Future<bool> openManageSubscription() {
    return _billingBridge.launchExternalUri(
      _billingBridge.buildManageSubscriptionUri(),
    );
  }
}
