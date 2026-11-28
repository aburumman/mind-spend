import '../../domain/models/founding_wave.dart';
import 'local_storage_service.dart';

/// Entitlement state for the current user.
enum SubscriptionTier { free, trialActive, proActive }

/// Selected billing cadence for a Founding Wave plan.
enum BillingCycle { monthly, annual }

/// Immutable snapshot of a user's subscription & Founding Wave lock-in.
class SubscriptionSnapshot {
  const SubscriptionSnapshot({
    this.tier = SubscriptionTier.free,
    this.waveNumber = 1,
    this.billingCycle = BillingCycle.annual,
    this.trialEndsAt,
    this.goldenTicketsRemaining = 0,
  });

  final SubscriptionTier tier;
  final int waveNumber;
  final BillingCycle billingCycle;
  final DateTime? trialEndsAt;
  final int goldenTicketsRemaining;

  bool get isPro =>
      tier == SubscriptionTier.trialActive ||
      tier == SubscriptionTier.proActive;

  FoundingWavePlan get wavePlan => FoundingWavePricing.allWaves.firstWhere(
    (FoundingWavePlan w) => w.waveNumber == waveNumber,
    orElse: () => FoundingWavePricing.wave1,
  );

  int get activePriceCents => billingCycle == BillingCycle.annual
      ? wavePlan.annualPriceCents
      : wavePlan.monthlyPriceCents;

  SubscriptionSnapshot copyWith({
    SubscriptionTier? tier,
    int? waveNumber,
    BillingCycle? billingCycle,
    DateTime? trialEndsAt,
    bool clearTrialEndsAt = false,
    int? goldenTicketsRemaining,
  }) {
    return SubscriptionSnapshot(
      tier: tier ?? this.tier,
      waveNumber: waveNumber ?? this.waveNumber,
      billingCycle: billingCycle ?? this.billingCycle,
      trialEndsAt: clearTrialEndsAt ? null : (trialEndsAt ?? this.trialEndsAt),
      goldenTicketsRemaining:
          goldenTicketsRemaining ?? this.goldenTicketsRemaining,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'tier': tier.name,
    'waveNumber': waveNumber,
    'billingCycle': billingCycle.name,
    'trialEndsAt': trialEndsAt?.toIso8601String(),
    'goldenTicketsRemaining': goldenTicketsRemaining,
  };

  factory SubscriptionSnapshot.fromJson(Map<String, Object?> json) {
    final endsRaw = json['trialEndsAt'] as String?;
    return SubscriptionSnapshot(
      tier: SubscriptionTier.values.byName(
        json['tier'] as String? ?? SubscriptionTier.free.name,
      ),
      waveNumber: (json['waveNumber'] as num?)?.toInt() ?? 1,
      billingCycle: BillingCycle.values.byName(
        json['billingCycle'] as String? ?? BillingCycle.annual.name,
      ),
      trialEndsAt: endsRaw != null ? DateTime.parse(endsRaw) : null,
      goldenTicketsRemaining:
          (json['goldenTicketsRemaining'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubscriptionSnapshot &&
          runtimeType == other.runtimeType &&
          tier == other.tier &&
          waveNumber == other.waveNumber &&
          billingCycle == other.billingCycle &&
          trialEndsAt == other.trialEndsAt &&
          goldenTicketsRemaining == other.goldenTicketsRemaining;

  @override
  int get hashCode => Object.hash(
    tier,
    waveNumber,
    billingCycle,
    trialEndsAt,
    goldenTicketsRemaining,
  );
}

/// RevenueCat / Stripe Web-to-App ready subscription contract.
abstract interface class SubscriptionService {
  Future<SubscriptionSnapshot> loadStatus();
  Future<SubscriptionSnapshot> startWaveTrial({
    required FoundingWavePlan wave,
    required BillingCycle cycle,
    required DateTime now,
  });
  Future<SubscriptionSnapshot> consumeGoldenTicket();
  Future<SubscriptionSnapshot> cancelToFree();
}

/// Local-first [SubscriptionService] persisted via [LocalStorageService].
class LocalSubscriptionService implements SubscriptionService {
  LocalSubscriptionService(this._storage);

  static const String _storageKey = 'mindspend_subscription_v1';

  final LocalStorageService _storage;
  SubscriptionSnapshot _cached = const SubscriptionSnapshot();

  @override
  Future<SubscriptionSnapshot> loadStatus() async {
    final map = await _storage.readJsonMap(_storageKey);
    if (map != null) {
      _cached = SubscriptionSnapshot.fromJson(map);
    }
    return _cached;
  }

  @override
  Future<SubscriptionSnapshot> startWaveTrial({
    required FoundingWavePlan wave,
    required BillingCycle cycle,
    required DateTime now,
  }) async {
    _cached = SubscriptionSnapshot(
      tier: SubscriptionTier.trialActive,
      waveNumber: wave.waveNumber,
      billingCycle: cycle,
      trialEndsAt: now.add(Duration(days: wave.trialDays)),
      goldenTicketsRemaining: wave.goldenTicketsGranted,
    );
    await _storage.writeJsonMap(_storageKey, _cached.toJson());
    return _cached;
  }

  @override
  Future<SubscriptionSnapshot> consumeGoldenTicket() async {
    if (_cached.goldenTicketsRemaining <= 0) {
      throw StateError('No Golden Tickets remaining.');
    }
    _cached = _cached.copyWith(
      goldenTicketsRemaining: _cached.goldenTicketsRemaining - 1,
    );
    await _storage.writeJsonMap(_storageKey, _cached.toJson());
    return _cached;
  }

  @override
  Future<SubscriptionSnapshot> cancelToFree() async {
    _cached = _cached.copyWith(
      tier: SubscriptionTier.free,
      clearTrialEndsAt: true,
    );
    await _storage.writeJsonMap(_storageKey, _cached.toJson());
    return _cached;
  }
}
