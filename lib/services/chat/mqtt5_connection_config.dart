import 'package:flutter/foundation.dart';

@immutable
class Mqtt5ConnectionConfig {
  const Mqtt5ConnectionConfig({
    required this.host,
    required this.port,
    required this.clientId,
    required this.username,
    required this.password,
    required this.keepAliveSeconds,
  });

  final String host;
  final int port;
  final String clientId;
  final String username;
  final Uint8List password;
  final int keepAliveSeconds;
}
