import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import 'package:kinetix_courier/di/injection.config.dart';

@InjectableInit()
abstract final class AppInjection {
  static final GetIt getIt = GetIt.instance;

  static Future<void> configureDependencies() async => getIt.init();
}
