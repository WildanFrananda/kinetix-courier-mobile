import 'package:flutter/material.dart';

@immutable
class KinetixSemanticColors extends ThemeExtension<KinetixSemanticColors> {
  const KinetixSemanticColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.info,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.qrForeground,
    required this.qrBackground,
    required this.signatureInk,
    required this.signatureCanvas,
  });

  static const KinetixSemanticColors light = KinetixSemanticColors(
    success: Color(0xFF0F6B3A),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFD9F7E6),
    onSuccessContainer: Color(0xFF05381D),
    warning: Color(0xFF9A4A00),
    warningContainer: Color(0xFFFFE8CC),
    onWarningContainer: Color(0xFF472000),
    info: Color(0xFF0B57A4),
    infoContainer: Color(0xFFDCEBFF),
    onInfoContainer: Color(0xFF00264D),
    qrForeground: Color(0xFF000000),
    qrBackground: Color(0xFFFFFFFF),
    signatureInk: Color(0xFF000000),
    signatureCanvas: Color(0xFFFFFFFF),
  );

  static const KinetixSemanticColors dark = KinetixSemanticColors(
    success: Color(0xFF6EE7B7),
    onSuccess: Color(0xFF003820),
    successContainer: Color(0xFF0A4728),
    onSuccessContainer: Color(0xFFD9F7E6),
    warning: Color(0xFFFBBF24),
    warningContainer: Color(0xFF522900),
    onWarningContainer: Color(0xFFFFE8CC),
    info: Color(0xFF93C5FD),
    infoContainer: Color(0xFF0A3366),
    onInfoContainer: Color(0xFFDCEBFF),
    qrForeground: Color(0xFF000000),
    qrBackground: Color(0xFFFFFFFF),
    signatureInk: Color(0xFF000000),
    signatureCanvas: Color(0xFFFFFFFF),
  );

  static const KinetixSemanticColors highContrastLight = KinetixSemanticColors(
    success: Color(0xFF065F46),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFD1FAE5),
    onSuccessContainer: Color(0xFF022C22),
    warning: Color(0xFF7C2D12),
    warningContainer: Color(0xFFFFEDD5),
    onWarningContainer: Color(0xFF431407),
    info: Color(0xFF1E3A8A),
    infoContainer: Color(0xFFDBEAFE),
    onInfoContainer: Color(0xFF172554),
    qrForeground: Color(0xFF000000),
    qrBackground: Color(0xFFFFFFFF),
    signatureInk: Color(0xFF000000),
    signatureCanvas: Color(0xFFFFFFFF),
  );

  static const KinetixSemanticColors highContrastDark = KinetixSemanticColors(
    success: Color(0xFFA7F3D0),
    onSuccess: Color(0xFF000000),
    successContainer: Color(0xFF064E3B),
    onSuccessContainer: Color(0xFFFFFFFF),
    warning: Color(0xFFFDE68A),
    warningContainer: Color(0xFF78350F),
    onWarningContainer: Color(0xFFFFFFFF),
    info: Color(0xFFBFDBFE),
    infoContainer: Color(0xFF1E3A8A),
    onInfoContainer: Color(0xFFFFFFFF),
    qrForeground: Color(0xFF000000),
    qrBackground: Color(0xFFFFFFFF),
    signatureInk: Color(0xFF000000),
    signatureCanvas: Color(0xFFFFFFFF),
  );

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color info;
  final Color infoContainer;
  final Color onInfoContainer;
  final Color qrForeground;
  final Color qrBackground;
  final Color signatureInk;
  final Color signatureCanvas;

  @override
  KinetixSemanticColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? info,
    Color? infoContainer,
    Color? onInfoContainer,
    Color? qrForeground,
    Color? qrBackground,
    Color? signatureInk,
    Color? signatureCanvas,
  }) {
    return KinetixSemanticColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
      qrForeground: qrForeground ?? this.qrForeground,
      qrBackground: qrBackground ?? this.qrBackground,
      signatureInk: signatureInk ?? this.signatureInk,
      signatureCanvas: signatureCanvas ?? this.signatureCanvas,
    );
  }

  @override
  KinetixSemanticColors lerp(
    ThemeExtension<KinetixSemanticColors>? other,
    double t,
  ) {
    if (other is! KinetixSemanticColors) {
      return this;
    }

    return KinetixSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t)!,
      qrForeground: Color.lerp(qrForeground, other.qrForeground, t)!,
      qrBackground: Color.lerp(qrBackground, other.qrBackground, t)!,
      signatureInk: Color.lerp(signatureInk, other.signatureInk, t)!,
      signatureCanvas: Color.lerp(signatureCanvas, other.signatureCanvas, t)!,
    );
  }
}

abstract final class AppTheme {
  static const Color _brandSeed = Color(0xFF1D4ED8);

  static ThemeData light() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: _brandSeed,
      brightness: Brightness.light,
      error: const Color(0xFFB3261E),
    );

    return _build(scheme, KinetixSemanticColors.light);
  }

  static ThemeData dark() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: _brandSeed,
      brightness: Brightness.dark,
    );

    return _build(scheme, KinetixSemanticColors.dark);
  }

  static ThemeData highContrastLight() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: _brandSeed,
      brightness: Brightness.light,
      contrastLevel: 1.0,
      surface: const Color(0xFFFFFFFF),
      onSurface: const Color(0xFF000000),
      error: const Color(0xFF991B1B),
    );

    return _build(scheme, KinetixSemanticColors.highContrastLight);
  }

  static ThemeData highContrastDark() {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: _brandSeed,
      brightness: Brightness.dark,
      contrastLevel: 1.0,
      surface: const Color(0xFF000000),
      onSurface: const Color(0xFFFFFFFF),
      error: const Color(0xFFFCA5A5),
    );

    return _build(scheme, KinetixSemanticColors.highContrastDark);
  }

  static ThemeData _build(
    ColorScheme scheme,
    KinetixSemanticColors semanticColors,
  ) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      extensions: <ThemeExtension<dynamic>>[semanticColors],
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 48),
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
