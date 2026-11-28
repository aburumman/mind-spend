import 'package:flutter_test/flutter_test.dart';
import 'package:mindspend/data/repositories/finance_repository.dart';
import 'package:mindspend/data/services/analytics_service.dart';
import 'package:mindspend/data/services/local_storage_service.dart';
import 'package:mindspend/data/services/notification_service.dart';
import 'package:mindspend/data/services/subscription_service.dart';
import 'package:mindspend/domain/models/budget_settings.dart';
import 'package:mindspend/domain/models/founding_wave.dart';
import 'package:mindspend/domain/models/impulse_item.dart';
import 'package:mindspend/domain/models/transaction_item.dart';
import 'package:mindspend/ui/core/theme/app_theme.dart';

void main() {
  group('FinanceRepository', () {
    late InMemoryKeyValueStore kvStore;
    late LocalStorageService storage;
    late LocalNotificationService notifications;
    late LocalAnalyticsService analytics;
    late LocalSubscriptionService subscriptions;
    late FinanceRepository repo;

    setUp(() {
      kvStore = InMemoryKeyValueStore();
      storage = LocalStorageService(kvStore);
      notifications = LocalNotificationService();
      analytics = LocalAnalyticsService();
      subscriptions = LocalSubscriptionService(storage);
      repo = FinanceRepository(
        storage: storage,
        notifications: notifications,
        analytics: analytics,
        subscriptions: subscriptions,
      );
    });

    test(
      'persists settings, expenses, theme, and onboarding across reloads',
      () async {
        await repo.loadAll();

        final customSettings = BudgetSettings.defaults().copyWith(
          dailyTargetCents: 6000,
          weekendBufferEnabled: true,
          windDownHour: 21,
          windDownMinute: 0,
        );
        await repo.saveSettings(customSettings);
        await repo.setTheme(AppThemeId.warmOatmeal);
        await repo.completeOnboarding();

        await repo.logExpense(
          TransactionItem(
            id: 'tx_1',
            title: 'Matcha Latte',
            amountCents: 650,
            intent: SpendIntent.want,
            timestamp: DateTime(2026, 11, 10, 10, 0),
          ),
        );

        // Re-instantiate repository over the exact same KV store to prove persistence.
        final reloadedRepo = FinanceRepository(
          storage: LocalStorageService(kvStore),
          notifications: LocalNotificationService(),
          analytics: LocalAnalyticsService(),
          subscriptions: LocalSubscriptionService(LocalStorageService(kvStore)),
        );
        final snap = await reloadedRepo.loadAll();

        expect(snap.settings, equals(customSettings));
        expect(snap.themeId, equals(AppThemeId.warmOatmeal));
        expect(snap.hasCompletedOnboarding, isTrue);
        expect(snap.transactions.length, equals(1));
        expect(snap.transactions.first.title, equals('Matcha Latte'));
        expect(
          notifications.scheduledReminders.any(
            (ScheduledReminder r) => r.category == 'wind_down',
          ),
          isTrue,
        );
      },
    );

    test(
      'parks impulse, schedules 24h alert, and funds Dream Goal on Skip & Save',
      () async {
        await repo.loadAll();
        final parkedAt = DateTime(2026, 11, 10, 23, 0);
        final item = ImpulseItem(
          id: 'imp_sneakers',
          title: 'Limited Sneakers',
          priceCents: 12000,
          createdAt: parkedAt,
        );

        final afterPark = await repo.parkImpulse(item);
        expect(afterPark.habitState.questVaultParked, isTrue);
        expect(
          notifications.scheduledReminders.any(
            (ScheduledReminder r) => r.id == 'vault_imp_sneakers',
          ),
          isTrue,
        );

        final resolution = await repo.resolveImpulse(
          'imp_sneakers',
          skipAndSave: true,
          now: parkedAt.add(const Duration(hours: 25)),
        );

        expect(
          resolution.updatedItem.status,
          equals(VaultStatus.skippedAndSaved),
        );
        expect(
          resolution.updatedSettings.dreamGoal.savedAmountCents,
          equals(12000),
        );
        expect(resolution.updatedHabitState.totalRescuedCents, equals(12000));
        expect(
          notifications.scheduledReminders.any(
            (ScheduledReminder r) => r.id == 'vault_imp_sneakers',
          ),
          isFalse,
        );
        expect(
          analytics.events.map((AnalyticsEvent e) => e.name),
          containsAll(<String>['vault_item_added', 'vault_item_resolved']),
        );
      },
    );

    test(
      'starts Founding Wave 1 trial with 3 Golden Tickets and T-3 reminder',
      () async {
        await repo.loadAll();
        final now = DateTime(2026, 11, 1, 12, 0);

        final sub = await repo.startFoundingWaveTrial(
          wave: FoundingWavePricing.wave1,
          cycle: BillingCycle.annual,
          now: now,
        );

        expect(sub.isPro, isTrue);
        expect(sub.waveNumber, equals(1));
        expect(sub.activePriceCents, equals(1900));
        expect(sub.goldenTicketsRemaining, equals(3));
        expect(sub.trialEndsAt, equals(now.add(const Duration(days: 60))));
        expect(
          notifications.scheduledReminders.any(
            (ScheduledReminder r) =>
                r.category == 'trial_reminder' &&
                r.scheduledAt == now.add(const Duration(days: 57)),
          ),
          isTrue,
        );

        final afterTicket = await subscriptions.consumeGoldenTicket();
        expect(afterTicket.goldenTicketsRemaining, equals(2));
      },
    );

    test(
      'logs Splurge-Pass expense without penalizing Safe-to-Spend',
      () async {
        await repo.loadAll();
        final day = DateTime(2026, 11, 15, 20, 0);

        await repo.logExpense(
          TransactionItem(
            id: 'tx_splurge',
            title: 'Anniversary Dinner',
            amountCents: 15000,
            intent: SpendIntent.want,
            timestamp: day,
          ),
          useSplurgePass: true,
        );

        expect(repo.remainingSplurgePasses(day), equals(1));
        final daily = repo.evaluateToday(day);
        expect(daily.spentTodayCents, equals(0));
        expect(daily.splurgeExemptTodayCents, equals(15000));
        expect(daily.remainingTodayCents, equals(5000));
      },
    );
  });
}
