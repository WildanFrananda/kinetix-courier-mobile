import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/routes/app_route.dart';
import 'package:kinetix_courier/routes/app_router_state.dart';
import 'package:kinetix_courier/services/device/store_launcher.dart';
import 'package:kinetix_courier/viewmodels/root/update_required_view_model.dart';
import 'package:mocktail/mocktail.dart';

class _MockStoreLauncher extends Mock implements StoreLauncher {}

void main() {
  test('trying again starts over from the splash, which asks again', () {
    final AppRouterState router = new AppRouterState()
      ..replaceAll(const UpdateRequiredRoute());
    final _MockStoreLauncher launcher = new _MockStoreLauncher();

    new UpdateRequiredViewModel(router, launcher).tryAgain();

    expect(router.stack.single, isA<SplashRoute>());
  });

  test('openStore launches the storeUrl when provided', () async {
    final AppRouterState router = new AppRouterState()
      ..replaceAll(const UpdateRequiredRoute());
    final _MockStoreLauncher launcher = new _MockStoreLauncher();
    when(() => launcher.openStoreUrl(any())).thenAnswer((_) async => true);

    final UpdateRequiredViewModel
    vm = new UpdateRequiredViewModel(router, launcher)
      ..bind(
        minimumVersion: '2.0.0',
        storeUrl:
            'https://play.google.com/store/apps/details?id=com.kinetix.courier',
      );

    expect(vm.minimumVersion, '2.0.0');
    expect(vm.canOpenStore, isTrue);

    await vm.openStore();

    verify(
      () => launcher.openStoreUrl(
        'https://play.google.com/store/apps/details?id=com.kinetix.courier',
      ),
    ).called(1);
  });
}
