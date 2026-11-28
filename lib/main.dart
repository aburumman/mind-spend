import 'package:material_ui/material_ui.dart';

import 'data/repositories/finance_repository.dart';
import 'data/services/analytics_service.dart';
import 'data/services/local_storage_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/subscription_service.dart';
import 'domain/models/impulse_item.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/features/onboarding/view_models/onboarding_view_model.dart';
import 'ui/features/onboarding/views/onboarding_flow_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = LocalStorageService(SharedPreferencesStore());
  final repository = FinanceRepository(
    storage: storage,
    notifications: LocalNotificationService(),
    analytics: LocalAnalyticsService(),
    subscriptions: LocalSubscriptionService(storage),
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
/// and the v2.5 Sub-90s Guest Onboarding flow.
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
  }

  @override
  void dispose() {
    _onboardingViewModel.dispose();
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
              : _HomeShellPreview(
                  repository: widget.repository,
                  themeController: widget.themeController,
                ),
        );
      },
    );
  }
}

class _HomeShellPreview extends StatelessWidget {
  const _HomeShellPreview({
    required this.repository,
    required this.themeController,
  });

  final FinanceRepository repository;
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final state = repository.currentSnapshot();
    final daily = repository.evaluateToday(DateTime.now());
    final activeVaults = state.impulseItems
        .where((ImpulseItem i) => i.isActive)
        .toList();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        'MindSpend',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: p.textPrimary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: state.subscription.isPro
                              ? p.accentSoft
                              : p.vaultSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          state.subscription.isPro
                              ? 'Wave ${state.subscription.waveNumber} Pro'
                              : 'Free Core',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: state.subscription.isPro
                                ? p.accent
                                : p.vaultAccent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[p.heroGradientStart, p.heroGradientEnd],
                      ),
                      border: Border.all(color: p.borderSubtle),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'DAILY SAFE-TO-SPEND',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                            color: p.accent,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${state.settings.currencySymbol}'
                          '${(daily.remainingTodayCents / 100).toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: p.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Goal: ${state.settings.dreamGoal.emoji} ${state.settings.dreamGoal.title}',
                          style: TextStyle(fontSize: 13, color: p.textMuted),
                        ),
                      ],
                    ),
                  ),
                  if (activeVaults.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: p.vaultSoft,
                        border: Border.all(
                          color: p.vaultAccent.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  '⏳ COOLING-OFF VAULT (${activeVaults.length} ACTIVE)',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: p.vaultAccent,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  activeVaults.first.title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: p.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '\$${(activeVaults.first.priceCents / 100).toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: p.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (!state.subscription.isPro &&
                      state.habitState.questVaultParked) ...<Widget>[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: p.surfaceCard,
                        border: Border.all(
                          color: p.accent.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '🚀 3-DAY "\$100 RESCUE" QUEST • '
                            '${(state.habitState.questProgress * 100).round()}% DONE',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: p.accent,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '✅ 1. Park 1 real temptation (Done!)',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: p.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Text(
                    'Theme Studio (${themeController.currentSpec.name})',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: p.textMuted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: AppThemeEngine.allSpecs.map((AppThemeSpec spec) {
                      final selected = spec.id == themeController.currentTheme;
                      return ChoiceChip(
                        label: Text('${spec.emoji} ${spec.name}'),
                        selected: selected,
                        onSelected: (_) => themeController.selectTheme(spec.id),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
