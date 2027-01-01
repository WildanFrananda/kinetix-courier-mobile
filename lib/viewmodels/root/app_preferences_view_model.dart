import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/mixins/safe_notify_mixin.dart';
import 'package:kinetix_courier/models/settings/app_preferences.dart';
import 'package:kinetix_courier/services/storage/app_preferences_store.dart';

@lazySingleton
class AppPreferencesViewModel extends ChangeNotifier with SafeNotifyMixin {
  AppPreferencesViewModel(this._store) {
    unawaited(_load());
  }

  final AppPreferencesStore _store;

  AppPreferences _preferences = const AppPreferences();

  AppPreferences get preferences => _preferences;

  AppThemePreference get theme => _preferences.theme;

  AppLocalePreference get locale => _preferences.locale;

  bool get hideWalletBalance => _preferences.hideWalletBalance;

  Future<void> _load() async {
    final AppPreferences loaded = await _store.read();
    if (isDisposed || loaded == _preferences) {
      return;
    }

    _preferences = loaded;
    safeNotifyListeners();
  }

  Future<void> setTheme(AppThemePreference theme) async {
    if (_preferences.theme == theme) {
      return;
    }

    _preferences = _preferences.copyWith(theme: theme);
    safeNotifyListeners();
    await _store.save(_preferences);
  }

  Future<void> setLocale(AppLocalePreference locale) async {
    if (_preferences.locale == locale) {
      return;
    }

    _preferences = _preferences.copyWith(locale: locale);
    safeNotifyListeners();
    await _store.save(_preferences);
  }

  Future<void> toggleLanguage({required String currentLanguageCode}) async {
    final AppLocalePreference next =
        currentLanguageCode.toLowerCase().startsWith('id')
        ? AppLocalePreference.en
        : AppLocalePreference.id;
    await setLocale(next);
  }

  Future<void> setHideWalletBalance({required bool hide}) async {
    if (_preferences.hideWalletBalance == hide) {
      return;
    }

    _preferences = _preferences.copyWith(hideWalletBalance: hide);
    safeNotifyListeners();
    await _store.save(_preferences);
  }

  Future<void> toggleWalletBalanceVisibility() {
    return setHideWalletBalance(hide: !_preferences.hideWalletBalance);
  }
}
