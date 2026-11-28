import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../dashboard/views/dashboard_view.dart';
import '../../impulse_vault/views/impulse_vault_view.dart';
import '../../insights/views/insights_view.dart';
import '../../settings/views/settings_view.dart';
import '../view_models/home_view_model.dart';

/// 4-tab main application shell (Today, Vault, Insights, Settings).
class AppShellView extends StatefulWidget {
  const AppShellView({
    super.key,
    required this.viewModel,
    required this.themeController,
  });

  final HomeViewModel viewModel;
  final ThemeController themeController;

  @override
  State<AppShellView> createState() => _AppShellViewState();
}

class _AppShellViewState extends State<AppShellView> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (BuildContext context, _) {
        final activeVaultCount = widget.viewModel.activeVaultItems.length;

        final body = switch (_selectedIndex) {
          0 => DashboardView(
            viewModel: widget.viewModel,
            onOpenVault: () => setState(() => _selectedIndex = 1),
          ),
          1 => ImpulseVaultView(viewModel: widget.viewModel),
          2 => InsightsView(
            viewModel: widget.viewModel,
            onOpenVault: () => setState(() => _selectedIndex = 1),
          ),
          _ => SettingsView(
            viewModel: widget.viewModel,
            themeController: widget.themeController,
          ),
        };

        return Scaffold(
          backgroundColor: p.canvas,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: body,
              ),
            ),
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            backgroundColor: p.surfaceCard,
            indicatorColor: p.accentSoft,
            onDestinationSelected: (int index) =>
                setState(() => _selectedIndex = index),
            destinations: <NavigationDestination>[
              const NavigationDestination(
                icon: Icon(Icons.shield_outlined),
                selectedIcon: Icon(Icons.shield),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: activeVaultCount > 0,
                  label: Text(
                    '$activeVaultCount',
                    semanticsLabel: '$activeVaultCount active vault items',
                  ),
                  child: const Icon(Icons.hourglass_bottom_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: activeVaultCount > 0,
                  label: Text(
                    '$activeVaultCount',
                    semanticsLabel: '$activeVaultCount active vault items',
                  ),
                  child: const Icon(Icons.hourglass_bottom),
                ),
                label: 'Vault',
              ),
              const NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'Insights',
              ),
              const NavigationDestination(
                icon: Icon(Icons.tune_outlined),
                selectedIcon: Icon(Icons.tune),
                label: 'Settings',
              ),
            ],
          ),
        );
      },
    );
  }
}
