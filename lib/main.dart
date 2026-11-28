import 'package:material_ui/material_ui.dart';

import 'data/repositories/finance_repository.dart';
import 'data/services/analytics_service.dart';
import 'data/services/local_storage_service.dart';
import 'data/services/notification_service.dart';
import 'data/services/subscription_service.dart';
import 'domain/models/founding_wave.dart';
import 'ui/core/theme/app_theme.dart';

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

/// Root MindSpend application wired to [ThemeController] and [FinanceRepository].
class MindSpendApp extends StatelessWidget {
  const MindSpendApp({
    super.key,
    required this.repository,
    required this.themeController,
  });

  /// Convenience factory for tests and isolated previews using in-memory storage.
  factory MindSpendApp.inMemory({Key? key}) {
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
    );
  }

  final FinanceRepository repository;
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (BuildContext context, _) {
        return MaterialApp(
          title: 'MindSpend',
          debugShowCheckedModeBanner: false,
          theme: themeController.themeData,
          home: _MilestoneTwoShell(
            repository: repository,
            themeController: themeController,
          ),
        );
      },
    );
  }
}

class _MilestoneTwoShell extends StatelessWidget {
  const _MilestoneTwoShell({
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
    final wave1 = FoundingWavePricing.forUserNumber(1);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    'MindSpend',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: p.textPrimary,
                    ),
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
                          '${wave1.displayName}: ${wave1.trialDays} days free',
                          style: TextStyle(fontSize: 13, color: p.textMuted),
                        ),
                      ],
                    ),
                  ),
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
