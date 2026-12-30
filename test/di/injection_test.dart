import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/di/injection.dart';
import 'package:kinetix_courier/repositories/connection_repository.dart';
import 'package:kinetix_courier/repositories/duty_repository.dart';
import 'package:kinetix_courier/repositories/order_repository.dart';
import 'package:kinetix_courier/repositories/session_repository.dart';
import 'package:kinetix_courier/viewmodels/login_view_model.dart';
import 'package:kinetix_courier/viewmodels/register_view_model.dart';
import 'package:kinetix_courier/viewmodels/update_required_view_model.dart';

void main() {
  tearDown(getIt.reset);

  test(
    'the generated container builds every repository and viewmodel and disposes them',
    () async {
      await configureDependencies();

      expect(getIt<SessionRepository>(), isNotNull);
      expect(getIt<ConnectionRepository>(), isNotNull);
      expect(getIt<DutyRepository>(), isNotNull);
      expect(getIt<OrderRepository>(), isNotNull);
      expect(getIt<LoginViewModel>(), isNotNull);
      expect(getIt<RegisterViewModel>(), isNotNull);
      expect(getIt<UpdateRequiredViewModel>(), isNotNull);
    },
  );
}
