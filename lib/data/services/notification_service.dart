import '../../domain/models/impulse_item.dart';

/// Descriptor for a locally scheduled retention notification.
class ScheduledReminder {
  const ScheduledReminder({
    required this.id,
    required this.title,
    required this.body,
    required this.scheduledAt,
    required this.category,
  });

  final String id;
  final String title;
  final String body;
  final DateTime scheduledAt;
  final String category;
}

/// Contract for local retention notifications (24h Vault expiry, Evening
/// Wind-Down check-in, and T-3 Day Founding Wave trial trust alert).
abstract interface class NotificationService {
  Future<bool> requestPermission();
  Future<void> scheduleVaultExpiry(
    ImpulseItem item, {
    required String goalName,
  });
  Future<void> cancelVaultExpiry(String itemId);
  Future<void> scheduleEveningWindDown({
    required int hour,
    required int minute,
  });
  Future<void> scheduleTrialTrustReminder({
    required DateTime reminderDate,
    required int waveNumber,
  });
}

/// In-memory local notification scheduler for MVP and deterministic tests.
/// Ready to wrap `flutter_local_notifications` when deploying to iOS/Android.
class LocalNotificationService implements NotificationService {
  bool _permissionGranted = false;
  final Map<String, ScheduledReminder> _scheduled =
      <String, ScheduledReminder>{};

  bool get permissionGranted => _permissionGranted;

  List<ScheduledReminder> get scheduledReminders =>
      List<ScheduledReminder>.unmodifiable(_scheduled.values);

  @override
  Future<bool> requestPermission() async {
    _permissionGranted = true;
    return true;
  }

  @override
  Future<void> scheduleVaultExpiry(
    ImpulseItem item, {
    required String goalName,
  }) async {
    final dollars = (item.priceCents / 100).toStringAsFixed(0);
    _scheduled['vault_${item.id}'] = ScheduledReminder(
      id: 'vault_${item.id}',
      title: '${item.cooldownHours}h passed on "${item.title}"',
      body: 'Still want it, or keep \$$dollars toward $goalName?',
      scheduledAt: item.expiresAt,
      category: 'vault_expiry',
    );
  }

  @override
  Future<void> cancelVaultExpiry(String itemId) async {
    _scheduled.remove('vault_$itemId');
  }

  @override
  Future<void> scheduleEveningWindDown({
    required int hour,
    required int minute,
  }) async {
    final now = DateTime.now();
    var target = DateTime(now.year, now.month, now.day, hour, minute);
    if (!target.isAfter(now)) {
      target = target.add(const Duration(days: 1));
    }
    _scheduled['evening_wind_down'] = ScheduledReminder(
      id: 'evening_wind_down',
      title: '15-second Wind-Down Check-In',
      body:
          'Did you have a No-Spend Day today? Tap once to protect your streak.',
      scheduledAt: target,
      category: 'wind_down',
    );
  }

  @override
  Future<void> scheduleTrialTrustReminder({
    required DateTime reminderDate,
    required int waveNumber,
  }) async {
    _scheduled['trial_trust_reminder'] = ScheduledReminder(
      id: 'trial_trust_reminder',
      title: 'Heads up — 3 days left in your Wave $waveNumber trial',
      body: 'Check your rescued savings or cancel anytime in 1 tap.',
      scheduledAt: reminderDate,
      category: 'trial_reminder',
    );
  }
}
