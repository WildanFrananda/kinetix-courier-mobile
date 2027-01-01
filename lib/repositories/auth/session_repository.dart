import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/state/auth/login_outcome.dart';

abstract interface class SessionRepository {
  Stream<bool> get twoFactorEnabledChanges;

  Future<DriverSession?> currentSession();

  Future<Result<DriverProfile>> standing();

  Future<Result<CurrentUser>> currentUser();

  Future<Result<TwoFactorSetup>> setupTwoFactor({
    required int userId,
    required String password,
  });

  Future<Result<Unit>> enableTwoFactor({
    required int userId,
    required String password,
    required String code,
  });

  Future<Result<Unit>> disableTwoFactor({
    required int userId,
    required String password,
    required String code,
  });

  Future<Result<LoginOutcome>> login({
    required String email,
    required String password,
    String? turnstileToken,
  });

  Future<Result<DriverSession>> verifySecondFactor({
    required TwoFactorChallenge challenge,
    required String code,
  });

  Future<Result<DriverSession>> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String vehiclePlate,
    required int capacityKg,
    String? turnstileToken,
  });

  Future<void> logout();

  Future<void> dispose();
}
