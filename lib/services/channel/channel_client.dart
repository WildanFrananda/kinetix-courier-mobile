import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/config/app_config.dart';
import 'package:kinetix_courier/core/logging/app_logger.dart';
import 'package:kinetix_courier/models/auth/driver_session.dart';
import 'package:kinetix_courier/models/common/enums.dart';
import 'package:kinetix_courier/models/common/ids.dart';
import 'package:kinetix_courier/models/tracking/telemetry_ping.dart';
import 'package:kinetix_courier/services/channel/channel_event.dart';
import 'package:kinetix_courier/services/channel/channel_exception.dart';
import 'package:kinetix_courier/services/channel/channel_reply.dart';
import 'package:kinetix_courier/services/channel/channel_socket.dart';
import 'package:kinetix_courier/services/channel/handshake_refused_exception.dart';
import 'package:kinetix_courier/services/channel/join_refused_exception.dart';
import 'package:kinetix_courier/services/channel/push_timeout_exception.dart';
import 'package:kinetix_courier/services/channel/ws_channel_socket.dart';

typedef SocketConnector =
    ChannelSocket Function(Uri uri, Map<String, dynamic> headers);

@lazySingleton
class ChannelClient {
  ChannelClient() : _connect = WsChannelSocket.connect;

  @visibleForTesting
  ChannelClient.withConnector(this._connect);

  static const Duration heartbeatInterval = Duration(seconds: 30);
  static const Duration heartbeatTimeout = Duration(seconds: 10);
  static const Duration pushTimeout = Duration(seconds: 5);
  static const Duration joinTimeout = Duration(seconds: 10);
  static const int schemaVersion = 1;

  static const String _notApprovedReason = 'pending_approval';
  static const Set<String> _refusingJoinReasons = <String>{
    'forbidden',
    'not_found',
    'unauthorized',
  };

  final SocketConnector _connect;

  final StreamController<ChannelEvent> _events =
      new StreamController<ChannelEvent>.broadcast();
  final StreamController<ConnectionStatus> _statusCtrl =
      new StreamController<ConnectionStatus>.broadcast();
  final StreamController<void> _refusedCtrl =
      new StreamController<void>.broadcast();
  final StreamController<void> _notApprovedCtrl =
      new StreamController<void>.broadcast();

  final Map<String, Completer<ChannelReply>> _pending =
      <String, Completer<ChannelReply>>{};

  final Random _rng = new Random();

  ChannelSocket? _socket;
  StreamSubscription<dynamic>? _sub;
  Completer<ChannelEvent>? _snapshotCompleter;
  Timer? _heartbeatTimer;
  Timer? _reconnectTimer;

  DriverSession? _session;
  String _wsBase = '';
  int _ref = 0;
  String? _joinStatus;
  int _backoffAttempt = 0;
  bool _probing = false;
  ConnectionStatus _status = ConnectionStatus.disconnected;

  Stream<ChannelEvent> get events => _events.stream;
  Stream<ConnectionStatus> get statusStream => _statusCtrl.stream;
  Stream<void> get refused => _refusedCtrl.stream;
  Stream<void> get notApproved => _notApprovedCtrl.stream;
  ConnectionStatus get status => _status;
  String? get joinStatus => _joinStatus;
  CourierPrincipalId? get courierPrincipalId => _session?.courierPrincipalId;

  @visibleForTesting
  static Uri socketUri(String wsBase) =>
      Uri.parse(wsBase).replace(path: AppConfig.driverSocketPath);

  @visibleForTesting
  static Map<String, String> headersFor(String token) => <String, String>{
    'Authorization': 'Bearer $token',
  };

  Future<void> connect(DriverSession session, {String? wsBase}) async {
    _reconnectTimer?.cancel();
    await _teardownSocket();

    _session = session;
    _wsBase = wsBase ?? _wsBase;
    _backoffAttempt = 0;
    await _open();
  }

  Future<void> disconnect() async {
    _session = null;
    _joinStatus = null;
    _reconnectTimer?.cancel();
    await _teardownSocket();
    _setStatus(ConnectionStatus.disconnected);
  }

  Future<ChannelReply> ping(TelemetryPing p) =>
      push('courier.location.ping', _position(p));

  Future<ChannelReply> pingBatch(
    CourierPrincipalId owner,
    List<TelemetryPing> pings,
  ) {
    if (_session?.courierPrincipalId != owner) {
      return Future<ChannelReply>.error(
        const ChannelException('the socket belongs to another courier'),
      );
    }

    return push('courier.location.batch', <String, dynamic>{
      'pings': <Map<String, dynamic>>[
        for (final TelemetryPing p in pings) _position(p),
      ],
    });
  }

  Future<ChannelReply> setStatus(String status) =>
      push('courier.duty.set', <String, dynamic>{'status': status});

  Future<ChannelReply> pickup(int orderId) =>
      push('matching.job.pickup', <String, dynamic>{'orderId': orderId});

  Future<ChannelReply> podUpload(int orderId, String photoSha256) => push(
    'matching.job.podUpload',
    <String, dynamic>{'orderId': orderId, 'photoSha256': photoSha256},
  );

  Future<ChannelReply> delivered(
    int orderId, {
    String? podPhotoUrl,
    String? podSignature,
  }) => push('matching.job.delivered', <String, dynamic>{
    'orderId': orderId,
    'podPhotoUrl': ?podPhotoUrl,
    'podSignature': ?podSignature,
  });

  Future<ChannelReply> push(String event, Map<String, dynamic> payload) {
    final ChannelSocket? socket = _socket;

    if (socket == null ||
        _session == null ||
        _status != ConnectionStatus.connected) {
      return Future<ChannelReply>.error(
        const ChannelException('not connected'),
      );
    }

    final String requestId = _nextRequestId();
    final Completer<ChannelReply> completer = new Completer<ChannelReply>();

    _pending[requestId] = completer;

    socket.add(
      jsonEncode(<String, dynamic>{
        'event': event,
        'requestId': requestId,
        'schemaVersion': schemaVersion,
        'sentAt': DateTime.now().toUtc().toIso8601String(),
        'data': payload,
      }),
    );

    return completer.future.timeout(
      pushTimeout,
      onTimeout: () {
        _pending.remove(requestId);
        _probe();
        throw new PushTimeoutException(event);
      },
    );
  }

  Map<String, dynamic> _position(TelemetryPing p) => <String, dynamic>{
    'latitude': p.latitude,
    'longitude': p.longitude,
    'recordedAt': p.recordedAt.toUtc().toIso8601String(),
    'speedKmh': ?p.speedKmh,
    'bearingDeg': ?p.bearingDeg,
  };

  String _nextRequestId() {
    final int ms = DateTime.now().toUtc().millisecondsSinceEpoch;
    final int seq = (++_ref) & 0x0FFF;
    final List<int> bytes = <int>[
      (ms >> 40) & 0xFF,
      (ms >> 32) & 0xFF,
      (ms >> 24) & 0xFF,
      (ms >> 16) & 0xFF,
      (ms >> 8) & 0xFF,
      ms & 0xFF,
      0x70 | ((seq >> 8) & 0x0F),
      seq & 0xFF,
      0x80 | _rng.nextInt(64),
      _rng.nextInt(256),
      _rng.nextInt(256),
      _rng.nextInt(256),
      _rng.nextInt(256),
      _rng.nextInt(256),
      _rng.nextInt(256),
      _rng.nextInt(256),
    ];
    final String hex = <String>[
      for (final int value in bytes) value.toRadixString(16).padLeft(2, '0'),
    ].join();

    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20, 32)}';
  }

  void reconnectNow() {
    if (_session == null ||
        _status == ConnectionStatus.connected ||
        _status == ConnectionStatus.connecting) {
      return;
    }

    _reconnectTimer?.cancel();
    _backoffAttempt = 0;
    unawaited(_open());
  }

  Future<void> _open() async {
    final DriverSession? session = _session;

    if (session == null) {
      return;
    }

    final CourierPrincipalId? courier = session.courierPrincipalId;

    if (courier == null) {
      AppLogger.debug('no courier is known for this session yet');
      _refuse(_notApprovedCtrl);

      return;
    }

    _setStatus(ConnectionStatus.connecting);

    try {
      final ChannelSocket socket = _connect(
        socketUri(_wsBase),
        headersFor(session.token),
      );

      await socket.ready;

      if (!identical(_session, session)) {
        await socket.close();

        return;
      }

      final Completer<ChannelEvent> snapshot = new Completer<ChannelEvent>();
      _snapshotCompleter = snapshot;
      _socket = socket;
      _sub = socket.stream.listen(
        _onMessage,
        onDone: _onClosed,
        onError: (Object _, _) => _onClosed(),
        cancelOnError: true,
      );

      final ChannelEvent initial = await snapshot.future.timeout(joinTimeout);

      if (!identical(_session, session)) {
        await socket.close();

        return;
      }

      final Object? duty = initial.payload['dutyStatus'];
      _joinStatus = duty is String ? duty : null;
      _backoffAttempt = 0;
      _setStatus(ConnectionStatus.connected);
      _startHeartbeat();

      if (!_events.isClosed) {
        _events.add(initial);
      }
    } on HandshakeRefusedException catch (e) {
      AppLogger.debug('socket upgrade answered ${e.statusCode}');
      await _teardownSocket();

      if (e.isRefusal) {
        _refuse(_refusedCtrl);
      } else {
        _scheduleReconnect();
      }
    } on JoinRefusedException catch (e) {
      AppLogger.debug('join refused: ${e.reason}');
      await _teardownSocket();

      if (e.reason == _notApprovedReason) {
        _refuse(_notApprovedCtrl);
      } else if (_refusingJoinReasons.contains(e.reason)) {
        _refuse(_refusedCtrl);
      } else {
        _scheduleReconnect();
      }
    } on Object catch (e) {
      AppLogger.debug('socket unavailable: $e');
      await _teardownSocket();
      _scheduleReconnect();
    }
  }

  void _refuse(StreamController<void> signal) {
    _session = null;
    _joinStatus = null;
    _setStatus(ConnectionStatus.disconnected);

    if (!signal.isClosed) {
      signal.add(null);
    }
  }

  void _onMessage(dynamic raw) {
    final Map<String, dynamic> frame;
    final String event;

    try {
      frame = (jsonDecode(raw as String) as Map<dynamic, dynamic>)
          .cast<String, dynamic>();
      final Object? rawEvent = frame['event'];

      if (rawEvent is! String || rawEvent.isEmpty) {
        throw const FormatException('missing event field');
      }

      event = rawEvent;
    } on Object catch (e) {
      AppLogger.error('dropped an unreadable frame', error: e);

      return;
    }

    final Object? requestId = frame['requestId'];
    final Object? rawData = frame['data'];
    final Map<String, dynamic> data = rawData is Map<dynamic, dynamic>
        ? rawData.cast<String, dynamic>()
        : <String, dynamic>{};

    if (event == 'command.ack' || event == 'system.pong') {
      final Completer<ChannelReply>? completer = requestId is String
          ? _pending.remove(requestId)
          : null;

      completer?.complete(new ChannelReply('ok', data));

      return;
    }

    if (event == 'command.error') {
      final Object? rawError = frame['error'];
      final Map<String, dynamic> error = rawError is Map<dynamic, dynamic>
          ? rawError.cast<String, dynamic>()
          : <String, dynamic>{};
      final Completer<ChannelReply>? completer = requestId is String
          ? _pending.remove(requestId)
          : null;

      if (completer != null) {
        completer.complete(new ChannelReply('error', error));

        return;
      }

      final Completer<ChannelEvent>? snapshot = _snapshotCompleter;

      if (snapshot != null && !snapshot.isCompleted) {
        final Object? reason = error['reason'];
        snapshot.completeError(
          new JoinRefusedException(reason is String ? reason : 'error'),
        );
      }

      return;
    }

    final Object? rawSeq = frame['sequence'];
    final Object? rawOccurred = frame['occurredAt'];
    final ChannelEvent channelEvent = new ChannelEvent(
      event,
      data,
      eventId: frame['eventId'] as String?,
      orderId: frame['orderId'] as String?,
      sequence: rawSeq is num ? rawSeq.toInt() : null,
      occurredAt: rawOccurred is String ? DateTime.tryParse(rawOccurred) : null,
    );

    final Completer<ChannelEvent>? snapshot = _snapshotCompleter;

    if (event == 'matching.job.snapshot' &&
        snapshot != null &&
        !snapshot.isCompleted) {
      snapshot.complete(channelEvent);

      return;
    }

    if (!_events.isClosed) {
      _events.add(channelEvent);
    }
  }

  void _onClosed() {
    final Completer<ChannelEvent>? snapshot = _snapshotCompleter;

    if (snapshot != null && !snapshot.isCompleted) {
      snapshot.completeError(const ChannelException('socket closed'));

      return;
    }

    if (_session == null) {
      return;
    }

    _scheduleReconnect();
  }

  void _startHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = new Timer.periodic(heartbeatInterval, (_) => _probe());
  }

  void _probe() {
    final ChannelSocket? socket = _socket;

    if (socket == null || _probing) {
      return;
    }

    final String requestId = _nextRequestId();
    final Completer<ChannelReply> completer = new Completer<ChannelReply>();

    _probing = true;
    _pending[requestId] = completer;
    socket.add(
      jsonEncode(<String, dynamic>{
        'event': 'system.ping',
        'requestId': requestId,
        'schemaVersion': schemaVersion,
        'sentAt': DateTime.now().toUtc().toIso8601String(),
        'data': <String, dynamic>{},
      }),
    );

    unawaited(
      completer.future
          .timeout(heartbeatTimeout)
          .then<void>(
            (ChannelReply _) {
              _probing = false;
            },
            onError: (Object e) {
              _probing = false;
              _pending.remove(requestId);

              if (identical(_socket, socket)) {
                AppLogger.debug('heartbeat unanswered, reconnecting: $e');
                _scheduleReconnect();
              }
            },
          ),
    );
  }

  void _scheduleReconnect() {
    unawaited(_teardownSocket());

    if (_session == null) {
      return;
    }

    _setStatus(ConnectionStatus.reconnecting);

    final int base = min(30, pow(2, _backoffAttempt).toInt());
    final int ms = base * 1000 + _rng.nextInt(1000);

    AppLogger.debug('reconnect in ${ms}ms (attempt ${_backoffAttempt + 1})');

    _backoffAttempt++;
    _reconnectTimer?.cancel();
    _reconnectTimer = new Timer(
      new Duration(milliseconds: ms),
      () => unawaited(_open()),
    );
  }

  Future<void> _teardownSocket() async {
    _heartbeatTimer?.cancel();
    _probing = false;

    final Completer<ChannelEvent>? snapshot = _snapshotCompleter;
    _snapshotCompleter = null;

    if (snapshot != null && !snapshot.isCompleted) {
      snapshot.completeError(const ChannelException('socket closed'));
    }

    final ChannelSocket? socket = _socket;

    _socket = null;

    for (final Completer<ChannelReply> c in _pending.values) {
      if (!c.isCompleted) {
        c.completeError(const ChannelException('socket closed'));
      }
    }

    _pending.clear();
    await _sub?.cancel();
    _sub = null;
    await socket?.close();
  }

  void _setStatus(ConnectionStatus s) {
    if (_statusCtrl.isClosed) {
      return;
    }

    _status = s;
    AppLogger.debug('connection: ${s.name}');
    _statusCtrl.add(s);
  }

  @disposeMethod
  Future<void> dispose() async {
    _session = null;
    _reconnectTimer?.cancel();
    await _teardownSocket();
    await _events.close();
    await _statusCtrl.close();
    await _refusedCtrl.close();
    await _notApprovedCtrl.close();
  }
}
