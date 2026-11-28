import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';

/// Compact snapshot pushed to iOS WidgetKit & Android AppWidget storage so
/// users can glance at Safe-to-Spend & active Vault items from their Home Screen.
class HomeWidgetSnapshot {
  const HomeWidgetSnapshot({
    required this.safeToSpendCents,
    required this.spentTodayCents,
    required this.currencySymbol,
    required this.activeVaultCount,
    required this.streakDays,
    required this.dreamGoalTitle,
    required this.dreamGoalProgressPercent,
    required this.themeId,
    required this.updatedAt,
  });

  final int safeToSpendCents;
  final int spentTodayCents;
  final String currencySymbol;
  final int activeVaultCount;
  final int streakDays;
  final String dreamGoalTitle;
  final int dreamGoalProgressPercent;
  final String themeId;
  final DateTime updatedAt;

  String get formattedSafeToSpend {
    final negative = safeToSpendCents < 0;
    final abs = safeToSpendCents.abs();
    return '${negative ? '-' : ''}$currencySymbol${(abs / 100).toStringAsFixed(2)}';
  }

  Map<String, Object> toWidgetData() => <String, Object>{
    'safe_to_spend_display': formattedSafeToSpend,
    'safe_to_spend_cents': safeToSpendCents,
    'spent_today_cents': spentTodayCents,
    'active_vault_count': activeVaultCount,
    'streak_days': streakDays,
    'dream_goal_title': dreamGoalTitle,
    'dream_goal_progress_pct': dreamGoalProgressPercent,
    'theme_id': themeId,
    'updated_at_iso': updatedAt.toIso8601String(),
  };
}

/// Contract for synchronizing live state to native OS Home/Lock Screen widgets.
abstract interface class HomeWidgetSyncService {
  Future<void> sync(HomeWidgetSnapshot snapshot);
}

/// In-memory recorder used in unit tests and web/desktop environments.
class InMemoryHomeWidgetSyncService implements HomeWidgetSyncService {
  HomeWidgetSnapshot? _lastSynced;
  int _syncCount = 0;

  HomeWidgetSnapshot? get lastSynced => _lastSynced;
  int get syncCount => _syncCount;

  @override
  Future<void> sync(HomeWidgetSnapshot snapshot) async {
    _lastSynced = snapshot;
    _syncCount++;
  }
}

/// Production [HomeWidgetSyncService] backed by `package:home_widget`.
class NativeHomeWidgetSyncService implements HomeWidgetSyncService {
  const NativeHomeWidgetSyncService({
    this.appGroupId = 'group.app.mindspend.widgets',
    this.androidProviderName = 'MindSpendWidgetProvider',
    this.iosWidgetKind = 'MindSpendSafeToSpendWidget',
  });

  final String appGroupId;
  final String androidProviderName;
  final String iosWidgetKind;

  bool get _isMobilePlatform =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<void> sync(HomeWidgetSnapshot snapshot) async {
    if (!_isMobilePlatform) return;
    try {
      await HomeWidget.setAppGroupId(appGroupId);
      final data = snapshot.toWidgetData();
      for (final entry in data.entries) {
        await HomeWidget.saveWidgetData<Object>(
          entry.key,
          entry.value,
          appGroupId: appGroupId,
        );
      }
      await HomeWidget.updateWidget(
        androidName: androidProviderName,
        iOSName: iosWidgetKind,
      );
    } on MissingPluginException {
      // Safe fallback when native widget extension isn't registered yet.
    } on PlatformException {
      // Avoid interrupting core user actions if widget refresh fails.
    }
  }
}
