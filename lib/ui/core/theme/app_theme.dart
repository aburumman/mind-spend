import 'package:material_ui/material_ui.dart';

/// Identifiers for MindSpend's 4 switchable design systems.
enum AppThemeId { emeraldMint, warmOatmeal, nordicFrost, neonCyber }

/// Extension carrying MindSpend-specific semantic tokens for hero cards,
/// Vault accents, pill badges, and soft surfaces across all 4 themes.
@immutable
class MindSpendPalette extends ThemeExtension<MindSpendPalette> {
  const MindSpendPalette({
    required this.canvas,
    required this.surfaceCard,
    required this.surfaceElevated,
    required this.borderSubtle,
    required this.accent,
    required this.accentSoft,
    required this.onAccent,
    required this.vaultAccent,
    required this.vaultSoft,
    required this.warningAccent,
    required this.warningSoft,
    required this.heroGradientStart,
    required this.heroGradientEnd,
    required this.textPrimary,
    required this.textMuted,
  });

  final Color canvas;
  final Color surfaceCard;
  final Color surfaceElevated;
  final Color borderSubtle;
  final Color accent;
  final Color accentSoft;
  final Color onAccent;
  final Color vaultAccent;
  final Color vaultSoft;
  final Color warningAccent;
  final Color warningSoft;
  final Color heroGradientStart;
  final Color heroGradientEnd;
  final Color textPrimary;
  final Color textMuted;

  @override
  MindSpendPalette copyWith({
    Color? canvas,
    Color? surfaceCard,
    Color? surfaceElevated,
    Color? borderSubtle,
    Color? accent,
    Color? accentSoft,
    Color? onAccent,
    Color? vaultAccent,
    Color? vaultSoft,
    Color? warningAccent,
    Color? warningSoft,
    Color? heroGradientStart,
    Color? heroGradientEnd,
    Color? textPrimary,
    Color? textMuted,
  }) {
    return MindSpendPalette(
      canvas: canvas ?? this.canvas,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      onAccent: onAccent ?? this.onAccent,
      vaultAccent: vaultAccent ?? this.vaultAccent,
      vaultSoft: vaultSoft ?? this.vaultSoft,
      warningAccent: warningAccent ?? this.warningAccent,
      warningSoft: warningSoft ?? this.warningSoft,
      heroGradientStart: heroGradientStart ?? this.heroGradientStart,
      heroGradientEnd: heroGradientEnd ?? this.heroGradientEnd,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
    );
  }

  @override
  MindSpendPalette lerp(ThemeExtension<MindSpendPalette>? other, double t) {
    if (other is! MindSpendPalette) return this;
    return MindSpendPalette(
      canvas: Color.lerp(canvas, other.canvas, t) ?? canvas,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t) ?? surfaceCard,
      surfaceElevated:
          Color.lerp(surfaceElevated, other.surfaceElevated, t) ??
          surfaceElevated,
      borderSubtle:
          Color.lerp(borderSubtle, other.borderSubtle, t) ?? borderSubtle,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t) ?? accentSoft,
      onAccent: Color.lerp(onAccent, other.onAccent, t) ?? onAccent,
      vaultAccent: Color.lerp(vaultAccent, other.vaultAccent, t) ?? vaultAccent,
      vaultSoft: Color.lerp(vaultSoft, other.vaultSoft, t) ?? vaultSoft,
      warningAccent:
          Color.lerp(warningAccent, other.warningAccent, t) ?? warningAccent,
      warningSoft: Color.lerp(warningSoft, other.warningSoft, t) ?? warningSoft,
      heroGradientStart:
          Color.lerp(heroGradientStart, other.heroGradientStart, t) ??
          heroGradientStart,
      heroGradientEnd:
          Color.lerp(heroGradientEnd, other.heroGradientEnd, t) ??
          heroGradientEnd,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
    );
  }
}

/// Metadata & builder for MindSpend's 4 switchable themes.
class AppThemeSpec {
  const AppThemeSpec({
    required this.id,
    required this.name,
    required this.emoji,
    required this.tagline,
    required this.isProOnly,
    required this.brightness,
    required this.palette,
  });

  final AppThemeId id;
  final String name;
  final String emoji;
  final String tagline;
  final bool isProOnly;
  final Brightness brightness;
  final MindSpendPalette palette;
}

/// Builds complete Material 3 [ThemeData] instances for all 4 design systems.
abstract final class AppThemeEngine {
  static const AppThemeSpec emeraldMint = AppThemeSpec(
    id: AppThemeId.emeraldMint,
    name: 'Emerald Mint',
    emoji: '🌿',
    tagline: 'Calm dark fintech clarity',
    isProOnly: false,
    brightness: Brightness.dark,
    palette: MindSpendPalette(
      canvas: Color(0xFF090E15),
      surfaceCard: Color(0xFF0F172A),
      surfaceElevated: Color(0xFF162236),
      borderSubtle: Color(0xFF1E293B),
      accent: Color(0xFF10B981),
      accentSoft: Color(0x2610B981),
      onAccent: Color(0xFF022C22),
      vaultAccent: Color(0xFFA78BFA),
      vaultSoft: Color(0x26A78BFA),
      warningAccent: Color(0xFFFBBF24),
      warningSoft: Color(0x26FBBF24),
      heroGradientStart: Color(0x99064E3B),
      heroGradientEnd: Color(0xFF0F172A),
      textPrimary: Color(0xFFF1F5F9),
      textMuted: Color(0xFF94A3B8),
    ),
  );

  static const AppThemeSpec warmOatmeal = AppThemeSpec(
    id: AppThemeId.warmOatmeal,
    name: 'Warm Oatmeal',
    emoji: '🥐',
    tagline: 'Organic editorial calm',
    isProOnly: false,
    brightness: Brightness.light,
    palette: MindSpendPalette(
      canvas: Color(0xFFF4F1EA),
      surfaceCard: Color(0xFFFFFFFF),
      surfaceElevated: Color(0xFFF3EDE2),
      borderSubtle: Color(0xFFD6CEBE),
      accent: Color(0xFFA63600),
      accentSoft: Color(0x14A63600),
      onAccent: Color(0xFFFFFFFF),
      vaultAccent: Color(0xFF6D28D9),
      vaultSoft: Color(0x1A6D28D9),
      warningAccent: Color(0xFF92400E),
      warningSoft: Color(0x1492400E),
      heroGradientStart: Color(0xFFF3EDE2),
      heroGradientEnd: Color(0xFFEDE5D8),
      textPrimary: Color(0xFF292524),
      textMuted: Color(0xFF57534E),
    ),
  );

  static const AppThemeSpec nordicFrost = AppThemeSpec(
    id: AppThemeId.nordicFrost,
    name: 'Nordic Frost',
    emoji: '❄️',
    tagline: 'Swiss titanium minimalist',
    isProOnly: true,
    brightness: Brightness.dark,
    palette: MindSpendPalette(
      canvas: Color(0xFF0E131F),
      surfaceCard: Color(0xFF182234),
      surfaceElevated: Color(0xFF1F2D45),
      borderSubtle: Color(0xFF25334C),
      accent: Color(0xFF38BDF8),
      accentSoft: Color(0x2638BDF8),
      onAccent: Color(0xFF082F49),
      vaultAccent: Color(0xFFA5B4FC),
      vaultSoft: Color(0x26A5B4FC),
      warningAccent: Color(0xFFFBBF24),
      warningSoft: Color(0x26FBBF24),
      heroGradientStart: Color(0x991E3A5F),
      heroGradientEnd: Color(0xFF131926),
      textPrimary: Color(0xFFF1F5F9),
      textMuted: Color(0xFF94A3B8),
    ),
  );

  static const AppThemeSpec neonCyber = AppThemeSpec(
    id: AppThemeId.neonCyber,
    name: 'Neon Cyber',
    emoji: '⚡',
    tagline: 'Midnight violet & electric cyan',
    isProOnly: true,
    brightness: Brightness.dark,
    palette: MindSpendPalette(
      canvas: Color(0xFF05050B),
      surfaceCard: Color(0xFF110E24),
      surfaceElevated: Color(0xFF1A1538),
      borderSubtle: Color(0xFF271C47),
      accent: Color(0xFF22D3EE),
      accentSoft: Color(0x2622D3EE),
      onAccent: Color(0xFF05050B),
      vaultAccent: Color(0xFFD946EF),
      vaultSoft: Color(0x26D946EF),
      warningAccent: Color(0xFFF9A8D4),
      warningSoft: Color(0x26F9A8D4),
      heroGradientStart: Color(0xB3581C87),
      heroGradientEnd: Color(0xFF090814),
      textPrimary: Color(0xFFF8FAFC),
      textMuted: Color(0xFFA5B4FC),
    ),
  );

  static const List<AppThemeSpec> allSpecs = <AppThemeSpec>[
    emeraldMint,
    warmOatmeal,
    nordicFrost,
    neonCyber,
  ];

  static AppThemeSpec specFor(AppThemeId id) {
    return switch (id) {
      AppThemeId.emeraldMint => emeraldMint,
      AppThemeId.warmOatmeal => warmOatmeal,
      AppThemeId.nordicFrost => nordicFrost,
      AppThemeId.neonCyber => neonCyber,
    };
  }

  static ThemeData themeFor(AppThemeId id) {
    final spec = specFor(id);
    final p = spec.palette;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: p.accent,
      brightness: spec.brightness,
      primary: p.accent,
      onPrimary: p.onAccent,
      secondary: p.vaultAccent,
      surface: p.surfaceCard,
      onSurface: p.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: spec.brightness,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: p.canvas,
      cardTheme: CardThemeData(
        color: p.surfaceCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.borderSubtle),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.canvas,
        foregroundColor: p.textPrimary,
        elevation: 0,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          backgroundColor: p.accent,
          foregroundColor: p.onAccent,
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: p.textPrimary,
          side: BorderSide(color: p.borderSubtle),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: p.accent,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surfaceCard,
        selectedColor: p.accentSoft,
        labelStyle: TextStyle(
          color: p.textPrimary,
          fontWeight: FontWeight.w700,
        ),
        secondaryLabelStyle: TextStyle(
          color: p.accent,
          fontWeight: FontWeight.w800,
        ),
        side: BorderSide(color: p.borderSubtle),
        checkmarkColor: p.accent,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surfaceCard,
        indicatorColor: p.accentSoft,
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((
          Set<WidgetState> states,
        ) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? p.accent : p.textMuted);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>((
          Set<WidgetState> states,
        ) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? p.textPrimary : p.textMuted,
          );
        }),
      ),
      extensions: <ThemeExtension<dynamic>>[p],
    );
  }
}

/// Helper extension for concise theme palette access in widgets.
extension MindSpendThemeContext on BuildContext {
  MindSpendPalette get palette =>
      Theme.of(this).extension<MindSpendPalette>() ??
      AppThemeEngine.emeraldMint.palette;
}

/// ChangeNotifier controlling live switching across MindSpend's 4 themes.
class ThemeController extends ChangeNotifier {
  ThemeController({
    AppThemeId initialTheme = AppThemeId.emeraldMint,
    this._onPersist,
  }) : _currentTheme = initialTheme;

  AppThemeId _currentTheme;
  final Future<void> Function(AppThemeId id)? _onPersist;

  AppThemeId get currentTheme => _currentTheme;
  AppThemeSpec get currentSpec => AppThemeEngine.specFor(_currentTheme);
  ThemeData get themeData => AppThemeEngine.themeFor(_currentTheme);

  Future<void> selectTheme(AppThemeId id) async {
    if (_currentTheme == id) return;
    _currentTheme = id;
    notifyListeners();
    await _onPersist?.call(id);
  }
}
