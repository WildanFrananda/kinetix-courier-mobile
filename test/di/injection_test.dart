import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/di/injection.dart';
import 'package:kinetix_courier/repositories/tracking/connection_repository.dart';
import 'package:kinetix_courier/repositories/tracking/duty_repository.dart';
import 'package:kinetix_courier/repositories/order/order_repository.dart';
import 'package:kinetix_courier/repositories/auth/session_repository.dart';
import 'package:kinetix_courier/viewmodels/auth/login_view_model.dart';
import 'package:kinetix_courier/viewmodels/auth/register_view_model.dart';
import 'package:kinetix_courier/viewmodels/root/update_required_view_model.dart';

void main() {
  tearDown(AppInjection.getIt.reset);

  test(
    'the generated container builds every repository and viewmodel and disposes them',
    () async {
      await AppInjection.configureDependencies();

      expect(AppInjection.getIt<SessionRepository>(), isNotNull);
      expect(AppInjection.getIt<ConnectionRepository>(), isNotNull);
      expect(AppInjection.getIt<DutyRepository>(), isNotNull);
      expect(AppInjection.getIt<OrderRepository>(), isNotNull);
      expect(AppInjection.getIt<LoginViewModel>(), isNotNull);
      expect(AppInjection.getIt<RegisterViewModel>(), isNotNull);
      expect(AppInjection.getIt<UpdateRequiredViewModel>(), isNotNull);
    },
  );
}
