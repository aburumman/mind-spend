import 'package:flutter_test/flutter_test.dart';
import 'package:mindspend/data/repositories/finance_repository.dart';
import 'package:mindspend/data/services/analytics_service.dart';
import 'package:mindspend/data/services/local_storage_service.dart';
import 'package:mindspend/data/services/notification_service.dart';
import 'package:mindspend/data/services/subscription_service.dart';
import 'package:mindspend/domain/models/founding_wave.dart';
import 'package:mindspend/ui/features/onboarding/view_models/onboarding_view_model.dart';

void main() {
  group('OnboardingViewModel', () {
    late LocalStorageService storage;
    late LocalNotificationService notifications;
    late LocalAnalyticsService analytics;
    late FinanceRepository repo;

    setUp(() {
      storage = LocalStorageService(InMemoryKeyValueStore());
      notifications = LocalNotificationService();
      analytics = LocalAnalyticsService();
      repo = FinanceRepository(
        storage: storage,
        notifications: notifications,
        analytics: analytics,
        subscriptions: LocalSubscriptionService(storage),
      );
    });

    test('computes Annual Impulse Leak, projected rescue, and life hours', () {
      final vm = OnboardingViewModel(repository: repo);
      expect(vm.annualLeakDollars, equals(45 * 52));
      expect(vm.projectedAnnualRescueDollars, equals((2340 * 0.70).round()));
      expect(vm.annualLifeHoursCost, equals((2340 / 28).round()));

      vm.setWeeklyImpulseDollars(100);
      expect(vm.annualLeakDollars, equals(5200));
      expect(vm.projectedAnnualRescueDollars, equals(3640));
    });

    test('resolves active Founding Wave from currentUserNumber', () {
      final w1 = OnboardingViewModel(repository: repo, currentUserNumber: 74);
      expect(w1.activeWave.id, equals(FoundingWaveId.genesisFounders));
      expect(w1.activeWave.trialDays, equals(60));
      expect(w1.activeWavePriceCents, equals(1900)); // default annual

      w1.selectBillingCycle(BillingCycle.monthly);
      expect(w1.activeWavePriceCents, equals(200));

      final w3 = OnboardingViewModel(repository: repo, currentUserNumber: 450);
      expect(w3.activeWave.id, equals(FoundingWaveId.growthPioneers));
      expect(w3.activeWave.trialDays, equals(40));
      expect(w3.activeWave.monthlyPriceCents, equals(300));
    });

    test(
      'parks real temptation, primes push, and claims Wave 1 trial cleanly',
      () async {
        final fixedNow = DateTime(2026, 11, 20, 21, 0);
        final vm = OnboardingViewModel(
          repository: repo,
          currentUserNumber: 55,
          clock: () => fixedNow,
        );

        vm.selectDailyPresetCents(3000);
        vm.setFirstTemptation(title: 'Sneakers Drop', priceCents: 9500);
        await vm.parkFirstTemptationAndContinue();

        expect(vm.vaultItemParked, isTrue);
        expect(repo.currentSnapshot().impulseItems.length, equals(1));
        expect(repo.currentSnapshot().habitState.questVaultParked, isTrue);

        await vm.handleNotificationChoice(enable: true);
        expect(vm.pushPermissionGranted, isTrue);
        expect(notifications.permissionGranted, isTrue);

        await vm.claimFoundingWaveTrial();
        final snap = repo.currentSnapshot();
        expect(snap.hasCompletedOnboarding, isTrue);
        expect(snap.subscription.isPro, isTrue);
        expect(snap.subscription.waveNumber, equals(1));
        expect(snap.subscription.goldenTicketsRemaining, equals(3));
        expect(snap.settings.dailyTargetCents, equals(3000));
      },
    );

    test(
      'continuing free still arms real Vault item and 33% 3-Day Quest',
      () async {
        final vm = OnboardingViewModel(repository: repo);
        vm.setFirstTemptation(title: 'DoorDash Craving', priceCents: 2800);

        await vm.continueFreeWithQuest();
        final snap = repo.currentSnapshot();

        expect(snap.hasCompletedOnboarding, isTrue);
        expect(snap.subscription.isPro, isFalse);
        expect(snap.impulseItems.length, equals(1));
        expect(snap.habitState.questVaultParked, isTrue);
        expect(snap.habitState.questCompletedSteps, equals(1));
      },
    );
  });
}
