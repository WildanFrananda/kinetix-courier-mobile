import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/logging/app_logger.dart';
import 'package:kinetix_courier/services/chat/mqtt5_connection_config.dart';
import 'package:kinetix_courier/services/chat/mqtt5_connection_handle.dart';
import 'package:kinetix_courier/services/chat/mqtt5_packet.dart';
import 'package:kinetix_courier/services/chat/mqtt5_packet_codec.dart';
import 'package:kinetix_courier/services/chat/mqtt5_transport.dart';
import 'package:kinetix_courier/services/chat/mqtt5_transport_listener.dart';

@LazySingleton(as: Mqtt5Transport)
class TlsSocketMqtt5Transport implements Mqtt5Transport {
  TlsSocketMqtt5Transport(this._packetCodec);

  final Mqtt5PacketCodec _packetCodec;

  @override
  Mqtt5ConnectionHandle connect({
    required Mqtt5ConnectionConfig config,
    required Mqtt5TransportListener listener,
  }) {
    final _ActiveTlsHandle handle = new _ActiveTlsHandle(
      config: config,
      listener: listener,
      packetCodec: _packetCodec,
    );
    unawaited(handle.start());

    return handle;
  }
}

class _ActiveTlsHandle implements Mqtt5ConnectionHandle {
  _ActiveTlsHandle({
    required this.config,
    required this.listener,
    required this.packetCodec,
  });

  static const Duration _connectTimeout = Duration(seconds: 10);

  final Mqtt5ConnectionConfig config;
  final Mqtt5TransportListener listener;
  final Mqtt5PacketCodec packetCodec;

  SecureSocket? _socket;
  StreamSubscription<Uint8List>? _subscription;
  Uint8List _buffer = new Uint8List(0);
  Future<void> _writeTail = new Future<void>.value();
  bool _closed = false;

  Future<void> start() async {
    try {
      final SecureSocket socket = await SecureSocket.connect(
        config.host,
        config.port,
        timeout: _connectTimeout,
      );

      if (_closed) {
        _destroyQuietly(socket);

        return;
      }

      _socket = socket;

      _subscription = socket.listen(
        _onData,
        onError: (Object error, StackTrace stackTrace) {
          AppLogger.debug('mqtt5 socket error: $error');
          _finish(isTimeout: error is TimeoutException, isError: true);
        },
        onDone: () {
          _finish(isTimeout: false, isError: false);
        },
        cancelOnError: true,
      );

      final Uint8List connectBytes = packetCodec.encodeConnect(
        clientId: config.clientId,
        username: config.username,
        password: config.password,
        keepAliveSeconds: config.keepAliveSeconds,
      );
      final bool sent = await send(connectBytes);
      if (!sent && !_closed) {
        _finish(isTimeout: false, isError: true);
      }
    } on TimeoutException {
      _finish(isTimeout: true, isError: true);
    } on Object catch (error) {
      AppLogger.debug('mqtt5 connect failed: $error');
      _finish(isTimeout: false, isError: true);
    }
  }

  void _onData(Uint8List chunk) {
    if (_closed || chunk.isEmpty) {
      return;
    }

    final Uint8List combined = new Uint8List(_buffer.length + chunk.length)
      ..setRange(0, _buffer.length, _buffer)
      ..setRange(_buffer.length, _buffer.length + chunk.length, chunk);

    try {
      final Mqtt5DecodedBatch decoded = packetCodec.decodeBufferedPackets(
        combined,
      );
      if (decoded.consumedBytes == combined.length) {
        _buffer = new Uint8List(0);
      } else if (decoded.consumedBytes > 0) {
        _buffer = Uint8List.fromList(
          Uint8List.sublistView(combined, decoded.consumedBytes),
        );
      } else {
        _buffer = combined;
      }

      for (final Mqtt5Packet packet in decoded.packets) {
        if (_closed) {
          return;
        }
        listener.onPacketReceived(packet);
      }
    } on FormatException catch (error) {
      AppLogger.debug('mqtt5 frame decode failed: $error');
      _finish(isTimeout: false, isError: true);
    }
  }

  @override
  Future<bool> send(Uint8List packetBytes) {
    if (_closed) {
      return new Future<bool>.value(false);
    }

    final Completer<bool> completer = new Completer<bool>();
    _writeTail = _writeTail.then((_) async {
      final SecureSocket? socket = _socket;
      if (_closed || socket == null) {
        completer.complete(false);

        return;
      }

      try {
        socket.add(packetBytes);
        await socket.flush();
        completer.complete(true);
      } on Object {
        completer.complete(false);
      }
    });

    return completer.future;
  }

  @override
  Future<void> close({bool sendDisconnect = false}) async {
    if (_closed) {
      return;
    }

    final SecureSocket? currentSocket = _socket;
    if (sendDisconnect && currentSocket != null) {
      try {
        await send(packetCodec.encodeDisconnect());
      } on Object {
        // Ignore disconnect flush failures during teardown.
      }
    }

    _closed = true;
    _socket = null;
    await _subscription?.cancel();
    _subscription = null;
    _destroyQuietly(currentSocket);
  }

  void _finish({required bool isTimeout, required bool isError}) {
    if (_closed) {
      return;
    }

    _closed = true;
    final SecureSocket? currentSocket = _socket;
    _socket = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
    _destroyQuietly(currentSocket);
    listener.onClosed(isTimeout: isTimeout, isError: isError);
  }

  void _destroyQuietly(SecureSocket? socket) {
    if (socket == null) {
      return;
    }

    try {
      socket.destroy();
    } on Object {
      // Ignore already-closed sockets.
    }
  }
}
