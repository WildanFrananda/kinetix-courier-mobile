import 'package:flutter/material.dart';
import 'package:kinetix_courier/di/injection.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/routes/app_route_mapper.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/seal/holder_runtime_view.dart';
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
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _root = getIt<AppRootViewModel>();
    _lifecycle = new AppLifecycleListener(onResume: _root.onAppResumed);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppRouterState>.value(
      value: _root.routerState,
      child: MaterialApp(
        onGenerateTitle: (BuildContext context) => context.l10n.appTitle,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: KinetixTheme.light(),
        darkTheme: KinetixTheme.dark(),
        highContrastTheme: KinetixTheme.highContrastLight(),
        highContrastDarkTheme: KinetixTheme.highContrastDark(),
        home: _RouterHost(root: _root),
      ),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }
}
