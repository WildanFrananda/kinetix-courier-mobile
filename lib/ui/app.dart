import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/di/injection.dart';
import 'package:kinetix_courier/models/settings/app_preferences.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/routes/app_route_mapper.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/seal/holder_runtime_view.dart';
import 'package:kinetix_courier/viewmodels/root/app_preferences_view_model.dart';
import 'package:kinetix_courier/viewmodels/root/app_root_view_model.dart';
import 'package:provider/provider.dart';

part 'widgets/app/router_host.dart';

class KinetixCourierApp extends StatefulWidget {
  const KinetixCourierApp({super.key});

  @override
  State<KinetixCourierApp> createState() => _KinetixCourierAppState();
}

class _KinetixCourierAppState extends State<KinetixCourierApp> {
  late final AppRootViewModel _root;
  late final AppPreferencesViewModel _preferences;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _root = AppInjection.getIt<AppRootViewModel>();
    _preferences = AppInjection.getIt<AppPreferencesViewModel>();
    _lifecycle = new AppLifecycleListener(onResume: _root.onAppResumed);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <ChangeNotifierProvider<ChangeNotifier>>[
        ChangeNotifierProvider<AppRouterState>.value(value: _root.routerState),
        ChangeNotifierProvider<AppPreferencesViewModel>.value(
          value: _preferences,
        ),
      ],
      child: Selector<AppPreferencesViewModel, AppPreferences>(
        selector: (_, AppPreferencesViewModel vm) => vm.preferences,
        builder: (BuildContext context, AppPreferences prefs, Widget? child) {
          final ThemeMode themeMode = switch (prefs.theme) {
            AppThemePreference.system => ThemeMode.system,
            AppThemePreference.light => ThemeMode.light,
            AppThemePreference.dark => ThemeMode.dark,
          };
          final Locale? locale = switch (prefs.locale) {
            AppLocalePreference.system => null,
            AppLocalePreference.en => const Locale('en'),
            AppLocalePreference.id => const Locale('id'),
          };

          return MaterialApp(
            onGenerateTitle: (BuildContext context) => context.l10n.appTitle,
            locale: locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            themeMode: themeMode,
            theme: KinetixTheme.light(),
            darkTheme: KinetixTheme.dark(),
            highContrastTheme: KinetixTheme.highContrastLight(),
            highContrastDarkTheme: KinetixTheme.highContrastDark(),
            home: child,
          );
        },
        child: _RouterHost(root: _root),
      ),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }
}
