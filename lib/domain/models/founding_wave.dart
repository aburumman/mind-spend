/// Milestone-gated Founding Wave pricing tier.
enum FoundingWaveId {
  genesisFounders,
  earlyBelievers,
  growthPioneers,
  publicLaunch,
  paidUaScale,
}

/// Immutable specification for a single milestone pricing wave.
class FoundingWavePlan {
  const FoundingWavePlan({
    required this.id,
    required this.waveNumber,
    required this.displayName,
    required this.minUserNumber,
    required this.maxUserNumber,
    required this.trialDays,
    required this.monthlyPriceCents,
    required this.annualPriceCents,
    required this.goldenTicketsGranted,
    required this.isGrandfatheredForever,
  });

  final FoundingWaveId id;
  final int waveNumber;
  final String displayName;
  final int minUserNumber;

  /// Null for an unbounded top wave.
  final int? maxUserNumber;
  final int trialDays;
  final int monthlyPriceCents;
  final int annualPriceCents;
  final int goldenTicketsGranted;
  final bool isGrandfatheredForever;

  /// Proactive trust reminder day sent 3 days before trial converts to billing.
  int get trialReminderDay => (trialDays - 3).clamp(1, trialDays);

  /// Annual savings percentage compared to paying monthly for 12 months.
  double get annualDiscountPercent {
    final twelveMonths = monthlyPriceCents * 12;
    if (twelveMonths <= 0) return 0.0;
    return ((twelveMonths - annualPriceCents) / twelveMonths) * 100.0;
  }

  /// Remaining spots in this wave for a given current user count, or null if
  /// the wave is unbounded.
  int? spotsRemaining(int currentUserCount) {
    final cap = maxUserNumber;
    if (cap == null) return null;
    return (cap - currentUserCount).clamp(0, cap - minUserNumber + 1);
  }
}

/// Pure domain catalog implementing MindSpend's 5-Wave Founding Pricing ladder.
abstract final class FoundingWavePricing {
  static const FoundingWavePlan wave1 = FoundingWavePlan(
    id: FoundingWaveId.genesisFounders,
    waveNumber: 1,
    displayName: 'Genesis Founders',
    minUserNumber: 1,
    maxUserNumber: 100,
    trialDays: 60,
    monthlyPriceCents: 200,
    annualPriceCents: 1900,
    goldenTicketsGranted: 3,
    isGrandfatheredForever: true,
  );

  static const FoundingWavePlan wave2 = FoundingWavePlan(
    id: FoundingWaveId.earlyBelievers,
    waveNumber: 2,
    displayName: 'Early Believers',
    minUserNumber: 101,
    maxUserNumber: 300,
    trialDays: 45,
    monthlyPriceCents: 250,
    annualPriceCents: 2400,
    goldenTicketsGranted: 3,
    isGrandfatheredForever: true,
  );

  static const FoundingWavePlan wave3 = FoundingWavePlan(
    id: FoundingWaveId.growthPioneers,
    waveNumber: 3,
    displayName: 'Growth Pioneers',
    minUserNumber: 301,
    maxUserNumber: 999,
    trialDays: 40,
    monthlyPriceCents: 300,
    annualPriceCents: 2900,
    goldenTicketsGranted: 2,
    isGrandfatheredForever: true,
  );

  static const FoundingWavePlan wave4 = FoundingWavePlan(
    id: FoundingWaveId.publicLaunch,
    waveNumber: 4,
    displayName: 'Public Launch',
    minUserNumber: 1000,
    maxUserNumber: 4999,
    trialDays: 30,
    monthlyPriceCents: 500,
    annualPriceCents: 4900,
    goldenTicketsGranted: 0,
    isGrandfatheredForever: true,
  );

  static const FoundingWavePlan wave5 = FoundingWavePlan(
    id: FoundingWaveId.paidUaScale,
    waveNumber: 5,
    displayName: 'Pro Scale',
    minUserNumber: 5000,
    maxUserNumber: null,
    trialDays: 14,
    monthlyPriceCents: 799,
    annualPriceCents: 5999,
    goldenTicketsGranted: 0,
    isGrandfatheredForever: false,
  );

  static const List<FoundingWavePlan> allWaves = <FoundingWavePlan>[
    wave1,
    wave2,
    wave3,
    wave4,
    wave5,
  ];

  /// Resolves the active wave for a 1-indexed [userNumber].
  static FoundingWavePlan forUserNumber(int userNumber) {
    final normalized = userNumber < 1 ? 1 : userNumber;
    for (final wave in allWaves) {
      final cap = wave.maxUserNumber;
      if (normalized >= wave.minUserNumber &&
          (cap == null || normalized <= cap)) {
        return wave;
      }
    }
    return wave5;
  }
}
