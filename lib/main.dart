import 'package:material_ui/material_ui.dart';

import 'domain/models/budget_settings.dart';
import 'domain/models/founding_wave.dart';
import 'domain/services/budget_engine.dart';

void main() {
  runApp(const MindSpendApp());
}

/// Root widget for MindSpend (Milestone 1 shell; full UI arrives in Milestones 2-4).
class MindSpendApp extends StatelessWidget {
  const MindSpendApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = BudgetSettings.defaults();
    const budgetEngine = BudgetEngine();
    final snapshot = budgetEngine.evaluate(
      settings: settings,
      transactions: const [],
      now: DateTime.now(),
    );
    final wave1 = FoundingWavePricing.forUserNumber(1);

    return MaterialApp(
      title: 'MindSpend',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF10B981),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text(
                  'MindSpend',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  'Daily Safe-to-Spend: '
                  '${settings.currencySymbol}'
                  '${(snapshot.remainingTodayCents / 100).toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  '${wave1.displayName}: ${wave1.trialDays} days free',
                  style: const TextStyle(fontSize: 13, color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
