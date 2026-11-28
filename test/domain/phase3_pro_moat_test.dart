import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindspend/data/repositories/finance_repository.dart';
import 'package:mindspend/data/services/analytics_service.dart';
import 'package:mindspend/data/services/local_storage_service.dart';
import 'package:mindspend/data/services/notification_service.dart';
import 'package:mindspend/data/services/subscription_service.dart';
import 'package:mindspend/domain/models/budget_settings.dart';
import 'package:mindspend/domain/models/impulse_item.dart';
import 'package:mindspend/domain/models/recurring_subscription.dart';
import 'package:mindspend/domain/models/transaction_item.dart';
import 'package:mindspend/domain/models/user_habit_state.dart';
import 'package:mindspend/domain/services/backup_export_service.dart';
import 'package:mindspend/domain/services/spending_pattern_coach.dart';
import 'package:mindspend/domain/services/vampire_radar_engine.dart';
import 'package:mindspend/main.dart';
import 'package:mindspend/ui/core/theme/app_theme.dart';

void main() {
  group('VampireRadarEngine', () {
    const engine = VampireRadarEngine();

    test(
      'annualizes weekly, monthly, and yearly subscriptions & slayed savings',
      () {
        final now = DateTime(2026, 6, 10);
        final subs = <RecurringSubscription>[
          RecurringSubscription(
            id: 's1',
            name: 'Streaming Pro',
            amountCents: 2000, // $20/mo => $240/yr
            cadence: RecurringCadence.monthly,
            addedAt: now,
          ),
          RecurringSubscription(
            id: 's2',
            name: 'Weekly Coffee Box',
            amountCents: 1000, // $10/wk => $520/yr
            cadence: RecurringCadence.weekly,
            addedAt: now,
          ),
          RecurringSubscription(
            id: 's3',
            name: 'Old Gym App',
            amountCents: 12000, // $120/yr (slayed)
            cadence: RecurringCadence.yearly,
            addedAt: now,
            isActive: false,
            cancelledAt: now,
          ),
        ];

        final summary = engine.analyze(subs);
        expect(summary.activeCount, 2);
        expect(summary.slayedCount, 1);
        expect(summary.activeAnnualTotalCents, 76000);
        expect(summary.activeMonthlyTotalCents, 6333);
        expect(summary.slayedAnnualSavingsCents, 12000);
        expect(summary.biggestDrain?.id, 's2');

        const goal = DreamGoal(
          id: 'kyoto',
          title: 'Kyoto Trip',
          emoji: '🇯🇵',
          targetAmountCents: 100000,
        );
        expect(summary.goalPercentCoveredByActive(goal), 76);
      },
    );
  });

  group('SpendingPatternCoach', () {
    const coach = SpendingPatternCoach();

    test(
      'detects late-night impulse pattern, weekend spike, and vampire drain',
      () {
        final settings = BudgetSettings.defaults().copyWith(
          weekendBufferEnabled: false,
        );
        final transactions = <TransactionItem>[
          // Weekday: Tuesday $15
          TransactionItem(
            id: 't1',
            title: 'Lunch',
            amountCents: 1500,
            intent: SpendIntent.need,
            timestamp: DateTime(2026, 6, 9, 13, 0),
          ),
          // Weekend: Saturday 10:30 PM $45 want
          TransactionItem(
            id: 't2',
            title: 'Late Night Gadgets',
            amountCents: 4500,
            intent: SpendIntent.want,
            timestamp: DateTime(2026, 6, 13, 22, 30),
          ),
        ];
        final impulses = <ImpulseItem>[
          ImpulseItem(
            id: 'i1',
            title: 'Sneakers',
            priceCents: 14000,
            createdAt: DateTime(2026, 6, 13, 23, 15),
          ),
        ];
        final subs = <RecurringSubscription>[
          RecurringSubscription(
            id: 'v1',
            name: 'Mega Stream',
            amountCents: 2500, // $300/yr
            cadence: RecurringCadence.monthly,
            addedAt: DateTime(2026, 6, 1),
          ),
        ];

        final insights = coach.generateInsights(
          settings: settings,
          transactions: transactions,
          impulseItems: impulses,
          subscriptions: subs,
          habitState: const UserHabitState(),
        );

        final ids = insights.map((CoachInsight c) => c.id).toList();
        expect(ids, contains('night_shield'));
        expect(ids, contains('weekend_spike'));
        expect(ids, contains('vampire_alert'));
      },
    );

    test('returns calm momentum fallback when no risk patterns exist', () {
      final insights = coach.generateInsights(
        settings: BudgetSettings.defaults(),
        transactions: const <TransactionItem>[],
        impulseItems: const <ImpulseItem>[],
        subscriptions: const <RecurringSubscription>[],
        habitState: const UserHabitState(totalRescuedCents: 12000),
      );
      expect(insights, hasLength(1));
      expect(insights.first.id, 'calm_momentum');
      expect(insights.first.message, contains(r'$120'));
    });
  });

  group('BackupExportService', () {
    const backup = BackupExportService();

    test('encrypts and restores JSON payload with valid passphrase', () {
      final payload = <String, Object?>{
        'version': 1,
        'goal': 'Kyoto Trip',
        'savedCents': 42000,
      };
      final encoded = backup.exportEncrypted(
        payload: payload,
        passphrase: 'calm-vault-pass',
      );
      expect(encoded.startsWith('MSBK1:'), isTrue);

      final restored = backup.importEncrypted(
        encoded: encoded,
        passphrase: 'calm-vault-pass',
      );
      expect(restored['goal'], 'Kyoto Trip');
      expect(restored['savedCents'], 42000);
    });

    test('rejects wrong passphrase and tampered ciphertext', () {
      final encoded = backup.exportEncrypted(
        payload: <String, Object?>{'ok': true},
        passphrase: 'correct-horse',
      );

      expect(
        () => backup.importEncrypted(
          encoded: encoded,
          passphrase: 'wrong-passphrase',
        ),
        throwsFormatException,
      );

      final tampered =
          '${encoded.substring(0, encoded.length - 2)}'
          '${encoded.endsWith('AA') ? 'BB' : 'AA'}';
      expect(
        () => backup.importEncrypted(
          encoded: tampered,
          passphrase: 'correct-horse',
        ),
        throwsFormatException,
      );
    });
  });

  group('FinanceRepository Phase 3 persistence & backup restore', () {
    test('persists subscriptions, Duo partner, and restores encrypted backup into fresh repo', () async {
      final storeA = InMemoryKeyValueStore();
      final storageA = LocalStorageService(storeA);
      final repoA = FinanceRepository(
        storage: storageA,
        notifications: LocalNotificationService(),
        analytics: LocalAnalyticsService(),
        subscriptions: LocalSubscriptionService(storageA),
      );
      await repoA.loadAll();

      final now = DateTime(2026, 6, 15, 20, 0);
      await repoA.setTheme(AppThemeId.neonCyber);
      await repoA.addRecurringSubscription(
        RecurringSubscription(
          id: 'sub_1',
          name: 'Cloud Music',
          amountCents: 1199,
          cadence: RecurringCadence.monthly,
          addedAt: now,
        ),
      );
      await repoA.toggleSubscriptionActive('sub_1', now: now);
      final partner = await repoA.pairDuoPartner('Sam', now: now);
      expect(partner.name, 'Sam');
      expect(partner.inviteCode, startsWith('DUO-'));

      final exported = repoA.exportEncryptedBackup('my-secret-42');

      // Restore into a completely fresh repository
      final storageB = LocalStorageService(InMemoryKeyValueStore());
      final repoB = FinanceRepository(
        storage: storageB,
        notifications: LocalNotificationService(),
        analytics: LocalAnalyticsService(),
        subscriptions: LocalSubscriptionService(storageB),
      );
      await repoB.loadAll();
      final restored = await repoB.importEncryptedBackup(
        exported,
        'my-secret-42',
      );

      expect(restored.themeId, AppThemeId.neonCyber);
      expect(restored.recurringSubscriptions, hasLength(1));
      expect(restored.recurringSubscriptions.first.name, 'Cloud Music');
      expect(restored.recurringSubscriptions.first.isActive, isFalse);
      expect(restored.duoPartner?.name, 'Sam');

      await repoB.unpairDuoPartner();
      expect(repoB.currentSnapshot().duoPartner, isNull);
    });
  });

  group('Phase 3 UI Integration', () {
    testWidgets(
      'Insights Vampire Radar + Settings Duo & Encrypted Backup flow',
      (WidgetTester tester) async {
        await tester.pumpWidget(MindSpendApp.inMemory(skipOnboarding: true));
        await tester.pumpAndSettle();

        // 1. Navigate to Insights tab
        await tester.tap(find.text('Insights'));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('pattern_coach_card')), findsOneWidget);
        expect(find.byKey(const Key('vampire_radar_card')), findsOneWidget);

        // 2. Add a recurring subscription in Vampire Radar
        final addSubBtn = find.byKey(const Key('vampire_add_btn'));
        await tester.scrollUntilVisible(addSubBtn, 200);
        await tester.tap(addSubBtn);
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('vampire_name_field')),
          'Mystery Snack Box',
        );
        await tester.enterText(
          find.byKey(const Key('vampire_price_field')),
          '29.00',
        );
        await tester.tap(find.byKey(const Key('vampire_save_btn')));
        await tester.pumpAndSettle();

        expect(find.text('Mystery Snack Box'), findsOneWidget);

        // Slay the subscription
        await tester.tap(find.text('Slay'));
        await tester.pumpAndSettle();
        expect(find.text('✅ Mystery Snack Box'), findsOneWidget);

        // 3. Navigate to Settings tab -> Pair Duo Partner & test Encrypted Backup
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();

        final pairBtn = find.byKey(const Key('settings_pair_duo_btn'));
        await tester.scrollUntilVisible(pairBtn, 250);
        await tester.tap(pairBtn);
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('duo_partner_name_field')),
          'Jordan',
        );
        await tester.tap(find.byKey(const Key('duo_partner_confirm_btn')));
        await tester.pumpAndSettle();

        expect(find.text('🤝 Paired with Jordan'), findsOneWidget);

        // Open Encrypted Backup sheet & generate MSBK1 backup
        final backupBtn = find.byKey(const Key('settings_open_backup_btn'));
        await tester.scrollUntilVisible(backupBtn, 250);
        await tester.tap(backupBtn);
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('backup_passphrase_field')),
          'vault2026',
        );
        await tester.ensureVisible(find.byKey(const Key('backup_export_btn')));
        await tester.tap(find.byKey(const Key('backup_export_btn')));
        await tester.pumpAndSettle();

        expect(
          find.text('Encrypted MSBK1 backup generated & copied!'),
          findsOneWidget,
        );

        // Verify round-trip Decrypt & Restore directly from the modal
        await tester.ensureVisible(find.byKey(const Key('backup_import_btn')));
        await tester.tap(find.byKey(const Key('backup_import_btn')));
        await tester.pumpAndSettle();

        expect(
          find.text('Encrypted MindSpend backup restored!'),
          findsOneWidget,
        );
      },
    );
  });
}
