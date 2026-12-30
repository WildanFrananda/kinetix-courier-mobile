import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/kinetix_palette.dart';
import 'package:kinetix_courier/ui/theme/kinetix_semantic_colors.dart';
import 'package:kinetix_courier/ui/theme/kinetix_shapes.dart';
import 'package:kinetix_courier/ui/theme/kinetix_typography.dart';

abstract final class KinetixTheme {
  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: KinetixPalette.darkAccent,
    onPrimary: KinetixPalette.darkCanvas,
    primaryContainer: KinetixPalette.darkAccentLow,
    onPrimaryContainer: KinetixPalette.darkAccentHigh,
    secondary: KinetixPalette.darkInfo,
    onSecondary: KinetixPalette.darkCanvas,
    secondaryContainer: KinetixPalette.darkInfoLow,
    onSecondaryContainer: KinetixPalette.darkTextPrimary,
    tertiary: KinetixPalette.darkSuccess,
    onTertiary: KinetixPalette.darkCanvas,
    tertiaryContainer: KinetixPalette.darkSuccessLow,
    onTertiaryContainer: KinetixPalette.darkSuccess,
    error: KinetixPalette.darkDanger,
    onError: KinetixPalette.darkCanvas,
    errorContainer: KinetixPalette.darkDangerLow,
    onErrorContainer: KinetixPalette.darkTextPrimary,
    surface: KinetixPalette.darkSurface,
    onSurface: KinetixPalette.darkTextPrimary,
    surfaceDim: KinetixPalette.darkCanvas,
    surfaceBright: KinetixPalette.darkSurfaceHighest,
    surfaceContainerLowest: KinetixPalette.darkCanvas,
    surfaceContainerLow: KinetixPalette.darkSurface,
    surfaceContainer: KinetixPalette.darkSurfaceElevated,
    surfaceContainerHigh: KinetixPalette.darkSurfaceRaised,
    surfaceContainerHighest: KinetixPalette.darkSurfaceHighest,
    onSurfaceVariant: KinetixPalette.darkTextSecondary,
    outline: KinetixPalette.darkRuleStrong,
    outlineVariant: KinetixPalette.darkRule,
    shadow: Color(0xFF000000),
    scrim: KinetixPalette.darkCanvas,
    inverseSurface: KinetixPalette.darkTile,
    onInverseSurface: KinetixPalette.darkCanvas,
    inversePrimary: KinetixPalette.darkAccent,
    surfaceTint: Colors.transparent,
  );

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: KinetixPalette.lightAccent,
    onPrimary: KinetixPalette.lightTile,
    primaryContainer: KinetixPalette.lightAccentLow,
    onPrimaryContainer: KinetixPalette.lightAccentHigh,
    secondary: KinetixPalette.lightInfo,
    onSecondary: KinetixPalette.lightTile,
    secondaryContainer: KinetixPalette.lightInfoLow,
    onSecondaryContainer: KinetixPalette.lightTextPrimary,
    tertiary: KinetixPalette.lightSuccess,
    onTertiary: KinetixPalette.lightTile,
    tertiaryContainer: KinetixPalette.lightSuccessLow,
    onTertiaryContainer: KinetixPalette.lightTextPrimary,
    error: KinetixPalette.lightDanger,
    onError: KinetixPalette.lightTile,
    errorContainer: KinetixPalette.lightDangerLow,
    onErrorContainer: KinetixPalette.lightTextPrimary,
    surface: KinetixPalette.lightCanvas,
    onSurface: KinetixPalette.lightTextPrimary,
    surfaceDim: KinetixPalette.lightSurfaceRaised,
    surfaceBright: KinetixPalette.lightTile,
    surfaceContainerLowest: KinetixPalette.lightTile,
    surfaceContainerLow: KinetixPalette.lightSurface,
    surfaceContainer: KinetixPalette.lightSurfaceElevated,
    surfaceContainerHigh: KinetixPalette.lightSurfaceRaised,
    surfaceContainerHighest: KinetixPalette.lightSurfaceHighest,
    onSurfaceVariant: KinetixPalette.lightTextSecondary,
    outline: KinetixPalette.lightRuleStrong,
    outlineVariant: KinetixPalette.lightRule,
    shadow: Color(0xFF000000),
    scrim: KinetixPalette.lightTextPrimary,
    inverseSurface: KinetixPalette.darkCanvas,
    onInverseSurface: KinetixPalette.darkTextPrimary,
    inversePrimary: KinetixPalette.darkAccent,
    surfaceTint: Colors.transparent,
  );

  static ThemeData light() => _build(_lightScheme, KinetixSemanticColors.light);

  static ThemeData dark() => _build(_darkScheme, KinetixSemanticColors.dark);

  static ThemeData highContrastLight() {
    final ColorScheme scheme = _lightScheme.copyWith(
      surface: const Color(0xFFFFFFFF),
      surfaceContainerLowest: const Color(0xFFFFFFFF),
      surfaceContainerLow: const Color(0xFFF5F3EE),
      surfaceContainer: const Color(0xFFECEAE3),
      surfaceContainerHigh: const Color(0xFFE2DFD7),
      surfaceContainerHighest: const Color(0xFFD6D2C8),
      onSurface: const Color(0xFF000000),
      onSurfaceVariant: const Color(0xFF1F1D1A),
      primary: const Color(0xFF9A3412),
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFFFEDD5),
      onPrimaryContainer: const Color(0xFF431407),
      outline: const Color(0xFF000000),
      outlineVariant: const Color(0xFF524E47),
      error: const Color(0xFF991B1B),
      onError: const Color(0xFFFFFFFF),
      errorContainer: const Color(0xFFFEE2E2),
      onErrorContainer: const Color(0xFF450A0A),
    );
    return _build(
      scheme,
      KinetixSemanticColors.highContrastLight,
      highContrast: true,
    );
  }

  static ThemeData highContrastDark() {
    final ColorScheme scheme = _darkScheme.copyWith(
      surface: const Color(0xFF000000),
      surfaceContainerLowest: const Color(0xFF000000),
      surfaceContainerLow: const Color(0xFF11100E),
      surfaceContainer: const Color(0xFF1A1815),
      surfaceContainerHigh: const Color(0xFF24211D),
      surfaceContainerHighest: const Color(0xFF2E2A25),
      onSurface: const Color(0xFFFFFFFF),
      onSurfaceVariant: const Color(0xFFE9E4DA),
      primary: const Color(0xFFFFA570),
      onPrimary: const Color(0xFF000000),
      primaryContainer: const Color(0xFF54250B),
      onPrimaryContainer: const Color(0xFFFFFFFF),
      outline: const Color(0xFFFFFFFF),
      outlineVariant: const Color(0xFF9E988D),
      error: const Color(0xFFFCA5A5),
      onError: const Color(0xFF000000),
      errorContainer: const Color(0xFF691212),
      onErrorContainer: const Color(0xFFFFFFFF),
    );
    return _build(
      scheme,
      KinetixSemanticColors.highContrastDark,
      highContrast: true,
    );
  }

  static ThemeData _build(
    ColorScheme scheme,
    KinetixSemanticColors semanticColors, {
    bool highContrast = false,
  }) {
    final TextTheme textTheme = KinetixTypography.build(scheme);
    final bool isDark = scheme.brightness == Brightness.dark;
    final Color pageBackground = isDark
        ? scheme.surfaceContainerLowest
        : scheme.surface;
    final Color cardSurface = isDark
        ? scheme.surfaceContainerLow
        : scheme.surfaceContainerLowest;

    return ThemeData(
      useMaterial3: true,
      fontFamily: KinetixTypography.fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: pageBackground,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[semanticColors],
      appBarTheme: AppBarTheme(
        backgroundColor: pageBackground,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge,
        shape: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      cardTheme: CardThemeData(
        color: cardSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: KinetixShapes.largeRadius,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? scheme.surfaceContainer : cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: KinetixShapes.extraLargeRadius,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      chipTheme: ChipThemeData(
        shape: KinetixShapes.small,
        side: WidgetStateBorderSide.resolveWith((Set<WidgetState> states) {
          final bool selected = states.contains(WidgetState.selected);

          return BorderSide(
            color: selected ? scheme.primary : scheme.outline,
            width: highContrast || selected ? 1.5 : 1.0,
          );
        }),
        selectedColor: scheme.primaryContainer,
        checkmarkColor: scheme.onPrimaryContainer,
        labelStyle: textTheme.labelMedium?.copyWith(color: scheme.onSurface),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w600,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        indicatorColor: scheme.primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: scheme.onPrimaryContainer);
          }

          return IconThemeData(color: scheme.onSurfaceVariant);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.selected)) {
            return textTheme.labelMedium?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            );
          }

          return textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: cardSurface,
        indicatorColor: scheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: scheme.onPrimaryContainer),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll<Size>(Size(48, 48)),
          shape: const WidgetStatePropertyAll<OutlinedBorder>(
            KinetixShapes.medium,
          ),
          side: WidgetStatePropertyAll<BorderSide>(
            BorderSide(color: scheme.outline, width: highContrast ? 1.5 : 1.0),
          ),
          backgroundColor: WidgetStateProperty.resolveWith<Color?>((
            Set<WidgetState> states,
          ) {
            if (states.contains(WidgetState.selected)) {
              return scheme.primary;
            }

            return Colors.transparent;
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color?>((
            Set<WidgetState> states,
          ) {
            if (states.contains(WidgetState.selected)) {
              return scheme.onPrimary;
            }

            return scheme.onSurface;
          }),
          textStyle: WidgetStateProperty.resolveWith<TextStyle?>((
            Set<WidgetState> states,
          ) {
            if (states.contains(WidgetState.selected)) {
              return textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
              );
            }

            return textTheme.labelMedium;
          }),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.selected)) {
            return scheme.onPrimary;
          }

          return scheme.onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color?>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary;
          }

          return scheme.surfaceContainerHighest;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith<Color?>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.selected)) {
            return Colors.transparent;
          }

          return scheme.outline;
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? scheme.surfaceContainerLowest
            : scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: KinetixShapes.mediumRadius,
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: KinetixShapes.mediumRadius,
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: KinetixShapes.mediumRadius,
          borderSide: BorderSide(
            color: scheme.primary,
            width: highContrast ? 2.0 : 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: KinetixShapes.mediumRadius,
          borderSide: BorderSide(color: scheme.error),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: KinetixShapes.medium,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          minimumSize: const Size(64, 48),
          shape: KinetixShapes.medium,
          side: BorderSide(color: scheme.outline),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: KinetixShapes.medium,
          textStyle: textTheme.labelLarge,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: KinetixShapes.medium,
          elevation: 0,
          textStyle: textTheme.labelLarge,
        ),
      ),
    );
  }
}

extension KinetixThemeX on BuildContext {
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  TextTheme get textTheme => Theme.of(this).textTheme;

  KinetixSemanticColors get semanticColors {
    final KinetixSemanticColors? ext = Theme.of(
      this,
    ).extension<KinetixSemanticColors>();
    if (ext != null) {
      return ext;
    }

    return Theme.of(this).brightness == Brightness.dark
        ? KinetixSemanticColors.dark
        : KinetixSemanticColors.light;
  }
}
