import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/models/impulse_item.dart';
import 'notification_service.dart';

/// Production [NotificationService] backed by `flutter_local_notifications`
/// and `timezone`. Gracefully falls back when running on unsupported platforms
/// or headless test environments.
class FlutterLocalNotificationService implements NotificationService {
  FlutterLocalNotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int _eveningWindDownId = 1001;
  static const int _trialTrustReminderId = 1002;

  static const String _vaultChannelId = 'mindspend_vault_expiry';
  static const String _habitChannelId = 'mindspend_wind_down';
  static const String _trialChannelId = 'mindspend_trial_trust';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<bool> _ensureInitialized() async {
    if (_initialized) return true;
    try {
      tz_data.initializeTimeZones();
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        macOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
        linux: LinuxInitializationSettings(defaultActionName: 'Open MindSpend'),
      );
      await _plugin.initialize(settings: settings);
      _initialized = true;
      return true;
    } on MissingPluginException {
      return false;
    } on UnsupportedError {
      return false;
    }
  }

  /// Deterministic positive 31-bit notification ID for a Vault [itemId].
  static int notificationIdForVaultItem(String itemId) {
    var hash = 0;
    for (final unit in itemId.codeUnits) {
      hash = ((hash * 31) + unit) & 0x3FFFFFFF;
    }
    return 2000 + (hash % 1000000);
  }

  @override
  Future<bool> requestPermission() async {
    if (!await _ensureInitialized()) return false;
    try {
      if (kIsWeb) return true;
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        return await android?.requestNotificationsPermission() ?? false;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        return await ios?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
      if (defaultTargetPlatform == TargetPlatform.macOS) {
        final macos = _plugin
            .resolvePlatformSpecificImplementation<
              MacOSFlutterLocalNotificationsPlugin
            >();
        return await macos?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
      return true;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<void> scheduleVaultExpiry(
    ImpulseItem item, {
    required String goalName,
  }) async {
    if (!await _ensureInitialized()) return;
    final dollars = (item.priceCents / 100).toStringAsFixed(0);
    final scheduled = tz.TZDateTime.from(item.expiresAt.toUtc(), tz.UTC);
    if (!scheduled.isAfter(tz.TZDateTime.now(tz.UTC))) return;

    try {
      await _plugin.zonedSchedule(
        id: notificationIdForVaultItem(item.id),
        title: '${item.cooldownHours}h passed on "${item.title}"',
        body: 'Still want it, or keep \$$dollars toward $goalName?',
        scheduledDate: scheduled,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _vaultChannelId,
            'Cooling-Off Vault Alerts',
            channelDescription: 'Notifies when a 24h-72h Vault timer expires.',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'vault:${item.id}',
      );
    } on MissingPluginException {
      // Safe fallback on unsupported targets.
    }
  }

  @override
  Future<void> cancelVaultExpiry(String itemId) async {
    if (!await _ensureInitialized()) return;
    try {
      await _plugin.cancel(id: notificationIdForVaultItem(itemId));
    } on MissingPluginException {
      // Safe fallback.
    }
  }

  @override
  Future<void> scheduleEveningWindDown({
    required int hour,
    required int minute,
  }) async {
    if (!await _ensureInitialized()) return;
    final now = DateTime.now();
    var target = DateTime(now.year, now.month, now.day, hour, minute);
    if (!target.isAfter(now)) {
      target = target.add(const Duration(days: 1));
    }
    final scheduled = tz.TZDateTime.from(target.toUtc(), tz.UTC);

    try {
      await _plugin.zonedSchedule(
        id: _eveningWindDownId,
        title: '15-second Wind-Down Check-In',
        body: 'Did you have a No-Spend Day? Tap once to protect your streak.',
        scheduledDate: scheduled,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _habitChannelId,
            'Evening Wind-Down',
            channelDescription: 'Daily 15-second mindful spending check-in.',
            importance: Importance.defaultImportance,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'wind_down',
      );
    } on MissingPluginException {
      // Safe fallback.
    }
  }

  @override
  Future<void> scheduleTrialTrustReminder({
    required DateTime reminderDate,
    required int waveNumber,
  }) async {
    if (!await _ensureInitialized()) return;
    final scheduled = tz.TZDateTime.from(reminderDate.toUtc(), tz.UTC);
    if (!scheduled.isAfter(tz.TZDateTime.now(tz.UTC))) return;

    try {
      await _plugin.zonedSchedule(
        id: _trialTrustReminderId,
        title: 'Heads up — 3 days left in your Wave $waveNumber trial',
        body: 'Review your rescued savings or cancel anytime in 1 tap.',
        scheduledDate: scheduled,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _trialChannelId,
            'Trial Reminders',
            channelDescription: 'Proactive T-3 day Founding Wave heads-up.',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'trial_reminder',
      );
    } on MissingPluginException {
      // Safe fallback.
    }
  }
}
