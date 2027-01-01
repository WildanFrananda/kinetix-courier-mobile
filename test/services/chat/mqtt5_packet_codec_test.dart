import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/services/chat/mqtt5_decoded_batch.dart';
import 'package:kinetix_courier/services/chat/mqtt5_packet.dart';
import 'package:kinetix_courier/services/chat/mqtt5_packet_codec.dart';

void main() {
  const Mqtt5PacketCodec codec = Mqtt5PacketCodec();

  test(
    'encodes CONNECT with MQTT 5 protocol level, clean start, and creds',
    () {
      final Uint8List bytes = codec.encodeConnect(
        clientId: 'kinetix-courier-abc',
        username: 'courier-1',
        password: Uint8List.fromList(utf8.encode('jwt-secret')),
        keepAliveSeconds: 30,
      );

      expect(bytes[0], 0x10);
      expect(utf8.decode(bytes.sublist(4, 8)), 'MQTT');
      expect(bytes[8], 5);
      expect(bytes[9], 0xC2);
    },
  );

  test(
    'round-trips PUBLISH packet with QoS 1 and Correlation Data property',
    () {
      final Uint8List encoded = codec.encodePublish(
        topic: 'kinetix/communication/principals/c1/outbox',
        payload: Uint8List.fromList(<int>[1, 2, 3, 4]),
        packetId: 42,
        qos: 1,
        correlationData: Uint8List.fromList(utf8.encode('corr-123')),
      );

      final Mqtt5DecodedBatch decoded = codec.decodeBufferedPackets(encoded);
      expect(decoded.consumedBytes, encoded.length);
      expect(decoded.packets, hasLength(1));

      final Mqtt5PublishPacket packet =
          decoded.packets.single as Mqtt5PublishPacket;
      expect(packet.topic, 'kinetix/communication/principals/c1/outbox');
      expect(packet.qos, 1);
      expect(packet.packetId, 42);
      expect(utf8.decode(packet.correlationData!), 'corr-123');
      expect(packet.payload, <int>[1, 2, 3, 4]);
    },
  );

  test('decodes CONNACK with Server Keep Alive and SUBACK reason codes', () {
    final Uint8List connAck = Uint8List.fromList(<int>[
      0x20,
      0x06,
      0x01,
      0x00,
      0x03,
      0x13,
      0x00,
      0x3C,
    ]);
    final Uint8List subAck = Uint8List.fromList(<int>[
      0x90,
      0x06,
      0x00,
      0x07,
      0x00,
      0x01,
      0x01,
      0x01,
    ]);
    final Uint8List combined = Uint8List.fromList(<int>[...connAck, ...subAck]);

    final Mqtt5DecodedBatch batch = codec.decodeBufferedPackets(combined);
    expect(batch.consumedBytes, combined.length);
    expect(batch.packets, hasLength(2));

    final Mqtt5ConnAckPacket ack = batch.packets[0] as Mqtt5ConnAckPacket;
    expect(ack.sessionPresent, isTrue);
    expect(ack.reasonCode, Mqtt5PacketCodec.reasonSuccess);
    expect(ack.serverKeepAliveSeconds, 60);

    final Mqtt5SubAckPacket sub = batch.packets[1] as Mqtt5SubAckPacket;
    expect(sub.packetId, 7);
    expect(sub.reasonCodes, <int>[1, 1, 1]);
  });

  test(
    'handles partial byte-by-byte stream delivery across packet boundaries',
    () {
      final Uint8List pub = codec.encodePublish(
        topic: 't/a',
        payload: Uint8List.fromList(utf8.encode('hello world')),
        packetId: 9,
        qos: 1,
      );
      final Uint8List pingResp = Uint8List.fromList(<int>[0xD0, 0x00]);
      final Uint8List disconnect = codec.encodeDisconnect(
        reasonCode: Mqtt5PacketCodec.reasonNotAuthorized,
      );
      final Uint8List wire = Uint8List.fromList(<int>[
        ...pub,
        ...pingResp,
        ...disconnect,
      ]);

      final List<Mqtt5Packet> received = <Mqtt5Packet>[];
      Uint8List buffer = new Uint8List(0);
      for (int i = 0; i < wire.length; i++) {
        buffer = Uint8List.fromList(<int>[...buffer, wire[i]]);
        final Mqtt5DecodedBatch step = codec.decodeBufferedPackets(buffer);
        received.addAll(step.packets);
        buffer = Uint8List.fromList(buffer.sublist(step.consumedBytes));
      }

      expect(buffer, isEmpty);
      expect(received, hasLength(3));
      expect(received[0], isA<Mqtt5PublishPacket>());
      expect(received[1], isA<Mqtt5PingRespPacket>());
      expect(
        (received[2] as Mqtt5DisconnectPacket).reasonCode,
        Mqtt5PacketCodec.reasonNotAuthorized,
      );
    },
  );

  test('encodes SUBSCRIBE, PUBACK, PINGREQ, and DISCONNECT packets', () {
    expect(codec.encodePingReq(), <int>[0xC0, 0x00]);
    expect(codec.encodeDisconnect(), <int>[0xE0, 0x00]);

    final Uint8List pubAck = codec.encodePubAck(12);
    final Mqtt5DecodedBatch decoded = codec.decodeBufferedPackets(pubAck);
    final Mqtt5PubAckPacket ack = decoded.packets.single as Mqtt5PubAckPacket;
    expect(ack.packetId, 12);
    expect(ack.reasonCode, Mqtt5PacketCodec.reasonSuccess);

    final Uint8List sub = codec.encodeSubscribe(
      packetId: 5,
      topicFilters: const <String>['a/b', 'c/d'],
    );
    expect(sub[0], 0x82);
  });
}
