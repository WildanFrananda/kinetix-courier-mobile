import 'dart:convert';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/services/chat/mqtt5_packet.dart';

class Mqtt5DecodedBatch {
  const Mqtt5DecodedBatch({required this.packets, required this.consumedBytes});

  final List<Mqtt5Packet> packets;
  final int consumedBytes;
}

@lazySingleton
class Mqtt5PacketCodec {
  const Mqtt5PacketCodec();

  static const int reasonSuccess = 0x00;
  static const int reasonBadUsernameOrPassword = 0x86;
  static const int reasonNotAuthorized = 0x87;
  static const int reasonSessionTakenOver = 0x8E;
  static const int reasonAdministrativeAction = 0x98;

  static const String _protocolName = 'MQTT';
  static const int _protocolLevelV5 = 5;
  static const int _connectFlagsCleanUserPass = 0xC2;
  static const int _packetTypeConnect = 1;
  static const int _packetTypeConnAck = 2;
  static const int _packetTypePublish = 3;
  static const int _packetTypePubAck = 4;
  static const int _packetTypeSubscribe = 8;
  static const int _packetTypeSubAck = 9;
  static const int _packetTypePingReq = 12;
  static const int _packetTypePingResp = 13;
  static const int _packetTypeDisconnect = 14;
  static const int _propCorrelationData = 0x09;
  static const int _propServerKeepAlive = 0x13;
  static const int _maxPacketBodyBytes = 262144;

  Uint8List encodeConnect({
    required String clientId,
    required String username,
    required Uint8List password,
    required int keepAliveSeconds,
  }) {
    final BytesBuilder body = new BytesBuilder(copy: false);
    _writeUtf8String(body, _protocolName);
    body
      ..addByte(_protocolLevelV5)
      ..addByte(_connectFlagsCleanUserPass);
    _writeUint16(body, keepAliveSeconds.clamp(0, 65535));
    _writeVariableByteInt(body, 0);
    _writeUtf8String(body, clientId);
    _writeUtf8String(body, username);
    _writeBinaryData(body, password);

    return _framePacket(_packetTypeConnect << 4, body.takeBytes());
  }

  Uint8List encodeSubscribe({
    required int packetId,
    required List<String> topicFilters,
    int qos = 1,
  }) {
    final BytesBuilder body = new BytesBuilder(copy: false);
    _writeUint16(body, packetId);
    _writeVariableByteInt(body, 0);
    final int options = qos.clamp(0, 2);
    for (final String filter in topicFilters) {
      _writeUtf8String(body, filter);
      body.addByte(options);
    }

    return _framePacket((_packetTypeSubscribe << 4) | 0x02, body.takeBytes());
  }

  Uint8List encodePublish({
    required String topic,
    required Uint8List payload,
    int? packetId,
    int qos = 1,
    bool dup = false,
    Uint8List? correlationData,
  }) {
    final int normalizedQos = qos.clamp(0, 2);
    final int flags = (dup ? 0x08 : 0x00) | (normalizedQos << 1);
    final BytesBuilder body = new BytesBuilder(copy: false);
    _writeUtf8String(body, topic);
    if (normalizedQos > 0) {
      _writeUint16(body, packetId ?? 1);
    }

    final BytesBuilder properties = new BytesBuilder(copy: false);
    if (correlationData != null && correlationData.isNotEmpty) {
      properties.addByte(_propCorrelationData);
      _writeBinaryData(properties, correlationData);
    }

    final Uint8List propertyBytes = properties.takeBytes();
    _writeVariableByteInt(body, propertyBytes.length);
    body
      ..add(propertyBytes)
      ..add(payload);

    return _framePacket((_packetTypePublish << 4) | flags, body.takeBytes());
  }

  Uint8List encodePubAck(int packetId, {int reasonCode = reasonSuccess}) {
    final BytesBuilder body = new BytesBuilder(copy: false);
    _writeUint16(body, packetId);
    if (reasonCode != reasonSuccess) {
      body.addByte(reasonCode & 0xFF);
      _writeVariableByteInt(body, 0);
    }

    return _framePacket(_packetTypePubAck << 4, body.takeBytes());
  }

  Uint8List encodePingReq() {
    return Uint8List.fromList(<int>[_packetTypePingReq << 4, 0x00]);
  }

  Uint8List encodeDisconnect({int reasonCode = reasonSuccess}) {
    if (reasonCode == reasonSuccess) {
      return Uint8List.fromList(<int>[_packetTypeDisconnect << 4, 0x00]);
    }

    return _framePacket(
      _packetTypeDisconnect << 4,
      Uint8List.fromList(<int>[reasonCode & 0xFF, 0x00]),
    );
  }

  Mqtt5DecodedBatch decodeBufferedPackets(Uint8List buffer) {
    final List<Mqtt5Packet> packets = <Mqtt5Packet>[];
    int offset = 0;

    while (offset < buffer.length) {
      final int firstByte = buffer[offset];
      final int packetType = (firstByte >> 4) & 0x0F;
      final int flags = firstByte & 0x0F;

      int pos = offset + 1;
      int multiplier = 1;
      int remainingLength = 0;
      int count = 0;
      bool headerComplete = false;

      while (count < 4 && pos < buffer.length) {
        final int encodedByte = buffer[pos++];
        remainingLength += (encodedByte & 0x7F) * multiplier;
        if ((encodedByte & 0x80) == 0) {
          headerComplete = true;
          break;
        }
        multiplier *= 128;
        count += 1;
      }

      if (!headerComplete) {
        if (count >= 4) {
          throw const FormatException('Malformed MQTT variable byte integer');
        }
        break;
      }

      if (remainingLength < 0 || remainingLength > _maxPacketBodyBytes) {
        throw const FormatException('MQTT packet exceeds maximum allowed size');
      }

      if (pos + remainingLength > buffer.length) {
        break;
      }

      final Uint8List body = Uint8List.sublistView(
        buffer,
        pos,
        pos + remainingLength,
      );
      packets.add(
        _decodePacketBody(packetType: packetType, flags: flags, body: body),
      );
      offset = pos + remainingLength;
    }

    return new Mqtt5DecodedBatch(packets: packets, consumedBytes: offset);
  }

  Mqtt5Packet _decodePacketBody({
    required int packetType,
    required int flags,
    required Uint8List body,
  }) {
    final _ByteReader reader = new _ByteReader(body);

    return switch (packetType) {
      _packetTypeConnAck => _decodeConnAck(reader),
      _packetTypePublish => _decodePublish(flags, reader),
      _packetTypePubAck => _decodePubAck(reader),
      _packetTypeSubAck => _decodeSubAck(reader),
      _packetTypePingResp => const Mqtt5PingRespPacket(),
      _packetTypeDisconnect => _decodeDisconnect(reader),
      _ => throw new FormatException(
        'Unsupported MQTT packet type $packetType',
      ),
    };
  }

  Mqtt5ConnAckPacket _decodeConnAck(_ByteReader reader) {
    final int ackFlags = reader.readByte();
    final int reasonCode = reader.readByte();
    int? serverKeepAlive;

    if (reader.hasRemaining) {
      final int propsLength = reader.readVariableByteInt();
      final int propsEnd = reader.position + propsLength;
      if (propsEnd > reader.limit) {
        throw const FormatException('Malformed CONNACK properties');
      }
      while (reader.position < propsEnd) {
        final int propId = reader.readVariableByteInt();
        if (propId == _propServerKeepAlive) {
          serverKeepAlive = reader.readUint16();
        } else {
          _skipPropertyValue(propId, reader);
        }
      }
    }

    return new Mqtt5ConnAckPacket(
      sessionPresent: (ackFlags & 0x01) != 0,
      reasonCode: reasonCode,
      serverKeepAliveSeconds: serverKeepAlive,
    );
  }

  Mqtt5PublishPacket _decodePublish(int flags, _ByteReader reader) {
    final bool dup = (flags & 0x08) != 0;
    final int qos = (flags >> 1) & 0x03;
    final bool retain = (flags & 0x01) != 0;
    if (qos == 3) {
      throw const FormatException('Invalid MQTT PUBLISH QoS 3');
    }

    final String topic = reader.readUtf8String();
    final int? packetId = qos > 0 ? reader.readUint16() : null;
    final int propsLength = reader.readVariableByteInt();
    final int propsEnd = reader.position + propsLength;
    if (propsEnd > reader.limit) {
      throw const FormatException('Malformed PUBLISH properties');
    }

    Uint8List? correlationData;
    while (reader.position < propsEnd) {
      final int propId = reader.readVariableByteInt();
      if (propId == _propCorrelationData) {
        correlationData = reader.readBinaryData();
      } else {
        _skipPropertyValue(propId, reader);
      }
    }

    final Uint8List payload = reader.readRemainingBytes();

    return new Mqtt5PublishPacket(
      topic: topic,
      qos: qos,
      dup: dup,
      retain: retain,
      packetId: packetId,
      correlationData: correlationData,
      payload: payload,
    );
  }

  Mqtt5PubAckPacket _decodePubAck(_ByteReader reader) {
    final int packetId = reader.readUint16();
    final int reasonCode = reader.hasRemaining
        ? reader.readByte()
        : reasonSuccess;
    if (reader.hasRemaining) {
      final int propsLength = reader.readVariableByteInt();
      reader.skip(propsLength);
    }

    return new Mqtt5PubAckPacket(packetId: packetId, reasonCode: reasonCode);
  }

  Mqtt5SubAckPacket _decodeSubAck(_ByteReader reader) {
    final int packetId = reader.readUint16();
    final int propsLength = reader.readVariableByteInt();
    reader.skip(propsLength);

    final List<int> reasonCodes = <int>[];
    while (reader.hasRemaining) {
      reasonCodes.add(reader.readByte());
    }

    return new Mqtt5SubAckPacket(packetId: packetId, reasonCodes: reasonCodes);
  }

  Mqtt5DisconnectPacket _decodeDisconnect(_ByteReader reader) {
    final int reasonCode = reader.hasRemaining
        ? reader.readByte()
        : reasonSuccess;
    if (reader.hasRemaining) {
      final int propsLength = reader.readVariableByteInt();
      reader.skip(propsLength);
    }

    return new Mqtt5DisconnectPacket(reasonCode: reasonCode);
  }

  void _skipPropertyValue(int propId, _ByteReader reader) {
    switch (propId) {
      case 0x01 || 0x17 || 0x19 || 0x24 || 0x25 || 0x28 || 0x29 || 0x2A:
        reader.skip(1);
      case 0x13 || 0x21 || 0x22 || 0x23:
        reader.skip(2);
      case 0x02 || 0x11 || 0x18 || 0x27:
        reader.skip(4);
      case 0x0B:
        reader.readVariableByteInt();
      case 0x03 || 0x08 || 0x09 || 0x12 || 0x15 || 0x16 || 0x1A || 0x1C || 0x1F:
        reader.readBinaryData();
      case 0x26:
        reader.readBinaryData();
        reader.readBinaryData();
      default:
        throw new FormatException('Unknown MQTT 5 property identifier $propId');
    }
  }

  Uint8List _framePacket(int headerByte, Uint8List body) {
    final BytesBuilder out = new BytesBuilder(copy: false)
      ..addByte(headerByte & 0xFF);
    _writeVariableByteInt(out, body.length);
    out.add(body);

    return out.takeBytes();
  }

  void _writeUint16(BytesBuilder out, int value) {
    out
      ..addByte((value >> 8) & 0xFF)
      ..addByte(value & 0xFF);
  }

  void _writeUtf8String(BytesBuilder out, String value) {
    _writeBinaryData(out, Uint8List.fromList(utf8.encode(value)));
  }

  void _writeBinaryData(BytesBuilder out, Uint8List bytes) {
    _writeUint16(out, bytes.length);
    out.add(bytes);
  }

  void _writeVariableByteInt(BytesBuilder out, int rawValue) {
    int remaining = rawValue;
    do {
      int encodedByte = remaining % 128;
      remaining ~/= 128;
      if (remaining > 0) {
        encodedByte |= 0x80;
      }
      out.addByte(encodedByte);
    } while (remaining > 0);
  }
}

class _ByteReader {
  _ByteReader(this._bytes);

  final Uint8List _bytes;
  int _position = 0;

  int get position => _position;
  int get limit => _bytes.length;
  bool get hasRemaining => _position < limit;

  int readByte() {
    if (_position >= limit) {
      throw const FormatException('Truncated MQTT packet');
    }

    return _bytes[_position++] & 0xFF;
  }

  int readUint16() {
    final int high = readByte();
    final int low = readByte();

    return (high << 8) | low;
  }

  int readVariableByteInt() {
    int multiplier = 1;
    int value = 0;
    int count = 0;

    while (count < 4) {
      final int encodedByte = readByte();
      value += (encodedByte & 0x7F) * multiplier;
      if ((encodedByte & 0x80) == 0) {
        return value;
      }
      multiplier *= 128;
      count += 1;
    }

    throw const FormatException(
      'Malformed MQTT variable byte integer in packet body',
    );
  }

  Uint8List readBinaryData() {
    final int length = readUint16();
    if (_position + length > limit) {
      throw const FormatException('Truncated MQTT binary data');
    }

    final Uint8List slice = Uint8List.fromList(
      Uint8List.sublistView(_bytes, _position, _position + length),
    );
    _position += length;

    return slice;
  }

  String readUtf8String() => utf8.decode(readBinaryData());

  void skip(int count) {
    if (count < 0 || _position + count > limit) {
      throw const FormatException('Malformed MQTT skip length');
    }
    _position += count;
  }

  Uint8List readRemainingBytes() {
    final Uint8List slice = Uint8List.fromList(
      Uint8List.sublistView(_bytes, _position, limit),
    );
    _position = limit;

    return slice;
  }
}
