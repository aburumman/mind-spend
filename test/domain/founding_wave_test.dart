import 'package:flutter_test/flutter_test.dart';
import 'package:mindspend/domain/models/founding_wave.dart';

void main() {
  group('FoundingWavePricing', () {
    test('maps user milestones to exact Founding Waves', () {
      final w1Start = FoundingWavePricing.forUserNumber(1);
      final w1End = FoundingWavePricing.forUserNumber(100);
      expect(w1Start.id, equals(FoundingWaveId.genesisFounders));
      expect(w1End.id, equals(FoundingWaveId.genesisFounders));
      expect(w1Start.trialDays, equals(60));
      expect(w1Start.monthlyPriceCents, equals(200));
      expect(w1Start.annualPriceCents, equals(1900));
      expect(w1Start.trialReminderDay, equals(57));

      final w2 = FoundingWavePricing.forUserNumber(101);
      expect(w2.id, equals(FoundingWaveId.earlyBelievers));
      expect(w2.trialDays, equals(45));
      expect(w2.monthlyPriceCents, equals(250));

      final w3Start = FoundingWavePricing.forUserNumber(301);
      final w3End = FoundingWavePricing.forUserNumber(999);
      expect(w3Start.id, equals(FoundingWaveId.growthPioneers));
      expect(w3End.id, equals(FoundingWaveId.growthPioneers));
      expect(w3Start.trialDays, equals(40));
      expect(w3Start.monthlyPriceCents, equals(300));
      expect(w3Start.trialReminderDay, equals(37));

      final w4 = FoundingWavePricing.forUserNumber(1000);
      expect(w4.id, equals(FoundingWaveId.publicLaunch));
      expect(w4.trialDays, equals(30));
      expect(w4.monthlyPriceCents, equals(500));
      expect(w4.annualPriceCents, equals(4900));

      final w5 = FoundingWavePricing.forUserNumber(5000);
      expect(w5.id, equals(FoundingWaveId.paidUaScale));
      expect(w5.monthlyPriceCents, equals(799));
      expect(w5.spotsRemaining(12000), isNull);
    });

    test('computes spots remaining and annual discount accurately', () {
      expect(FoundingWavePricing.wave1.spotsRemaining(74), equals(26));
      expect(FoundingWavePricing.wave1.spotsRemaining(150), equals(0));
      expect(
        FoundingWavePricing.wave1.annualDiscountPercent,
        greaterThan(20.0),
      );
    });
  });
}
