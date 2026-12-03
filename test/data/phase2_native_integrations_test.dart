import 'package:flutter_test/flutter_test.dart';
import 'package:furlo/data/repositories/finance_repository.dart';
import 'package:furlo/data/services/analytics_service.dart';
import 'package:furlo/data/services/billing_bridge_service.dart';
import 'package:furlo/data/services/flutter_local_notification_service.dart';
import 'package:furlo/data/services/home_widget_sync_service.dart';
import 'package:furlo/data/services/local_storage_service.dart';
import 'package:furlo/data/services/notification_service.dart';
import 'package:furlo/data/services/subscription_service.dart';
import 'package:furlo/domain/models/founding_wave.dart';
import 'package:furlo/domain/models/impulse_item.dart';
import 'package:furlo/domain/models/transaction_item.dart';
import 'package:furlo/domain/services/share_intent_parser.dart';
import 'package:furlo/ui/core/theme/app_theme.dart';

void main() {
  group('ShareIntentParser', () {
    const parser = ShareIntentParser();

    test('extracts title, dollar price, and URL from Amazon share text', () {
      const raw =
          'Check out Sony WH-1000XM5 Headphones \$349.99 https://www.amazon.com/dp/B09XS7JWHH';
      final parsed = parser.parseSharedText(raw);

      expect(parsed.title, equals('Sony WH-1000XM5 Headphones'));
      expect(parsed.priceCents, equals(34999));
      expect(parsed.sourceUrl, equals('https://www.amazon.com/dp/B09XS7JWHH'));
      expect(parsed.inferredTrigger, equals(EmotionalTrigger.lateNightScroll));
    });

    test(
      'infers Sale FOMO and clean brand title from bare TikTok Shop link',
      () {
        const raw =
            '50% off limited drop https://shop.tiktok.com/view/product/123';
        final parsed = parser.parseSharedText(raw);

        expect(parsed.inferredTrigger, equals(EmotionalTrigger.saleFomo));
        expect(
          parsed.sourceUrl,
          equals('https://shop.tiktok.com/view/product/123'),
        );
        expect(parsed.priceCents, equals(4500)); // fallback default
      },
    );

    test('parses furlo://vault and furlo://buddy-vote deep links', () {
      final vaultUri = Uri.parse(
        'furlo://vault?title=Espresso+Machine&price=189.50&url=https://amazon.com/dp/1',
      );
      final vaultParsed = parser.parseVaultDeepLink(vaultUri);
      expect(vaultParsed, isNotNull);
      expect(vaultParsed!.title, equals('Espresso Machine'));
      expect(vaultParsed.priceCents, equals(18950));
      expect(vaultParsed.sourceUrl, equals('https://amazon.com/dp/1'));

      final voteUri = Uri.parse(
        'furlo://buddy-vote?itemId=imp_42&vote=talkOutOfIt',
      );
      final voteParsed = parser.parseBuddyVoteDeepLink(voteUri);
      expect(voteParsed, isNotNull);
      expect(voteParsed!.itemId, equals('imp_42'));
      expect(voteParsed.vote, equals(BuddyVote.talkOutOfIt));
    });
  });

  group('HomeWidgetSyncService integration with FinanceRepository', () {
    test(
      'pushes updated widget snapshot on expense, vault park, and theme change',
      () async {
        final storage = LocalStorageService(InMemoryKeyValueStore());
        final widgetSync = InMemoryHomeWidgetSyncService();
        final repo = FinanceRepository(
          storage: storage,
          notifications: LocalNotificationService(),
          analytics: LocalAnalyticsService(),
          subscriptions: LocalSubscriptionService(storage),
          homeWidgetSync: widgetSync,
        );

        await repo.loadAll();
        expect(widgetSync.syncCount, equals(1));
        expect(widgetSync.lastSynced!.formattedSafeToSpend, equals(r'$50.00'));

        final now = DateTime.now();
        await repo.logExpense(
          TransactionItem(
            id: 'tx_w1',
            title: 'Matcha',
            amountCents: 600,
            intent: SpendIntent.want,
            timestamp: now,
          ),
        );
        expect(widgetSync.lastSynced!.formattedSafeToSpend, equals(r'$44.00'));

        await repo.parkFromSharedText(
          'Mechanical Keyboard \$129.00 https://amazon.com/dp/B123',
          now: now,
        );
        expect(widgetSync.lastSynced!.activeVaultCount, equals(1));

        await repo.setTheme(AppThemeId.nordicFrost);
        expect(
          widgetSync.lastSynced!.themeId,
          equals(AppThemeId.nordicFrost.name),
        );
      },
    );
  });

  group('BillingBridgeService & FlutterLocalNotificationService', () {
    test(
      'builds exact Founding Wave Stripe checkout & Buddy Vote URIs',
      () async {
        final bridge = FakeBillingBridgeService();

        final checkout = bridge.buildWaveCheckoutUri(
          wave: FoundingWavePricing.wave1,
          cycle: BillingCycle.annual,
        );
        expect(checkout.host, equals('enclined.com'));
        expect(checkout.path, equals('/furlo/checkout'));
        expect(checkout.queryParameters['wave'], equals('1'));
        expect(checkout.queryParameters['trial_days'], equals('60'));
        expect(checkout.queryParameters['price_cents'], equals('1900'));

        final ok = await bridge.launchExternalUri(checkout);
        expect(ok, isTrue);
        expect(bridge.launchedUris, contains(checkout));

        final item = ImpulseItem(
          id: 'imp_9',
          title: 'AirPods Max',
          priceCents: 49900,
          createdAt: DateTime(2026, 11, 20),
        );
        final voteUri = bridge.buildBuddyVoteShareUri(item);
        expect(voteUri.path, equals('/furlo/vote'));
        expect(voteUri.queryParameters['itemId'], equals('imp_9'));
        expect(voteUri.queryParameters['price'], equals('499.00'));

        final ticketUri = bridge.buildGoldenTicketInviteUri(
          waveNumber: 1,
          referralCode: 'FOUNDER-W1',
        );
        expect(ticketUri.path, equals('/furlo/founder-invite'));
        expect(ticketUri.queryParameters['wave'], equals('1'));
      },
    );

    test(
      'FlutterLocalNotificationService generates deterministic positive IDs',
      () {
        final idA = FlutterLocalNotificationService.notificationIdForVaultItem(
          'imp_123',
        );
        final idB = FlutterLocalNotificationService.notificationIdForVaultItem(
          'imp_123',
        );
        final idC = FlutterLocalNotificationService.notificationIdForVaultItem(
          'imp_999',
        );
        expect(idA, equals(idB));
        expect(idA, greaterThanOrEqualTo(2000));
        expect(idA, isNot(equals(idC)));
      },
    );
  });
}
