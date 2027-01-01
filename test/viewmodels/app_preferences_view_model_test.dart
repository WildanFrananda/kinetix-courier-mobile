import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/models/settings/app_preferences.dart';
import 'package:kinetix_courier/services/storage/app_preferences_store.dart';
import 'package:kinetix_courier/viewmodels/root/app_preferences_view_model.dart';
import 'package:mocktail/mocktail.dart';

class _FakePreferencesStore extends Mock implements AppPreferencesStore {
  AppPreferences stored = const AppPreferences();

  @override
  Future<AppPreferences> read() async => stored;

  @override
  Future<void> save(AppPreferences preferences) async {
    stored = preferences;
  }
}

void main() {
  test(
    'loads stored preferences and persists theme and locale changes',
    () async {
      final _FakePreferencesStore store = new _FakePreferencesStore()
        ..stored = const AppPreferences(
          theme: AppThemePreference.dark,
          locale: AppLocalePreference.id,
        );

      final AppPreferencesViewModel vm = new AppPreferencesViewModel(store);
      await Future<void>.delayed(Duration.zero);

      expect(vm.theme, AppThemePreference.dark);
      expect(vm.locale, AppLocalePreference.id);

      await vm.setTheme(AppThemePreference.light);
      expect(vm.theme, AppThemePreference.light);
      expect(store.stored.theme, AppThemePreference.light);

      await vm.toggleLanguage(currentLanguageCode: 'id');
      expect(vm.locale, AppLocalePreference.en);
      expect(store.stored.locale, AppLocalePreference.en);

      await vm.toggleLanguage(currentLanguageCode: 'en');
      expect(vm.locale, AppLocalePreference.id);
      expect(store.stored.locale, AppLocalePreference.id);

      expect(vm.hideWalletBalance, isFalse);
      await vm.toggleWalletBalanceVisibility();
      expect(vm.hideWalletBalance, isTrue);
      expect(store.stored.hideWalletBalance, isTrue);

      await vm.setHideWalletBalance(hide: false);
      expect(vm.hideWalletBalance, isFalse);
      expect(store.stored.hideWalletBalance, isFalse);
    },
  );
}
