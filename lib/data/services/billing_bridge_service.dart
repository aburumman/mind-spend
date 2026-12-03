import 'package:url_launcher/url_launcher.dart';

import '../../domain/models/founding_wave.dart';
import '../../domain/models/impulse_item.dart';
import 'subscription_service.dart';

/// Builds and opens external Stripe Web-to-App checkout links, Apple 3.1.2
/// subscription management links, Vault Buddy App Clip vote URLs, and
/// Golden Ticket founder invite links.
abstract interface class BillingBridgeService {
  Uri buildWaveCheckoutUri({
    required FoundingWavePlan wave,
    required BillingCycle cycle,
  });

  Uri buildManageSubscriptionUri();

  Uri buildBuddyVoteShareUri(ImpulseItem item);

  Uri buildGoldenTicketInviteUri({
    required int waveNumber,
    required String referralCode,
  });

  Future<bool> launchExternalUri(Uri uri);
}

/// Production [BillingBridgeService] powered by `package:url_launcher`.
class UrlLauncherBillingBridge implements BillingBridgeService {
  const UrlLauncherBillingBridge({
    this.baseOrigin = 'https://enclined.com/furlo',
  });

  final String baseOrigin;

  @override
  Uri buildWaveCheckoutUri({
    required FoundingWavePlan wave,
    required BillingCycle cycle,
  }) {
    final priceCents = cycle == BillingCycle.annual
        ? wave.annualPriceCents
        : wave.monthlyPriceCents;
    return Uri.parse('$baseOrigin/checkout').replace(
      queryParameters: <String, String>{
        'wave': '${wave.waveNumber}',
        'cycle': cycle.name,
        'trial_days': '${wave.trialDays}',
        'price_cents': '$priceCents',
      },
    );
  }

  @override
  Uri buildManageSubscriptionUri() => Uri.parse('$baseOrigin/manage-plan');

  @override
  Uri buildBuddyVoteShareUri(ImpulseItem item) {
    return Uri.parse('$baseOrigin/vote').replace(
      queryParameters: <String, String>{
        'itemId': item.id,
        'title': item.title,
        'price': (item.priceCents / 100).toStringAsFixed(2),
      },
    );
  }

  @override
  Uri buildGoldenTicketInviteUri({
    required int waveNumber,
    required String referralCode,
  }) {
    return Uri.parse('$baseOrigin/founder-invite').replace(
      queryParameters: <String, String>{
        'wave': '$waveNumber',
        'code': referralCode,
      },
    );
  }

  @override
  Future<bool> launchExternalUri(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  }
}

/// In-memory [BillingBridgeService] for deterministic widget & unit tests.
class FakeBillingBridgeService extends UrlLauncherBillingBridge {
  FakeBillingBridgeService({super.baseOrigin});

  final List<Uri> launchedUris = <Uri>[];

  @override
  Future<bool> launchExternalUri(Uri uri) async {
    launchedUris.add(uri);
    return true;
  }
}
