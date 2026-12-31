import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/logging/app_logger.dart';
import 'package:kinetix_courier/models/settings/app_preferences.dart';
import 'package:kinetix_courier/services/storage/hive_init.dart';

typedef PreferencesBoxOpener = Future<Box<String>> Function();

@lazySingleton
class AppPreferencesStore {
  AppPreferencesStore() : _open = _openOnDevice;

  @visibleForTesting
  AppPreferencesStore.withOpener(this._open);

  static const String boxName = 'app_preferences';
  static const String _kTheme = 'theme';
  static const String _kLocale = 'locale';
  static const String _kHideWalletBalance = 'hide_wallet_balance';

  final PreferencesBoxOpener _open;
  Future<Box<String>>? _box;

  static Future<Box<String>> _openOnDevice() async {
    await HiveInit.ensureInitialized();

    return Hive.openBox<String>(boxName);
  }

  Future<AppPreferences> read() async {
    try {
      final Box<String> box = await _opened();
      final String? rawTheme = box.get(_kTheme);
      final String? rawLocale = box.get(_kLocale);
      final String? rawHideWallet = box.get(_kHideWalletBalance);

      return new AppPreferences(
        theme: _parseTheme(rawTheme),
        locale: _parseLocale(rawLocale),
        hideWalletBalance: rawHideWallet == 'true',
      );
    } on Object catch (e) {
      AppLogger.debug('preferences read fell back to defaults: $e');

      return const AppPreferences();
    }
  }

  Future<void> save(AppPreferences preferences) async {
    try {
      final Box<String> box = await _opened();
      await box.put(_kTheme, preferences.theme.name);
      await box.put(_kLocale, preferences.locale.name);
      await box.put(
        _kHideWalletBalance,
        preferences.hideWalletBalance ? 'true' : 'false',
      );
    } on Object catch (e) {
      AppLogger.debug('preferences save skipped: $e');
    }
  }

  @disposeMethod
  Future<void> dispose() async {
    final Future<Box<String>>? opening = _box;
    _box = null;

    if (opening == null) {
      return;
    }

    try {
      final Box<String> box = await opening;
      if (box.isOpen) {
        await box.close();
      }
    } on Object catch (e) {
      AppLogger.debug('preferences box close skipped: $e');
    }
  }

  Future<Box<String>> _opened() async {
    final Future<Box<String>>? opening = _box;
    if (opening != null) {
      return opening;
    }

    final Future<Box<String>> fresh = _open();
    _box = fresh;

    try {
      return await fresh;
    } on Object {
      _box = null;
      rethrow;
    }
  }

  AppThemePreference _parseTheme(String? raw) {
    return switch (raw) {
      'light' => AppThemePreference.light,
      'dark' => AppThemePreference.dark,
      _ => AppThemePreference.system,
    };
  }

  AppLocalePreference _parseLocale(String? raw) {
    return switch (raw) {
      'en' => AppLocalePreference.en,
      'id' => AppLocalePreference.id,
      _ => AppLocalePreference.system,
    };
  }
}
