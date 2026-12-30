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
      onSurface: const Color(0xFF000000),
      primary: const Color(0xFF9A3412),
      onPrimary: const Color(0xFFFFFFFF),
      outline: const Color(0xFF000000),
      error: const Color(0xFF991B1B),
    );
    return _build(scheme, KinetixSemanticColors.highContrastLight);
  }

  static ThemeData highContrastDark() {
    final ColorScheme scheme = _darkScheme.copyWith(
      surface: const Color(0xFF000000),
      onSurface: const Color(0xFFFFFFFF),
      primary: const Color(0xFFFFA570),
      onPrimary: const Color(0xFF000000),
      outline: const Color(0xFFFFFFFF),
      error: const Color(0xFFFCA5A5),
    );
    return _build(scheme, KinetixSemanticColors.highContrastDark);
  }

  static ThemeData _build(
    ColorScheme scheme,
    KinetixSemanticColors semanticColors,
  ) {
    final TextTheme textTheme = KinetixTypography.build(scheme);

    return ThemeData(
      useMaterial3: true,
      fontFamily: KinetixTypography.fontFamily,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.brightness == Brightness.dark
          ? scheme.surfaceContainerLowest
          : scheme.surface,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[semanticColors],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.brightness == Brightness.dark
            ? scheme.surfaceContainerLowest
            : scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge,
        shape: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: KinetixShapes.mediumRadius,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainer,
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
        side: BorderSide(color: scheme.outlineVariant),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: KinetixShapes.mediumRadius,
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: KinetixShapes.mediumRadius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: KinetixShapes.mediumRadius,
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: KinetixShapes.mediumRadius,
          borderSide: BorderSide(color: scheme.error),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: KinetixShapes.medium,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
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
