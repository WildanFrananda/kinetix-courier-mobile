import 'package:flutter/foundation.dart';

@immutable
sealed class Mqtt5Packet {
  const Mqtt5Packet();
}

@immutable
class Mqtt5ConnAckPacket extends Mqtt5Packet {
  const Mqtt5ConnAckPacket({
    required this.sessionPresent,
    required this.reasonCode,
    this.serverKeepAliveSeconds,
  });

  final bool sessionPresent;
  final int reasonCode;
  final int? serverKeepAliveSeconds;
}

@immutable
class Mqtt5SubAckPacket extends Mqtt5Packet {
  const Mqtt5SubAckPacket({required this.packetId, required this.reasonCodes});

  final int packetId;
  final List<int> reasonCodes;
}

@immutable
class Mqtt5PublishPacket extends Mqtt5Packet {
  const Mqtt5PublishPacket({
    required this.topic,
    required this.qos,
    required this.dup,
    required this.retain,
    required this.payload,
    this.packetId,
    this.correlationData,
  });

  final String topic;
  final int qos;
  final bool dup;
  final bool retain;
  final int? packetId;
  final Uint8List? correlationData;
  final Uint8List payload;
}

@immutable
class Mqtt5PubAckPacket extends Mqtt5Packet {
  const Mqtt5PubAckPacket({required this.packetId, required this.reasonCode});

  final int packetId;
  final int reasonCode;
}

@immutable
class Mqtt5PingRespPacket extends Mqtt5Packet {
  const Mqtt5PingRespPacket();
}

@immutable
class Mqtt5DisconnectPacket extends Mqtt5Packet {
  const Mqtt5DisconnectPacket({required this.reasonCode});

  final int reasonCode;
}
