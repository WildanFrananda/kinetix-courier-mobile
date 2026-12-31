import 'package:flutter/foundation.dart';

enum AppThemePreference { system, light, dark }

enum AppLocalePreference { system, en, id }

@immutable
class AppPreferences {
  const AppPreferences({
    this.theme = AppThemePreference.system,
    this.locale = AppLocalePreference.system,
    this.hideWalletBalance = false,
  });

  final AppThemePreference theme;
  final AppLocalePreference locale;
  final bool hideWalletBalance;

  AppPreferences copyWith({
    AppThemePreference? theme,
    AppLocalePreference? locale,
    bool? hideWalletBalance,
  }) {
    return new AppPreferences(
      theme: theme ?? this.theme,
      locale: locale ?? this.locale,
      hideWalletBalance: hideWalletBalance ?? this.hideWalletBalance,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AppPreferences &&
            other.theme == theme &&
            other.locale == locale &&
            other.hideWalletBalance == hideWalletBalance);
  }

  @override
  int get hashCode => Object.hash(theme, locale, hideWalletBalance);
}
