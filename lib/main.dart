import 'package:material_ui/material_ui.dart';

import 'data/repositories/finance_repository.dart';
import 'data/services/analytics_service.dart';
import 'data/services/flutter_local_notification_service.dart';
import 'data/services/home_widget_sync_service.dart';
import 'data/services/local_storage_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/subscription_service.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/features/home/view_models/home_view_model.dart';
import 'ui/features/home/views/app_shell_view.dart';
import 'ui/features/onboarding/view_models/onboarding_view_model.dart';
import 'ui/features/onboarding/views/onboarding_flow_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = LocalStorageService(SharedPreferencesStore());
  final repository = FinanceRepository(
    storage: storage,
    notifications: FlutterLocalNotificationService(),
    analytics: LocalAnalyticsService(),
    subscriptions: LocalSubscriptionService(storage),
    homeWidgetSync: const NativeHomeWidgetSyncService(),
  );
  final snapshot = await repository.loadAll();
  final themeController = ThemeController(
    initialTheme: snapshot.themeId,
    onPersist: repository.setTheme,
  );
  runApp(
    MindSpendApp(repository: repository, themeController: themeController),
  );
}

/// Root MindSpend application wired to [ThemeController], [FinanceRepository],
/// v2.5 Sub-90s Guest Onboarding, and the 4-tab [AppShellView].
class MindSpendApp extends StatefulWidget {
  const MindSpendApp({
    super.key,
    required this.repository,
    required this.themeController,
    this.initialUserNumber = 74,
    this.skipOnboarding = false,
  });

  /// Convenience factory for tests and isolated previews using in-memory storage.
  factory MindSpendApp.inMemory({
    Key? key,
    int initialUserNumber = 74,
    bool skipOnboarding = false,
  }) {
    final storage = LocalStorageService(InMemoryKeyValueStore());
    final repository = FinanceRepository(
      storage: storage,
      notifications: LocalNotificationService(),
      analytics: LocalAnalyticsService(),
      subscriptions: LocalSubscriptionService(storage),
    );
    final themeController = ThemeController(onPersist: repository.setTheme);
    return MindSpendApp(
      key: key,
      repository: repository,
      themeController: themeController,
      initialUserNumber: initialUserNumber,
      skipOnboarding: skipOnboarding,
    );
  }

  final FinanceRepository repository;
  final ThemeController themeController;
  final int initialUserNumber;
  final bool skipOnboarding;

  @override
  State<MindSpendApp> createState() => _MindSpendAppState();
}

class _MindSpendAppState extends State<MindSpendApp> {
  late bool _showOnboarding;
  late final OnboardingViewModel _onboardingViewModel;
  late final HomeViewModel _homeViewModel;

  @override
  void initState() {
    super.initState();
    _showOnboarding =
        !widget.skipOnboarding &&
        !widget.repository.currentSnapshot().hasCompletedOnboarding;
    _onboardingViewModel = OnboardingViewModel(
      repository: widget.repository,
      currentUserNumber: widget.initialUserNumber,
    );
    _homeViewModel = HomeViewModel(repository: widget.repository);
  }

  @override
  void dispose() {
    _onboardingViewModel.dispose();
    _homeViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.themeController,
      builder: (BuildContext context, _) {
        return MaterialApp(
          title: 'MindSpend',
          debugShowCheckedModeBanner: false,
          theme: widget.themeController.themeData,
          home: _showOnboarding
              ? OnboardingFlowView(
                  viewModel: _onboardingViewModel,
                  onCompleted: () => setState(() => _showOnboarding = false),
                )
              : AppShellView(
                  viewModel: _homeViewModel,
                  themeController: widget.themeController,
                ),
        );
      },
    );
  }
}
