import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mindspend/ui/core/theme/app_theme.dart';

void main() {
  group('AppThemeEngine & ThemeController', () {
    test(
      'provides distinct ThemeData and MindSpendPalette for all 4 themes',
      () {
        expect(AppThemeEngine.allSpecs.length, equals(4));

        for (final spec in AppThemeEngine.allSpecs) {
          final theme = AppThemeEngine.themeFor(spec.id);
          final ext = theme.extension<MindSpendPalette>();
          expect(ext, isNotNull);
          expect(ext!.canvas, equals(spec.palette.canvas));
          expect(theme.brightness, equals(spec.brightness));
        }

        expect(
          AppThemeEngine.themeFor(AppThemeId.warmOatmeal).brightness,
          equals(Brightness.light),
        );
        expect(
          AppThemeEngine.themeFor(AppThemeId.emeraldMint).brightness,
          equals(Brightness.dark),
        );
      },
    );

    test(
      'ThemeController notifies listeners and invokes persistence callback',
      () async {
        AppThemeId? persisted;
        var notifyCount = 0;

        final controller =
            ThemeController(
              onPersist: (AppThemeId id) async {
                persisted = id;
              },
            )..addListener(() {
              notifyCount++;
            });

        await controller.selectTheme(AppThemeId.neonCyber);
        expect(controller.currentTheme, equals(AppThemeId.neonCyber));
        expect(persisted, equals(AppThemeId.neonCyber));
        expect(notifyCount, equals(1));

        // Re-selecting the same theme is a no-op.
        await controller.selectTheme(AppThemeId.neonCyber);
        expect(notifyCount, equals(1));
      },
    );
  });
}
