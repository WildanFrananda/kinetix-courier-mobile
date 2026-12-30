import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/kinetix_palette.dart';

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
    success: KinetixPalette.lightSuccess,
    onSuccess: KinetixPalette.lightTile,
    successContainer: KinetixPalette.lightSuccessLow,
    onSuccessContainer: Color(0xFF0A3825),
    warning: KinetixPalette.lightWarning,
    warningContainer: KinetixPalette.lightWarningLow,
    onWarningContainer: Color(0xFF472000),
    info: KinetixPalette.lightInfo,
    infoContainer: KinetixPalette.lightInfoLow,
    onInfoContainer: Color(0xFF00264D),
    qrForeground: Color(0xFF000000),
    qrBackground: Color(0xFFFFFFFF),
    signatureInk: Color(0xFF000000),
    signatureCanvas: Color(0xFFFFFFFF),
  );

  static const KinetixSemanticColors dark = KinetixSemanticColors(
    success: KinetixPalette.darkSuccess,
    onSuccess: KinetixPalette.darkCanvas,
    successContainer: KinetixPalette.darkSuccessLow,
    onSuccessContainer: KinetixPalette.darkSuccess,
    warning: KinetixPalette.darkWarning,
    warningContainer: KinetixPalette.darkWarningLow,
    onWarningContainer: KinetixPalette.darkTextPrimary,
    info: KinetixPalette.darkInfo,
    infoContainer: KinetixPalette.darkInfoLow,
    onInfoContainer: KinetixPalette.darkTextPrimary,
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
