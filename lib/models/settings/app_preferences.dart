import 'package:flutter/foundation.dart';

enum AppThemePreference { system, light, dark }

enum AppLocalePreference { system, en, id }

@immutable
class AppPreferences {
  const AppPreferences({
    this.theme = AppThemePreference.system,
    this.locale = AppLocalePreference.system,
  });

  final AppThemePreference theme;
  final AppLocalePreference locale;

  AppPreferences copyWith({
    AppThemePreference? theme,
    AppLocalePreference? locale,
  }) {
    return new AppPreferences(
      theme: theme ?? this.theme,
      locale: locale ?? this.locale,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AppPreferences &&
            other.theme == theme &&
            other.locale == locale);
  }

  @override
  int get hashCode => Object.hash(theme, locale);
}
