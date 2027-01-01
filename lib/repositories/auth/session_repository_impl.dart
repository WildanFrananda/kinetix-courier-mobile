import 'dart:async';
import 'dart:io' show HttpStatus;

import 'package:clock/clock.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/dto/dto.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/repositories/auth/session_repository.dart';
import 'package:kinetix_courier/repositories/chat/chat_repository.dart';
import 'package:kinetix_courier/repositories/notification/push_notification_repository.dart';
import 'package:kinetix_courier/services/attestation/client_proof.dart';
import 'package:kinetix_courier/services/attestation/client_proof_unavailable_exception.dart';
import 'package:kinetix_courier/services/auth/answer_parser.dart';
import 'package:kinetix_courier/services/auth/driver_api.dart';
import 'package:kinetix_courier/services/auth/fleet_standing.dart';
import 'package:kinetix_courier/services/auth/identity_error.dart';
import 'package:kinetix_courier/services/auth/session_renewer.dart';
import 'package:kinetix_courier/services/auth/token_store.dart';
import 'package:kinetix_courier/services/seal/holder_vault.dart';
import 'package:kinetix_courier/state/auth/login_outcome.dart';

@LazySingleton(as: SessionRepository)
class SessionRepositoryImpl implements SessionRepository {
  SessionRepositoryImpl(
    this._api,
    this._store,
    this._renewer,
    this._fleet,
    this._proof,
    this._holderVault,
    this._push,
    this._chat,
  );

  static const Duration _logoutTimeout = Duration(seconds: 5);

  final DriverApi _api;
  final TokenStore _store;
  final SessionRenewer _renewer;
  final FleetStanding _fleet;
  final ClientProof _proof;
  final HolderVault _holderVault;
  final PushNotificationRepository _push;
  final ChatRepository _chat;
  final StreamController<bool> _twoFactorChanges =
      new StreamController<bool>.broadcast();

  @override
  Stream<bool> get twoFactorEnabledChanges => _twoFactorChanges.stream;

  @override
  @disposeMethod
  Future<void> dispose() async {
    if (!_twoFactorChanges.isClosed) {
      await _twoFactorChanges.close();
    }
  }

  @override
  Future<DriverSession?> currentSession() async {
    final DriverSession? stored = await _store.read();

    if (stored == null || !await _store.accessExpired()) {
      return stored;
    }

    return switch (await _renewer.renew()) {
      Ok<DriverSession>(:final DriverSession value) => value,
      Err<DriverSession>(:final Failure failure) =>
        failure is AuthFailure ? null : stored,
    };
  }

  @override
  Future<Result<DriverProfile>> standing() async {
    final DriverSession? stored = await _store.read();

    if (stored == null) {
      return const Err<DriverProfile>(AuthFailure());
    }

    final Result<DriverProfile> standing = await _fleet.check(stored.token);

    if (standing case Err<DriverProfile>(failure: AuthFailure())) {
      return switch (await _renewer.renew()) {
        Ok<DriverSession>(:final DriverSession value) => await _bound(
          value,
          await _fleet.check(value.token),
        ),
        Err<DriverSession>(:final Failure failure) => new Err<DriverProfile>(
          failure,
        ),
      };
    }

    return _bound(stored, standing);
  }

  @override
  Future<Result<CurrentUser>> currentUser() async {
    final DriverSession? stored = await _store.read();

    if (stored == null) {
      return const Err<CurrentUser>(AuthFailure());
    }

    final Result<CurrentUser> first = await _fetchCurrentUser(stored.token);

    if (first case Err<CurrentUser>(failure: AuthFailure())) {
      return switch (await _renewer.renew()) {
        Ok<DriverSession>(:final DriverSession value) =>
          await _fetchCurrentUser(value.token),
        Err<DriverSession>(:final Failure failure) => new Err<CurrentUser>(
          failure,
        ),
      };
    }

    return first;
  }

  Future<Result<CurrentUser>> _fetchCurrentUser(String accessToken) async {
    final Object? raw;

    try {
      raw = await _api.authMe(_bearer(accessToken));
    } on DioException catch (e) {
      return switch (e.response?.statusCode) {
        null => const Err<CurrentUser>(NetworkFailure()),
        HttpStatus.unauthorized => const Err<CurrentUser>(AuthFailure()),
        _ => const Err<CurrentUser>(ServiceUnavailableFailure()),
      };
    } on Object {
      return const Err<CurrentUser>(NetworkFailure());
    }

    final CurrentUser? parsed = AnswerParser.parse(
      raw,
      CurrentUser.fromJson,
      from: 'identity',
    );

    return parsed == null
        ? const Err<CurrentUser>(
            UnreadableAnswerFailure(source: UnreadableAnswerSource.identity),
          )
        : new Ok<CurrentUser>(parsed);
  }

  @override
  Future<Result<TwoFactorSetup>> setupTwoFactor({
    required int userId,
    required String password,
  }) {
    return _withAuthenticatedToken<TwoFactorSetup>(
      (String token) => _performSetupTwoFactor(
        accessToken: token,
        userId: userId,
        password: password,
      ),
    );
  }

  @override
  Future<Result<Unit>> enableTwoFactor({
    required int userId,
    required String password,
    required String code,
  }) async {
    final Result<Unit> result = await _withAuthenticatedToken<Unit>(
      (String token) => _performEnableTwoFactor(
        accessToken: token,
        userId: userId,
        password: password,
        code: code,
      ),
    );

    if (result is Ok<Unit>) {
      _emitTwoFactorEnabled(true);
    }

    return result;
  }

  @override
  Future<Result<Unit>> disableTwoFactor({
    required int userId,
    required String password,
    required String code,
  }) async {
    final Result<Unit> result = await _withAuthenticatedToken<Unit>(
      (String token) => _performDisableTwoFactor(
        accessToken: token,
        userId: userId,
        password: password,
        code: code,
      ),
    );

    if (result is Ok<Unit>) {
      _emitTwoFactorEnabled(false);
    }

    return result;
  }

  void _emitTwoFactorEnabled(bool enabled) {
    if (!_twoFactorChanges.isClosed) {
      _twoFactorChanges.add(enabled);
    }
  }

  Future<Result<T>> _withAuthenticatedToken<T>(
    Future<Result<T>> Function(String accessToken) action,
  ) async {
    DriverSession? session = await _store.read();
    if (session == null) {
      return new Err<T>(const AuthFailure());
    }

    bool alreadyRenewed = false;
    if (await _store.accessExpired()) {
      alreadyRenewed = true;
      switch (await _renewer.renew()) {
        case Ok<DriverSession>(:final DriverSession value):
          session = value;
        case Err<DriverSession>(:final Failure failure):
          return new Err<T>(failure);
      }
    }

    final Result<T> first = await action(session.token);
    if (!alreadyRenewed && first is Err<T> && first.failure is AuthFailure) {
      return switch (await _renewer.renew()) {
        Ok<DriverSession>(:final DriverSession value) => await action(
          value.token,
        ),
        Err<DriverSession>(:final Failure failure) => new Err<T>(failure),
      };
    }

    return first;
  }

  Future<Result<TwoFactorSetup>> _performSetupTwoFactor({
    required String accessToken,
    required int userId,
    required String password,
  }) async {
    final Object? raw;

    try {
      raw = await _api.setupTwoFactor(
        _bearer(accessToken),
        userId,
        new TwoFactorSetupRequest(password: password),
      );
    } on DioException catch (e) {
      return new Err<TwoFactorSetup>(_twoFactorManagementRefusal(e.response));
    } on Object {
      return const Err<TwoFactorSetup>(NetworkFailure());
    }

    final TwoFactorSetupResponse? parsed = AnswerParser.parse(
      raw,
      TwoFactorSetupResponse.fromJson,
      from: 'identity',
    );

    if (parsed == null ||
        parsed.twoFactorSecret.trim().isEmpty ||
        parsed.qrCodeUrl.trim().isEmpty) {
      return const Err<TwoFactorSetup>(
        UnreadableAnswerFailure(source: UnreadableAnswerSource.identity),
      );
    }

    return new Ok<TwoFactorSetup>(parsed.toDomain());
  }

  Future<Result<Unit>> _performEnableTwoFactor({
    required String accessToken,
    required int userId,
    required String password,
    required String code,
  }) async {
    final Object? raw;

    try {
      raw = await _api.enableTwoFactor(
        _bearer(accessToken),
        userId,
        new TwoFactorEnableRequest(code: code, password: password),
      );
    } on DioException catch (e) {
      return new Err<Unit>(_twoFactorManagementRefusal(e.response));
    } on Object {
      return const Err<Unit>(NetworkFailure());
    }

    if (raw is Map<dynamic, dynamic> && raw['enabled'] == true) {
      return const Ok<Unit>(Unit.unit);
    }

    return const Err<Unit>(
      UnreadableAnswerFailure(source: UnreadableAnswerSource.identity),
    );
  }

  Future<Result<Unit>> _performDisableTwoFactor({
    required String accessToken,
    required int userId,
    required String password,
    required String code,
  }) async {
    final Object? raw;

    try {
      raw = await _api.disableTwoFactor(
        _bearer(accessToken),
        userId,
        new TwoFactorDisableRequest(code: code, password: password),
      );
    } on DioException catch (e) {
      return new Err<Unit>(_twoFactorManagementRefusal(e.response));
    } on Object {
      return const Err<Unit>(NetworkFailure());
    }

    if (raw is Map<dynamic, dynamic> && raw['enabled'] == false) {
      return const Ok<Unit>(Unit.unit);
    }

    return const Err<Unit>(
      UnreadableAnswerFailure(source: UnreadableAnswerSource.identity),
    );
  }

  Failure _twoFactorManagementRefusal(Response<dynamic>? response) {
    final String? code = IdentityError.codeOf(response);

    AppLogger.debug(
      'two-factor management refused: HTTP ${response?.statusCode} (${code ?? 'none'})',
    );

    if (IdentityError.wrongPassword(response)) {
      return new RefusedFailure(
        reason: RefusedReason.wrongPassword,
        errorCode: code,
      );
    }

    if (IdentityError.unprocessableCodeReused(response)) {
      return new RefusedFailure(
        reason: RefusedReason.twoFactorCodeReused,
        errorCode: code,
      );
    }

    if (IdentityError.unprocessableWrongCode(response)) {
      return new RefusedFailure(
        reason: RefusedReason.wrongTwoFactorCode,
        errorCode: code,
      );
    }

    if (IdentityError.alreadyTwoFactorEnabled(response)) {
      return new RefusedFailure(
        reason: RefusedReason.twoFactorAlreadyEnabled,
        errorCode: code,
      );
    }

    if (IdentityError.twoFactorNotEnabled(response)) {
      return new RefusedFailure(
        reason: RefusedReason.twoFactorNotEnabled,
        errorCode: code,
      );
    }

    return _clientRefusal(response) ??
        switch (response?.statusCode) {
          null => const NetworkFailure(),
          HttpStatus.unauthorized => const AuthFailure(),
          HttpStatus.unprocessableEntity => new RefusedFailure(
            reason: RefusedReason.wrongTwoFactorCode,
            errorCode: code,
          ),
          HttpStatus.conflict => new RefusedFailure(
            reason: RefusedReason.generic,
            errorCode: code,
          ),
          HttpStatus.badRequest => new RefusedFailure(
            reason: code == IdentityError.passwordRequiredError
                ? RefusedReason.wrongPassword
                : RefusedReason.twoFactorSetupRequired,
            errorCode: code,
          ),
          HttpStatus.tooManyRequests => _delayed(response),
          _ => const ServiceUnavailableFailure(
            reason: ServiceUnavailableReason.secondFactor,
          ),
        };
  }

  @override
  Future<Result<LoginOutcome>> login({
    required String email,
    required String password,
    String? turnstileToken,
  }) async {
    final Object? raw;

    try {
      raw = await _proof.present(
        (String proof) => _api.login(
          proof,
          new LoginRequest(email: email, password: password),
          turnstileToken,
        ),
      );
    } on ClientProofUnavailableException {
      return const Err<LoginOutcome>(
        ServiceUnavailableFailure(reason: ServiceUnavailableReason.noProof),
      );
    } on DioException catch (e) {
      return new Err<LoginOutcome>(_signInRefusal(e.response));
    } on Object {
      return const Err<LoginOutcome>(NetworkFailure());
    }

    if (raw is Map<String, dynamic> && raw['mfaEnrolmentRequired'] == true) {
      AppLogger.debug('an administrator signed in; this app keeps nothing');

      return const Err<LoginOutcome>(AdminAccountFailure());
    }

    if (raw is Map<String, dynamic> && raw['mfaRequired'] == true) {
      final TwoFactorChallenge? challenge = AnswerParser.parse(
        raw,
        TwoFactorChallenge.fromJson,
        from: 'identity',
      );

      return challenge == null
          ? const Err<LoginOutcome>(
              UnreadableAnswerFailure(source: UnreadableAnswerSource.identity),
            )
          : new Ok<LoginOutcome>(new SecondFactorRequired(challenge));
    }

    final SessionResponse? auth = AnswerParser.parse(
      raw,
      SessionResponse.fromJson,
      from: 'identity',
    );

    if (auth == null) {
      return const Err<LoginOutcome>(
        UnreadableAnswerFailure(source: UnreadableAnswerSource.identity),
      );
    }

    return switch (await _admit(auth)) {
      Ok<DriverSession>(:final DriverSession value) => new Ok<LoginOutcome>(
        new LoggedIn(value),
      ),
      Err<DriverSession>(:final Failure failure) => new Err<LoginOutcome>(
        failure,
      ),
    };
  }

  @override
  Future<Result<DriverSession>> verifySecondFactor({
    required TwoFactorChallenge challenge,
    required String code,
  }) async {
    final Object? raw;

    try {
      raw = await _proof.present(
        (String proof) => _api.verifyTwoFactor(
          proof,
          new TwoFactorVerifyRequest(
            challengeToken: challenge.challengeToken,
            code: code,
          ),
        ),
      );
    } on ClientProofUnavailableException {
      return const Err<DriverSession>(
        ServiceUnavailableFailure(reason: ServiceUnavailableReason.noProof),
      );
    } on DioException catch (e) {
      return new Err<DriverSession>(_secondFactorRefusal(e.response));
    } on Object {
      return const Err<DriverSession>(NetworkFailure());
    }

    final SessionResponse? auth = AnswerParser.parse(
      raw,
      SessionResponse.fromJson,
      from: 'identity',
    );

    if (auth == null) {
      return const Err<DriverSession>(
        UnreadableAnswerFailure(source: UnreadableAnswerSource.identitySession),
      );
    }

    return _admit(auth);
  }

  @override
  Future<Result<DriverSession>> register({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String vehiclePlate,
    required int capacityKg,
    String? turnstileToken,
  }) async {
    final Object? raw;

    try {
      raw = await _proof.present(
        (String proof) => _api.registerCourier(
          proof,
          new RegisterCourierRequest(
            email: email,
            password: password,
            fullName: name,
            phoneNumber: phone,
            vehiclePlate: vehiclePlate,
            capacityKg: capacityKg,
          ),
          turnstileToken,
        ),
      );
    } on ClientProofUnavailableException {
      return const Err<DriverSession>(
        ServiceUnavailableFailure(reason: ServiceUnavailableReason.noProof),
      );
    } on DioException catch (e) {
      return new Err<DriverSession>(_registrationRefusal(e.response));
    } on Object {
      return const Err<DriverSession>(NetworkFailure());
    }

    final CourierRegistrationResponse? registered = AnswerParser.parse(
      raw,
      CourierRegistrationResponse.fromJson,
      from: 'identity',
    );

    if (registered == null) {
      return const Err<DriverSession>(
        UnreadableAnswerFailure(
          source: UnreadableAnswerSource.identityRegistration,
        ),
      );
    }

    return _remember(
      new DriverSession(
        courierPrincipalId: new CourierPrincipalId(registered.user.principalId),
        token: registered.accessToken,
        refreshToken: registered.refreshToken,
      ),
      registered.expiresIn,
    );
  }

  @override
  Future<void> logout() async {
    final DriverSession? stored = await _store.read();

    await _chat.disconnectRealtime();
    if (stored != null) {
      await _push.forgetCurrentDevice(stored);
      await _revoke(stored);
    }

    await _store.clear();
    await _holderVault.forget();
  }

  Future<Result<DriverProfile>> _bound(
    DriverSession session,
    Result<DriverProfile> standing,
  ) async {
    if (standing case Ok<DriverProfile>(
      :final DriverProfile value,
    ) when value.courierPrincipalId != session.courierPrincipalId) {
      AppLogger.debug(
        'the fleet names this courier ${value.courierPrincipalId.value}',
      );
      await _store.rebind(value.courierPrincipalId);
    }

    return standing;
  }

  Future<void> _revoke(DriverSession session) async {
    try {
      await _tellIdentity(session.token, session.refreshToken);
    } on DioException catch (e) {
      final int? status = e.response?.statusCode;

      if (status != HttpStatus.unauthorized) {
        AppLogger.debug('logout not confirmed by identity: HTTP $status');

        return;
      }

      await _revokeRenewed();
    } on Object catch (e) {
      AppLogger.debug('logout not confirmed by identity: $e');
    }
  }

  Future<void> _revokeRenewed() async {
    final Result<DriverSession> renewed = await _renewer.renew();

    if (renewed case Ok<DriverSession>(:final DriverSession value)) {
      try {
        await _tellIdentity(value.token, value.refreshToken);
      } on Object catch (e) {
        AppLogger.debug('logout not confirmed by identity: $e');
      }
    }
  }

  Future<void> _tellIdentity(String accessToken, String refreshToken) {
    return _api
        .logout(
          _bearer(accessToken),
          new LogoutRequest(refreshToken: refreshToken),
        )
        .timeout(_logoutTimeout);
  }

  Future<Result<DriverSession>> _admit(SessionResponse auth) async {
    final Result<DriverProfile> standing = await _fleet.check(auth.accessToken);

    switch (standing) {
      case Ok<DriverProfile>(:final DriverProfile value):
        return _remember(
          new DriverSession(
            courierPrincipalId: value.courierPrincipalId,
            token: auth.accessToken,
            refreshToken: auth.refreshToken,
          ),
          auth.expiresIn,
        );
      case Err<DriverProfile>(:final Failure failure)
          when failure is PendingApprovalFailure:
        await _remember(
          new DriverSession(
            courierPrincipalId: null,
            token: auth.accessToken,
            refreshToken: auth.refreshToken,
          ),
          auth.expiresIn,
        );

        return new Err<DriverSession>(failure);
      case Err<DriverProfile>(:final Failure failure):
        await _abandon(auth);

        return new Err<DriverSession>(failure);
    }
  }

  Future<void> _abandon(SessionResponse auth) async {
    try {
      await _tellIdentity(auth.accessToken, auth.refreshToken);
    } on Object catch (e) {
      AppLogger.debug('a session the fleet did not admit was not revoked: $e');
    }
  }

  Future<Result<DriverSession>> _remember(
    DriverSession session,
    int expiresIn,
  ) async {
    await _store.save(
      session,
      clock.now().toUtc().add(new Duration(seconds: expiresIn)),
    );
    if (session.courierPrincipalId != null) {
      unawaited(_push.registerDeviceIfNeeded());
    }

    return new Ok<DriverSession>(session);
  }

  String _bearer(String token) => 'Bearer $token';

  Failure? _clientRefusal(Response<dynamic>? response) {
    if (IdentityError.proofUnverifiable(response)) {
      return const ServiceUnavailableFailure(
        reason: ServiceUnavailableReason.proofUnverifiable,
      );
    }

    if (IdentityError.refusesProof(response)) {
      return const UntrustedClientFailure();
    }

    if (IdentityError.mismatchedClient(response)) {
      return const AuthFailure(reason: AuthFailureReason.otherClient);
    }

    if (IdentityError.outdatedClient(response)) {
      return IdentityError.updateFailureOf(response);
    }

    final BotChallengeReason? botReason = IdentityError.botChallengeReasonOf(
      response,
    );
    if (botReason != null) {
      return new BotChallengeRequiredFailure(
        botReason,
        challengePath: IdentityError.botChallengeUrlOf(response),
      );
    }

    if (IdentityError.isBotChallengeUnavailable(response)) {
      return const BotChallengeUnavailableFailure();
    }

    return null;
  }

  Failure _delayed(Response<dynamic>? response) {
    final Duration? wait = IdentityError.delayOf(response);

    return wait == null
        ? const RefusedFailure(reason: RefusedReason.tooManyAttempts)
        : new SignInDelayedFailure(wait);
  }

  Failure _codeRefused(Response<dynamic>? response) {
    if (IdentityError.wrongCode(response)) {
      return const RefusedFailure(reason: RefusedReason.wrongTwoFactorCode);
    }

    if (IdentityError.challengeExhausted(response)) {
      return const ChallengeSpentFailure(
        reason: ChallengeSpentReason.exhausted,
      );
    }

    if (IdentityError.challengeSpent(response)) {
      return const ChallengeSpentFailure(reason: ChallengeSpentReason.spent);
    }

    return const ChallengeSpentFailure(reason: ChallengeSpentReason.spent);
  }

  Failure _signInRefusal(Response<dynamic>? response) {
    final String? code = IdentityError.codeOf(response);

    AppLogger.debug(
      'sign-in refused: HTTP ${response?.statusCode} (${code ?? 'none'})',
    );

    return _clientRefusal(response) ??
        switch (response?.statusCode) {
          null => const NetworkFailure(),
          HttpStatus.unauthorized => const AuthFailure(
            reason: AuthFailureReason.invalidCredentials,
          ),
          HttpStatus.badRequest => new RefusedFailure(
            reason: RefusedReason.checkCredentials,
            errorCode: code,
          ),
          HttpStatus.tooManyRequests => _delayed(response),
          _ => const ServiceUnavailableFailure(
            reason: ServiceUnavailableReason.signIn,
          ),
        };
  }

  Failure _secondFactorRefusal(Response<dynamic>? response) {
    final String? code = IdentityError.codeOf(response);

    AppLogger.debug('second factor refused: HTTP ${response?.statusCode}');

    return _clientRefusal(response) ??
        switch (response?.statusCode) {
          null => const NetworkFailure(),
          HttpStatus.unauthorized => _codeRefused(response),
          HttpStatus.badRequest => new RefusedFailure(
            reason: RefusedReason.invalidTwoFactorCodeFormat,
            errorCode: code,
          ),
          HttpStatus.tooManyRequests => _delayed(response),
          _ => const ServiceUnavailableFailure(
            reason: ServiceUnavailableReason.secondFactor,
          ),
        };
  }

  Failure _registrationRefusal(Response<dynamic>? response) {
    final String? code = IdentityError.codeOf(response);

    AppLogger.debug('registration refused: HTTP ${response?.statusCode}');

    return _clientRefusal(response) ??
        switch (response?.statusCode) {
          null => const NetworkFailure(),
          HttpStatus.conflict => new RefusedFailure(
            reason: RefusedReason.emailAlreadyExists,
            errorCode: code,
          ),
          HttpStatus.badRequest => new RefusedFailure(
            reason: RefusedReason.checkRegistrationDetails,
            errorCode: code,
          ),
          HttpStatus.tooManyRequests => _delayed(response),
          _ => const ServiceUnavailableFailure(
            reason: ServiceUnavailableReason.registration,
          ),
        };
  }
}
