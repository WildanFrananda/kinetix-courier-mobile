import 'package:flutter/material.dart';
import 'package:kinetix_courier/di/injection.dart';
import 'package:kinetix_courier/repositories/connection_repository.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/routes/app_route_mapper.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/services/seal/holder_runtime.dart';
import 'package:kinetix_courier/ui/theme/app_theme.dart';
import 'package:kinetix_courier/ui/widgets/seal/holder_runtime_view.dart';
import 'package:provider/provider.dart';

part 'widgets/app/router_host.dart';

class KinetixCourierApp extends StatefulWidget {
  const KinetixCourierApp({super.key});

  @override
  State<KinetixCourierApp> createState() => _KinetixCourierAppState();
}

class _KinetixCourierAppState extends State<KinetixCourierApp> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = new AppLifecycleListener(
      onResume: () => getIt<ConnectionRepository>().onResume(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppRouterState>.value(
      value: getIt<AppRouterState>(),
      child: MaterialApp(
        title: 'Kinetix Courier',
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        highContrastTheme: AppTheme.highContrastLight(),
        highContrastDarkTheme: AppTheme.highContrastDark(),
        home: const _RouterHost(),
      ),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }
}
