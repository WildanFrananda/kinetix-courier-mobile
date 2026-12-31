import 'dart:async';
import 'dart:io' show HttpStatus;

import 'package:clock/clock.dart';
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/dto/notification/forget_device_request.dart';
import 'package:kinetix_courier/dto/notification/register_device_request.dart';
import 'package:kinetix_courier/dto/notification/register_device_response.dart';
import 'package:kinetix_courier/dto/notification/verify_device_request.dart';
import 'package:kinetix_courier/models/auth/driver_session.dart';
import 'package:kinetix_courier/models/notification/incoming_call_wakeup.dart';
import 'package:kinetix_courier/models/notification/notification_permission_status.dart';
import 'package:kinetix_courier/models/notification/push_device_snapshot.dart';
import 'package:kinetix_courier/models/notification/push_notification_tap.dart';
import 'package:kinetix_courier/models/notification/push_registration_status.dart';
import 'package:kinetix_courier/models/notification/push_token_state.dart';
import 'package:kinetix_courier/models/notification/remote_push_message.dart';
import 'package:kinetix_courier/repositories/notification/push_notification_repository.dart';
import 'package:kinetix_courier/services/auth/answer_parser.dart';
import 'package:kinetix_courier/services/auth/session_renewer.dart';
import 'package:kinetix_courier/services/auth/token_store.dart';
import 'package:kinetix_courier/services/notification/fcm_client.dart';
import 'package:kinetix_courier/services/notification/local_notification_service.dart';
import 'package:kinetix_courier/services/notification/notification_api.dart';
import 'package:kinetix_courier/services/notification/notification_permission_service.dart';
import 'package:kinetix_courier/services/notification/push_background_handler.dart';
import 'package:kinetix_courier/services/notification/push_token_store.dart';

@LazySingleton(as: PushNotificationRepository)
class PushNotificationRepositoryImpl implements PushNotificationRepository {
  PushNotificationRepositoryImpl(
    this._api,
    this._tokenStore,
    this._renewer,
    this._pushStore,
    this._fcm,
    this._localNotifications,
    this._permissions,
  );

  static const int _maxDeviceTokenLength = 4096;
  static const int _maxNonceLength = 256;
  static const int _defaultRetryAfterSeconds = 60;
  static const Duration _forgetTimeout = Duration(seconds: 4);

  final NotificationApi _api;
  final TokenStore _tokenStore;
  final SessionRenewer _renewer;
  final PushTokenStore _pushStore;
  final FcmClient _fcm;
  final LocalNotificationService _localNotifications;
  final NotificationPermissionService _permissions;

  final StreamController<PushDeviceSnapshot> _snapshots =
      new StreamController<PushDeviceSnapshot>.broadcast();
  final StreamController<PushNotificationTap> _taps =
      new StreamController<PushNotificationTap>.broadcast();
  final StreamController<IncomingCallWakeup> _incomingCalls =
      new StreamController<IncomingCallWakeup>.broadcast();
  final Set<String> _inRunRegisteredPairs = <String>{};

  PushDeviceSnapshot _currentSnapshot = const PushDeviceSnapshot();
  Future<void> _serialTail = new Future<void>.value();
  bool _started = false;
  bool _disposed = false;

  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemotePushMessage>? _foregroundMsgSub;
  StreamSubscription<RemotePushMessage>? _openedAppSub;
  StreamSubscription<PushNotificationTap>? _localTapSub;

  @override
  PushDeviceSnapshot get currentSnapshot => _currentSnapshot;

  @override
  Stream<PushDeviceSnapshot> get snapshots => _snapshots.stream;

  @override
  Stream<PushNotificationTap> get taps => _taps.stream;

  @override
  Stream<IncomingCallWakeup> get incomingCalls => _incomingCalls.stream;

  @override
  String get platformWireName => _fcm.platformWireName;

  @override
  Future<void> start() async {
    if (_started || _disposed) {
      return;
    }

    _started = true;
    await _localNotifications.initialize();
    await _fcm.configureForegroundPresentation();

    _tokenRefreshSub = _fcm.onTokenRefresh.listen(
      (String token) => unawaited(_onTokenRotated(token)),
    );
    _foregroundMsgSub = _fcm.onForegroundMessage.listen(
      (RemotePushMessage msg) => unawaited(_onForegroundMessage(msg)),
    );
    _openedAppSub = _fcm.onMessageOpenedApp.listen(_onMessageOpened);
    _localTapSub = _localNotifications.taps.listen(_emitTap);

    final RemotePushMessage? initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      _onMessageOpened(initialMessage);
    }

    await refreshLocalSnapshot();
    await _flushPendingChallengeIfPresent();
  }

  @override
  Future<void> onAppResumed() async {
    if (_disposed) {
      return;
    }

    await _flushPendingChallengeIfPresent();
    final DriverSession? session = await _tokenStore.read();
    if (session != null && session.courierPrincipalId != null) {
      await registerDeviceIfNeeded();
    }
  }

  @override
  Future<PushDeviceSnapshot> refreshLocalSnapshot() {
    return _enqueue<PushDeviceSnapshot>(() async {
      final PushTokenState state = await _pushStore.read();
      final DriverSession? session = await _tokenStore.read();
      final PushDeviceSnapshot snapshot = _buildSnapshot(
        state: state,
        activePrincipalId: session?.courierPrincipalId?.value,
      );
      _publishSnapshot(snapshot);

      return snapshot;
    });
  }

  @override
  Future<Result<PushDeviceSnapshot>> registerDeviceIfNeeded({
    bool force = false,
  }) {
    return _enqueue<Result<PushDeviceSnapshot>>(
      () => _registerLocked(force: force, allowAddressGoneRefresh: true),
    );
  }

  @override
  Future<Result<PushDeviceSnapshot>> handleVerificationChallenge({
    required String nonce,
    required String expiresAtIso,
  }) {
    final String trimmedNonce = nonce.trim();
    final String trimmedExpiresAt = expiresAtIso.trim();
    if (trimmedNonce.isEmpty || trimmedNonce.length > _maxNonceLength) {
      return new Future<Result<PushDeviceSnapshot>>.value(
        const Err<PushDeviceSnapshot>(
          RefusedFailure(reason: RefusedReason.notificationVerificationFailed),
        ),
      );
    }

    return _enqueue<Result<PushDeviceSnapshot>>(() async {
      PushTokenState state = await _pushStore.read();
      final DriverSession? session = await _tokenStore.read();
      final String? activePrincipalId = session?.courierPrincipalId?.value;

      if (trimmedNonce == state.lastRejectedNonce) {
        final PushDeviceSnapshot snapshot = _buildSnapshot(
          state: state,
          activePrincipalId: activePrincipalId,
        );
        _publishSnapshot(snapshot);

        return new Ok<PushDeviceSnapshot>(snapshot);
      }

      if (_isExpiredIso(trimmedExpiresAt)) {
        state = state.copyWith(
          pendingChallengeNonce: null,
          pendingChallengeExpiresAtIso: null,
        );
        await _pushStore.write(state);
        final PushDeviceSnapshot snapshot = _buildSnapshot(
          state: state,
          activePrincipalId: activePrincipalId,
        );
        _publishSnapshot(snapshot);

        return new Ok<PushDeviceSnapshot>(snapshot);
      }

      state = state.copyWith(
        pendingChallengeNonce: trimmedNonce,
        pendingChallengeExpiresAtIso: trimmedExpiresAt,
      );
      await _pushStore.write(state);

      return _redeemChallengeLocked(
        nonce: trimmedNonce,
        expiresAtIso: trimmedExpiresAt,
      );
    });
  }

  @override
  Future<void> forgetCurrentDevice(DriverSession session) {
    return _enqueue<void>(() async {
      final PushTokenState state = await _pushStore.read();
      final String? token = state.registeredToken ?? state.currentToken;
      if (token != null && token.isNotEmpty) {
        await _forgetTokenBestEffort(session, token);
      }

      _inRunRegisteredPairs.clear();
      final PushTokenState cleared = state.copyWith(
        registeredToken: null,
        registeredPrincipalId: null,
        pendingVerificationToken: null,
        pendingVerificationPrincipalId: null,
        pendingVerificationExpiresAtIso: null,
        pendingChallengeNonce: null,
        pendingChallengeExpiresAtIso: null,
        pendingForgetToken: null,
        pendingForgetPrincipalId: null,
        retryAfterEpochSeconds: null,
      );
      await _pushStore.write(cleared);
      _publishSnapshot(_buildSnapshot(state: cleared, activePrincipalId: null));
    });
  }

  @override
  Future<NotificationPermissionStatus> checkPermission() async {
    final PushTokenState state = await _pushStore.read();

    return _permissions.check(requestedBefore: state.permissionRequestedOnce);
  }

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    await _enqueue<void>(() async {
      final PushTokenState state = await _pushStore.read();
      if (!state.permissionRequestedOnce) {
        await _pushStore.write(state.copyWith(permissionRequestedOnce: true));
      }
    });

    final NotificationPermissionStatus status = await _permissions.request();
    if (status == NotificationPermissionStatus.granted) {
      unawaited(registerDeviceIfNeeded(force: true));
    }

    return status;
  }

  @override
  Future<bool> openSystemNotificationSettings() {
    return _permissions.openSystemSettings();
  }

  @override
  @disposeMethod
  Future<void> dispose() async {
    _disposed = true;
    await _tokenRefreshSub?.cancel();
    await _foregroundMsgSub?.cancel();
    await _openedAppSub?.cancel();
    await _localTapSub?.cancel();
    if (!_snapshots.isClosed) {
      await _snapshots.close();
    }
    if (!_taps.isClosed) {
      await _taps.close();
    }
    if (!_incomingCalls.isClosed) {
      await _incomingCalls.close();
    }
  }

  Future<void> _onTokenRotated(String newToken) async {
    final String trimmed = newToken.trim();
    if (trimmed.isEmpty || trimmed.length > _maxDeviceTokenLength) {
      return;
    }

    await _enqueue<Result<PushDeviceSnapshot>>(() async {
      final PushTokenState current = await _pushStore.read();
      final PushTokenState promoted = _promotePreviousTokenIfChanged(
        current,
        trimmed,
      );
      await _pushStore.write(promoted);

      return _registerLocked(force: true, allowAddressGoneRefresh: true);
    });
  }

  Future<void> _onForegroundMessage(RemotePushMessage message) async {
    final String? kind = message.data['kind']?.trim();
    if (kind == kDeviceVerificationKind) {
      final String nonce = message.data['nonce']?.trim() ?? '';
      final String expiresAtIso = message.data['expires_at']?.trim() ?? '';
      if (nonce.isNotEmpty && expiresAtIso.isNotEmpty) {
        await handleVerificationChallenge(
          nonce: nonce,
          expiresAtIso: expiresAtIso,
        );
      }

      return;
    }

    final IncomingCallWakeup? wakeup = IncomingCallWakeup.fromFcmData(
      message.data,
    );
    if (wakeup != null) {
      if (!_incomingCalls.isClosed) {
        _incomingCalls.add(wakeup);
      }
      if (wakeup.kind == CallWakeupKind.incoming) {
        await _localNotifications.showIncomingCall(wakeup: wakeup);
      } else {
        await _localNotifications.cancelIncomingCall(callId: wakeup.callId);
      }

      return;
    }

    final String title = message.title?.trim() ?? '';
    final String body = message.body?.trim() ?? '';
    if (title.isEmpty && body.isEmpty) {
      return;
    }

    await _localNotifications.showDispatchOrGeneral(
      title: title.isEmpty ? 'Kinetix Courier' : title,
      body: body,
      data: message.data,
    );
  }

  void _onMessageOpened(RemotePushMessage message) {
    _emitTap(PushNotificationTap.fromPushData(message.data));
  }

  void _emitTap(PushNotificationTap tap) {
    if (!_taps.isClosed) {
      _taps.add(tap);
    }
  }

  Future<void> _flushPendingChallengeIfPresent() {
    return _enqueue<void>(() async {
      final PushTokenState state = await _pushStore.read();
      final String? nonce = state.pendingChallengeNonce?.trim();
      final String? expiresAtIso = state.pendingChallengeExpiresAtIso?.trim();
      if (nonce == null ||
          nonce.isEmpty ||
          expiresAtIso == null ||
          expiresAtIso.isEmpty) {
        return;
      }

      if (_isExpiredIso(expiresAtIso) || nonce == state.lastRejectedNonce) {
        await _pushStore.write(
          state.copyWith(
            pendingChallengeNonce: null,
            pendingChallengeExpiresAtIso: null,
          ),
        );

        return;
      }

      await _redeemChallengeLocked(nonce: nonce, expiresAtIso: expiresAtIso);
    });
  }

  Future<Result<PushDeviceSnapshot>> _registerLocked({
    required bool force,
    required bool allowAddressGoneRefresh,
    String? overrideToken,
  }) async {
    final DriverSession? session = await _activeSession();
    final String? principalId = session?.courierPrincipalId?.value;
    if (session == null || principalId == null || principalId.isEmpty) {
      final PushTokenState state = await _pushStore.read();
      _publishSnapshot(_buildSnapshot(state: state, activePrincipalId: null));

      return const Err<PushDeviceSnapshot>(AuthFailure());
    }

    PushTokenState state = await _pushStore.read();
    final String? fetchedToken = overrideToken ?? await _fcm.fetchToken();
    final String? activeToken = fetchedToken ?? state.currentToken;

    if (activeToken == null || activeToken.isEmpty) {
      final PushDeviceSnapshot snapshot = _buildSnapshot(
        state: state,
        activePrincipalId: principalId,
        overrideStatus: PushRegistrationStatus.unregistered,
      );
      _publishSnapshot(snapshot);

      return new Ok<PushDeviceSnapshot>(snapshot);
    }

    if (activeToken.length > _maxDeviceTokenLength) {
      return const Err<PushDeviceSnapshot>(
        RefusedFailure(reason: RefusedReason.notificationDeviceRejected),
      );
    }

    final PushTokenState promoted = _promotePreviousTokenIfChanged(
      state,
      activeToken,
    );
    if (promoted != state) {
      state = promoted;
      await _pushStore.write(state);
    }

    final String? staleToken = state.pendingForgetToken;
    if (staleToken != null &&
        staleToken != activeToken &&
        state.pendingForgetPrincipalId == principalId) {
      final bool forgotten = await _forgetTokenBestEffort(session, staleToken);
      if (forgotten) {
        state = state.copyWith(
          pendingForgetToken: null,
          pendingForgetPrincipalId: null,
        );
        await _pushStore.write(state);
      }
    }

    final int nowEpoch = _nowEpochSeconds();
    final String pairKey = '$principalId:$activeToken';
    if (!force &&
        _inRunRegisteredPairs.contains(pairKey) &&
        state.registeredToken == activeToken &&
        state.registeredPrincipalId == principalId) {
      final PushDeviceSnapshot snapshot = _buildSnapshot(
        state: state,
        activePrincipalId: principalId,
        overrideStatus: PushRegistrationStatus.registered,
      );
      _publishSnapshot(snapshot);

      return new Ok<PushDeviceSnapshot>(snapshot);
    }

    final int? retryAfter = state.retryAfterEpochSeconds;
    if (!force && retryAfter != null && nowEpoch < retryAfter) {
      final PushRegistrationStatus status =
          state.pendingVerificationToken == activeToken &&
              state.pendingVerificationPrincipalId == principalId
          ? PushRegistrationStatus.verificationPending
          : PushRegistrationStatus.rateLimited;
      final PushDeviceSnapshot snapshot = _buildSnapshot(
        state: state,
        activePrincipalId: principalId,
        overrideStatus: status,
      );
      _publishSnapshot(snapshot);

      return new Ok<PushDeviceSnapshot>(snapshot);
    }

    final _ApiCallOutcome<RegisterDeviceResponse> outcome =
        await _withAuthenticatedCall<RegisterDeviceResponse>(session, (
          String token,
        ) async {
          final Object? raw = await _api.registerDevice(
            'Bearer $token',
            new RegisterDeviceRequest(
              deviceToken: activeToken,
              platform: _fcm.platformWireName,
            ),
          );
          final RegisterDeviceResponse? parsed = AnswerParser.parse(
            raw,
            RegisterDeviceResponse.fromJson,
            from: 'notification',
          );
          if (parsed == null) {
            return const _ApiCallOutcome<RegisterDeviceResponse>.failure(
              UnreadableAnswerFailure(
                source: UnreadableAnswerSource.notifications,
              ),
            );
          }

          return new _ApiCallOutcome<RegisterDeviceResponse>.ok(parsed);
        });

    if (outcome.value case final RegisterDeviceResponse dto) {
      if (dto.registered) {
        final PushTokenState updated = state.copyWith(
          currentToken: activeToken,
          registeredToken: activeToken,
          registeredPrincipalId: principalId,
          pendingVerificationToken: null,
          pendingVerificationPrincipalId: null,
          pendingVerificationExpiresAtIso: null,
          pendingChallengeNonce: null,
          pendingChallengeExpiresAtIso: null,
          retryAfterEpochSeconds: null,
        );
        await _pushStore.write(updated);
        _inRunRegisteredPairs.add(pairKey);
        final PushDeviceSnapshot snapshot = _buildSnapshot(
          state: updated,
          activePrincipalId: principalId,
          overrideStatus: PushRegistrationStatus.registered,
        );
        _publishSnapshot(snapshot);

        return new Ok<PushDeviceSnapshot>(snapshot);
      }

      final PushTokenState pending = state.copyWith(
        currentToken: activeToken,
        pendingVerificationToken: activeToken,
        pendingVerificationPrincipalId: principalId,
        pendingVerificationExpiresAtIso: dto.expiresAt,
        retryAfterEpochSeconds: null,
      );
      await _pushStore.write(pending);

      final String? bufferedNonce = pending.pendingChallengeNonce;
      final String? bufferedExpiresAt = pending.pendingChallengeExpiresAtIso;
      if (bufferedNonce != null &&
          bufferedNonce.isNotEmpty &&
          bufferedExpiresAt != null &&
          bufferedExpiresAt.isNotEmpty &&
          bufferedNonce != pending.lastRejectedNonce &&
          !_isExpiredIso(bufferedExpiresAt)) {
        return _redeemChallengeLocked(
          nonce: bufferedNonce,
          expiresAtIso: bufferedExpiresAt,
        );
      }

      final PushDeviceSnapshot snapshot = _buildSnapshot(
        state: pending,
        activePrincipalId: principalId,
        overrideStatus: PushRegistrationStatus.verificationPending,
      );
      _publishSnapshot(snapshot);

      return new Ok<PushDeviceSnapshot>(snapshot);
    }

    return _handleRegisterFailureLocked(
      outcome: outcome,
      state: state,
      activeToken: activeToken,
      principalId: principalId,
      allowAddressGoneRefresh: allowAddressGoneRefresh,
    );
  }

  Future<Result<PushDeviceSnapshot>> _handleRegisterFailureLocked({
    required _ApiCallOutcome<RegisterDeviceResponse> outcome,
    required PushTokenState state,
    required String activeToken,
    required String principalId,
    required bool allowAddressGoneRefresh,
  }) async {
    final Failure failure =
        outcome.failure ??
        const ServiceUnavailableFailure(
          reason: ServiceUnavailableReason.notifications,
        );
    final String? code = outcome.errorCode;
    final int nowEpoch = _nowEpochSeconds();

    if (code == 'ADDRESS_GONE' && allowAddressGoneRefresh) {
      final String? refreshed = await _fcm.refreshToken();
      if (refreshed != null &&
          refreshed.isNotEmpty &&
          refreshed != activeToken) {
        final PushTokenState reset = state.copyWith(
          currentToken: refreshed,
          registeredToken: state.registeredToken == activeToken
              ? null
              : state.registeredToken,
          registeredPrincipalId: state.registeredToken == activeToken
              ? null
              : state.registeredPrincipalId,
          pendingVerificationToken: null,
          pendingVerificationPrincipalId: null,
          pendingVerificationExpiresAtIso: null,
          retryAfterEpochSeconds: null,
        );
        await _pushStore.write(reset);

        return _registerLocked(
          force: true,
          allowAddressGoneRefresh: false,
          overrideToken: refreshed,
        );
      }
    }

    if (outcome.statusCode == HttpStatus.tooManyRequests) {
      final int waitSeconds =
          (outcome.retryAfterSeconds ?? _defaultRetryAfterSeconds).clamp(
            1,
            3600,
          );
      final int retryAt = nowEpoch + waitSeconds;
      final bool alreadyPending = code == 'VERIFICATION_ALREADY_PENDING';
      final PushTokenState updated = alreadyPending
          ? state.copyWith(
              pendingVerificationToken: activeToken,
              pendingVerificationPrincipalId: principalId,
              retryAfterEpochSeconds: retryAt,
            )
          : state.copyWith(retryAfterEpochSeconds: retryAt);
      await _pushStore.write(updated);

      if (alreadyPending) {
        final String? bufferedNonce = updated.pendingChallengeNonce;
        final String? bufferedExpiresAt = updated.pendingChallengeExpiresAtIso;
        if (bufferedNonce != null &&
            bufferedNonce.isNotEmpty &&
            bufferedExpiresAt != null &&
            bufferedExpiresAt.isNotEmpty &&
            bufferedNonce != updated.lastRejectedNonce &&
            !_isExpiredIso(bufferedExpiresAt)) {
          return _redeemChallengeLocked(
            nonce: bufferedNonce,
            expiresAtIso: bufferedExpiresAt,
          );
        }
      }

      _publishSnapshot(
        _buildSnapshot(
          state: updated,
          activePrincipalId: principalId,
          overrideStatus: alreadyPending
              ? PushRegistrationStatus.verificationPending
              : PushRegistrationStatus.rateLimited,
        ),
      );

      return new Err<PushDeviceSnapshot>(failure);
    }

    if (code == 'FOREIGN_DEVICE_TOKEN' || code == 'SENDER_REJECTED') {
      _publishSnapshot(
        _buildSnapshot(
          state: state,
          activePrincipalId: principalId,
          overrideStatus: PushRegistrationStatus.rejected,
        ),
      );

      return new Err<PushDeviceSnapshot>(failure);
    }

    if (outcome.retryAfterSeconds != null && outcome.retryAfterSeconds! > 0) {
      final PushTokenState updated = state.copyWith(
        retryAfterEpochSeconds: nowEpoch + outcome.retryAfterSeconds!,
      );
      await _pushStore.write(updated);
      _publishSnapshot(
        _buildSnapshot(
          state: updated,
          activePrincipalId: principalId,
          overrideStatus: PushRegistrationStatus.unavailable,
        ),
      );

      return new Err<PushDeviceSnapshot>(failure);
    }

    _publishSnapshot(
      _buildSnapshot(
        state: state,
        activePrincipalId: principalId,
        overrideStatus: PushRegistrationStatus.unavailable,
      ),
    );

    return new Err<PushDeviceSnapshot>(failure);
  }

  Future<Result<PushDeviceSnapshot>> _redeemChallengeLocked({
    required String nonce,
    required String expiresAtIso,
  }) async {
    final DriverSession? session = await _activeSession();
    final String? principalId = session?.courierPrincipalId?.value;
    if (session == null || principalId == null || principalId.isEmpty) {
      return const Err<PushDeviceSnapshot>(AuthFailure());
    }

    final PushTokenState state = await _pushStore.read();
    final String? expectedPrincipal = state.pendingVerificationPrincipalId;
    if (expectedPrincipal != null && expectedPrincipal != principalId) {
      return const Err<PushDeviceSnapshot>(AuthFailure());
    }

    final String? token =
        state.pendingVerificationToken ??
        state.currentToken ??
        await _fcm.fetchToken();
    if (token == null || token.isEmpty) {
      return const Err<PushDeviceSnapshot>(
        RefusedFailure(reason: RefusedReason.notificationDeviceRejected),
      );
    }

    if (_isExpiredIso(expiresAtIso)) {
      final PushTokenState cleared = state.copyWith(
        pendingChallengeNonce: null,
        pendingChallengeExpiresAtIso: null,
      );
      await _pushStore.write(cleared);
      final PushDeviceSnapshot snapshot = _buildSnapshot(
        state: cleared,
        activePrincipalId: principalId,
      );
      _publishSnapshot(snapshot);

      return new Ok<PushDeviceSnapshot>(snapshot);
    }

    final _ApiCallOutcome<RegisterDeviceResponse> outcome =
        await _withAuthenticatedCall<RegisterDeviceResponse>(session, (
          String accessToken,
        ) async {
          final Object? raw = await _api.verifyDevice(
            'Bearer $accessToken',
            new VerifyDeviceRequest(deviceToken: token, nonce: nonce),
          );
          final RegisterDeviceResponse? parsed = AnswerParser.parse(
            raw,
            RegisterDeviceResponse.fromJson,
            from: 'notification',
          );
          if (parsed == null) {
            return const _ApiCallOutcome<RegisterDeviceResponse>.failure(
              UnreadableAnswerFailure(
                source: UnreadableAnswerSource.notifications,
              ),
            );
          }

          return new _ApiCallOutcome<RegisterDeviceResponse>.ok(parsed);
        });

    if (outcome.value != null) {
      final PushTokenState verified = state.copyWith(
        currentToken: token,
        registeredToken: token,
        registeredPrincipalId: principalId,
        pendingVerificationToken: null,
        pendingVerificationPrincipalId: null,
        pendingVerificationExpiresAtIso: null,
        pendingChallengeNonce: null,
        pendingChallengeExpiresAtIso: null,
        retryAfterEpochSeconds: null,
      );
      await _pushStore.write(verified);
      _inRunRegisteredPairs.add('$principalId:$token');
      final PushDeviceSnapshot snapshot = _buildSnapshot(
        state: verified,
        activePrincipalId: principalId,
        overrideStatus: PushRegistrationStatus.registered,
      );
      _publishSnapshot(snapshot);

      return new Ok<PushDeviceSnapshot>(snapshot);
    }

    if (outcome.errorCode == 'VERIFICATION_FAILED') {
      final PushTokenState rejected = state.copyWith(
        pendingChallengeNonce: null,
        pendingChallengeExpiresAtIso: null,
        lastRejectedNonce: nonce,
      );
      await _pushStore.write(rejected);
      _publishSnapshot(
        _buildSnapshot(
          state: rejected,
          activePrincipalId: principalId,
          overrideStatus: PushRegistrationStatus.verificationPending,
        ),
      );

      return new Err<PushDeviceSnapshot>(
        outcome.failure ??
            const RefusedFailure(
              reason: RefusedReason.notificationVerificationFailed,
            ),
      );
    }

    if (outcome.errorCode == 'VERIFICATION_NOT_PENDING') {
      final PushTokenState cleared = state.copyWith(
        pendingVerificationToken: null,
        pendingVerificationPrincipalId: null,
        pendingVerificationExpiresAtIso: null,
        pendingChallengeNonce: null,
        pendingChallengeExpiresAtIso: null,
        retryAfterEpochSeconds: null,
      );
      await _pushStore.write(cleared);

      return _registerLocked(force: true, allowAddressGoneRefresh: true);
    }

    return new Err<PushDeviceSnapshot>(
      outcome.failure ??
          const ServiceUnavailableFailure(
            reason: ServiceUnavailableReason.notifications,
          ),
    );
  }

  Future<bool> _forgetTokenBestEffort(
    DriverSession session,
    String deviceToken,
  ) async {
    try {
      await _api
          .forgetDevice(
            'Bearer ${session.token}',
            new ForgetDeviceRequest(deviceToken: deviceToken),
          )
          .timeout(_forgetTimeout);

      return true;
    } on DioException catch (e) {
      if (e.response?.statusCode == HttpStatus.unauthorized) {
        final Result<DriverSession> renewed = await _renewer.renew();
        if (renewed case Ok<DriverSession>(value: final DriverSession fresh)) {
          try {
            await _api
                .forgetDevice(
                  'Bearer ${fresh.token}',
                  new ForgetDeviceRequest(deviceToken: deviceToken),
                )
                .timeout(_forgetTimeout);

            return true;
          } on Object catch (inner) {
            AppLogger.debug('forget device after renew skipped: $inner');
          }
        }
      } else {
        AppLogger.debug(
          'forget device skipped: HTTP ${e.response?.statusCode}',
        );
      }

      return false;
    } on Object catch (e) {
      AppLogger.debug('forget device skipped: $e');

      return false;
    }
  }

  Future<DriverSession?> _activeSession() async {
    final DriverSession? stored = await _tokenStore.read();
    if (stored == null) {
      return null;
    }

    if (!await _tokenStore.accessExpired()) {
      return stored;
    }

    return switch (await _renewer.renew()) {
      Ok<DriverSession>(:final DriverSession value) => value,
      Err<DriverSession>(:final Failure failure) =>
        failure is AuthFailure ? null : stored,
    };
  }

  Future<_ApiCallOutcome<T>> _withAuthenticatedCall<T>(
    DriverSession session,
    Future<_ApiCallOutcome<T>> Function(String accessToken) call,
  ) async {
    final _ApiCallOutcome<T> first = await _executeApiCall<T>(
      () => call(session.token),
    );
    if (first.statusCode == HttpStatus.unauthorized) {
      return switch (await _renewer.renew()) {
        Ok<DriverSession>(value: final DriverSession fresh) =>
          await _executeApiCall<T>(() => call(fresh.token)),
        Err<DriverSession>(:final Failure failure) =>
          new _ApiCallOutcome<T>.failure(failure),
      };
    }

    return first;
  }

  Future<_ApiCallOutcome<T>> _executeApiCall<T>(
    Future<_ApiCallOutcome<T>> Function() invoke,
  ) async {
    try {
      return await invoke();
    } on DioException catch (e) {
      final int? status = e.response?.statusCode;
      final String? errorCode = _extractErrorCode(e.response);
      final int? retryAfter = _extractRetryAfterSeconds(e.response);

      return new _ApiCallOutcome<T>.failure(
        _classifyFailure(status: status, errorCode: errorCode),
        statusCode: status,
        errorCode: errorCode,
        retryAfterSeconds: retryAfter,
      );
    } on Object {
      return const _ApiCallOutcome<Never>.failure(NetworkFailure());
    }
  }

  Failure _classifyFailure({required int? status, required String? errorCode}) {
    if (status == null) {
      return const NetworkFailure();
    }

    if (status == HttpStatus.unauthorized) {
      return const AuthFailure();
    }

    if (status == HttpStatus.tooManyRequests) {
      return new RefusedFailure(
        reason: RefusedReason.notificationRateLimited,
        errorCode: errorCode,
      );
    }

    if (errorCode == 'FOREIGN_DEVICE_TOKEN' || errorCode == 'SENDER_REJECTED') {
      return new RefusedFailure(
        reason: RefusedReason.notificationDeviceRejected,
        errorCode: errorCode,
      );
    }

    if (errorCode == 'VERIFICATION_FAILED' ||
        errorCode == 'VERIFICATION_NOT_PENDING') {
      return new RefusedFailure(
        reason: RefusedReason.notificationVerificationFailed,
        errorCode: errorCode,
      );
    }

    if (status == HttpStatus.badRequest ||
        status == HttpStatus.unprocessableEntity) {
      return new RefusedFailure(
        reason: RefusedReason.notificationDeviceRejected,
        errorCode: errorCode,
      );
    }

    return const ServiceUnavailableFailure(
      reason: ServiceUnavailableReason.notifications,
    );
  }

  String? _extractErrorCode(Response<dynamic>? response) {
    final Object? data = response?.data;
    if (data is Map<dynamic, dynamic>) {
      final Object? raw = data['error'] ?? data['code'];
      if (raw is String && raw.trim().isNotEmpty) {
        return raw.trim();
      }
    }

    return null;
  }

  int? _extractRetryAfterSeconds(Response<dynamic>? response) {
    final String? raw = response?.headers.value('retry-after')?.trim();
    if (raw == null || raw.isEmpty) {
      return null;
    }

    return int.tryParse(raw);
  }

  PushTokenState _promotePreviousTokenIfChanged(
    PushTokenState state,
    String freshToken,
  ) {
    final String? previousRegistered = state.registeredToken;
    final String? previousPrincipal = state.registeredPrincipalId;
    if (previousRegistered != null &&
        previousRegistered != freshToken &&
        previousPrincipal != null) {
      return state.copyWith(
        currentToken: freshToken,
        pendingForgetToken: previousRegistered,
        pendingForgetPrincipalId: previousPrincipal,
      );
    }

    return state.copyWith(currentToken: freshToken);
  }

  PushDeviceSnapshot _buildSnapshot({
    required PushTokenState state,
    required String? activePrincipalId,
    PushRegistrationStatus? overrideStatus,
  }) {
    final int nowEpoch = _nowEpochSeconds();
    final PushRegistrationStatus status =
        overrideStatus ??
        switch (true) {
          true
              when activePrincipalId != null &&
                  state.registeredToken != null &&
                  state.registeredToken == state.currentToken &&
                  state.registeredPrincipalId == activePrincipalId =>
            PushRegistrationStatus.registered,
          true
              when activePrincipalId != null &&
                  state.pendingVerificationToken != null &&
                  state.pendingVerificationPrincipalId == activePrincipalId &&
                  (state.pendingVerificationExpiresAtIso == null ||
                      !_isExpiredIso(state.pendingVerificationExpiresAtIso!)) =>
            PushRegistrationStatus.verificationPending,
          true
              when state.retryAfterEpochSeconds != null &&
                  nowEpoch < state.retryAfterEpochSeconds! =>
            PushRegistrationStatus.rateLimited,
          _ => PushRegistrationStatus.unregistered,
        };

    final int? activeRetryAfter =
        state.retryAfterEpochSeconds != null &&
            state.retryAfterEpochSeconds! > nowEpoch
        ? state.retryAfterEpochSeconds
        : null;

    return new PushDeviceSnapshot(
      status: status,
      currentToken: state.currentToken,
      registeredPrincipalId: state.registeredPrincipalId,
      verificationExpiresAtIso: state.pendingVerificationExpiresAtIso,
      retryAfterEpochSeconds: activeRetryAfter,
    );
  }

  void _publishSnapshot(PushDeviceSnapshot snapshot) {
    _currentSnapshot = snapshot;
    if (!_snapshots.isClosed) {
      _snapshots.add(snapshot);
    }
  }

  bool _isExpiredIso(String isoTimestamp) {
    final DateTime? parsed = DateTime.tryParse(isoTimestamp.trim());
    if (parsed == null) {
      return true;
    }

    return parsed.toUtc().millisecondsSinceEpoch <=
        clock.now().toUtc().millisecondsSinceEpoch;
  }

  int _nowEpochSeconds() =>
      clock.now().toUtc().millisecondsSinceEpoch ~/
      Duration.millisecondsPerSecond;

  Future<T> _enqueue<T>(Future<T> Function() action) {
    final Completer<T> completer = new Completer<T>();
    _serialTail = _serialTail.then((_) async {
      try {
        completer.complete(await action());
      } on Object catch (e, stackTrace) {
        completer.completeError(e, stackTrace);
      }
    });

    return completer.future;
  }
}

class _ApiCallOutcome<T> {
  const _ApiCallOutcome.ok(T this.value)
    : failure = null,
      statusCode = null,
      errorCode = null,
      retryAfterSeconds = null;

  const _ApiCallOutcome.failure(
    Failure this.failure, {
    this.statusCode,
    this.errorCode,
    this.retryAfterSeconds,
  }) : value = null;

  final T? value;
  final Failure? failure;
  final int? statusCode;
  final String? errorCode;
  final int? retryAfterSeconds;
}
