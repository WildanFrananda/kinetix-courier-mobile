import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/auth/driver_session.dart';
import 'package:kinetix_courier/models/chat/chat_command_status.dart';
import 'package:kinetix_courier/models/chat/chat_connection_status.dart';
import 'package:kinetix_courier/models/chat/chat_realtime_event.dart';
import 'package:kinetix_courier/models/chat/chat_send_message_reply.dart';
import 'package:kinetix_courier/models/chat/chat_stream_snapshot.dart';
import 'package:kinetix_courier/models/common/ids.dart';
import 'package:kinetix_courier/services/auth/session_renewer.dart';
import 'package:kinetix_courier/services/auth/token_store.dart';
import 'package:kinetix_courier/services/chat/chat_input_validator.dart';
import 'package:kinetix_courier/services/chat/chat_mqtt_topics.dart';
import 'package:kinetix_courier/services/chat/communication_error_classifier.dart';
import 'package:kinetix_courier/services/chat/communication_proto_codec.dart';
import 'package:kinetix_courier/services/chat/default_chat_mqtt_client.dart';
import 'package:kinetix_courier/services/chat/jwt_expiry_extractor.dart';
import 'package:kinetix_courier/services/chat/mqtt5_connection_config.dart';
import 'package:kinetix_courier/services/chat/mqtt5_connection_handle.dart';
import 'package:kinetix_courier/services/chat/mqtt5_packet.dart';
import 'package:kinetix_courier/services/chat/mqtt5_packet_codec.dart';
import 'package:kinetix_courier/services/chat/mqtt5_transport.dart';
import 'package:kinetix_courier/services/chat/mqtt5_transport_listener.dart';
import 'package:mocktail/mocktail.dart';

class _MockTokenStore extends Mock implements TokenStore {}

class _MockRenewer extends Mock implements SessionRenewer {}

class _FakeHandle implements Mqtt5ConnectionHandle {
  final List<Uint8List> sent = <Uint8List>[];
  bool closed = false;

  @override
  Future<bool> send(Uint8List packetBytes) async {
    sent.add(packetBytes);

    return !closed;
  }

  @override
  Future<void> close({bool sendDisconnect = false}) async {
    closed = true;
  }
}

class _FakeTransport implements Mqtt5Transport {
  final List<Mqtt5ConnectionConfig> configs = <Mqtt5ConnectionConfig>[];
  final List<Mqtt5TransportListener> listeners = <Mqtt5TransportListener>[];
  final List<_FakeHandle> handles = <_FakeHandle>[];

  @override
  Mqtt5ConnectionHandle connect({
    required Mqtt5ConnectionConfig config,
    required Mqtt5TransportListener listener,
  }) {
    configs.add(config);
    listeners.add(listener);
    final _FakeHandle handle = new _FakeHandle();
    handles.add(handle);

    return handle;
  }
}

Uint8List _encodeAcceptedSendReply({
  required String correlationId,
  required String messageId,
  required String conversationId,
  required String sender,
  required String body,
}) {
  void writeVarint(BytesBuilder out, int value) {
    int remaining = value;
    while ((remaining & ~0x7F) != 0) {
      out.addByte((remaining & 0x7F) | 0x80);
      remaining = remaining >>> 7;
    }
    out.addByte(remaining & 0x7F);
  }

  void writeString(BytesBuilder out, int field, String value) {
    final List<int> bytes = utf8.encode(value);
    writeVarint(out, (field << 3) | 2);
    writeVarint(out, bytes.length);
    out.add(bytes);
  }

  void writeSub(BytesBuilder out, int field, Uint8List payload) {
    writeVarint(out, (field << 3) | 2);
    writeVarint(out, payload.length);
    out.add(payload);
  }

  final BytesBuilder msg = new BytesBuilder(copy: false);
  writeString(msg, 1, messageId);
  writeString(msg, 2, conversationId);
  writeString(msg, 3, sender);
  writeString(msg, 4, body);
  writeVarint(msg, 5 << 3);
  writeVarint(msg, 1735600500000);
  writeString(msg, 6, correlationId);

  final BytesBuilder reply = new BytesBuilder(copy: false);
  writeVarint(reply, 1 << 3);
  writeVarint(reply, 1);
  writeSub(reply, 2, msg.takeBytes());

  final BytesBuilder envelope = new BytesBuilder(copy: false);
  writeString(envelope, 1, correlationId);
  writeSub(envelope, 2, reply.takeBytes());

  return envelope.takeBytes();
}

void main() {
  late _FakeTransport transport;
  late _MockTokenStore tokenStore;
  late _MockRenewer renewer;
  late DefaultChatMqttClient sut;

  const DriverSession session = DriverSession(
    courierPrincipalId: CourierPrincipalId('courier-1'),
    token: 'access-token-1',
    refreshToken: 'refresh-1',
  );

  setUp(() {
    transport = new _FakeTransport();
    tokenStore = new _MockTokenStore();
    renewer = new _MockRenewer();
    when(() => tokenStore.read()).thenAnswer((_) async => session);
    when(() => tokenStore.accessExpired()).thenAnswer((_) async => false);

    sut = new DefaultChatMqttClient(
      transport,
      const Mqtt5PacketCodec(),
      const CommunicationProtoCodec(),
      const ChatInputValidator(),
      const CommunicationErrorClassifier(),
      const JwtExpiryExtractor(),
      tokenStore,
      renewer,
    );
  });

  tearDown(() async {
    await sut.dispose();
  });

  test(
    'connects, subscribes, sends QoS 1 message, and resolves reply',
    () async {
      final List<ChatStreamSnapshot> statuses = <ChatStreamSnapshot>[];
      final StreamSubscription<ChatStreamSnapshot> sub = sut
          .acquireConnection()
          .listen(statuses.add);

      await Future<void>.delayed(Duration.zero);
      expect(transport.configs, hasLength(1));
      final Uri expectedBroker = Uri.parse(AppConfig.mqttBase);
      expect(transport.configs.single.host, expectedBroker.host);
      expect(transport.configs.single.port, expectedBroker.port);
      expect(transport.configs.single.username, 'courier-1');

      transport.listeners.single.onPacketReceived(
        const Mqtt5ConnAckPacket(
          sessionPresent: false,
          reasonCode: Mqtt5PacketCodec.reasonSuccess,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(transport.handles.single.sent, hasLength(1));

      transport.listeners.single.onPacketReceived(
        const Mqtt5SubAckPacket(packetId: 1, reasonCodes: <int>[1, 1, 1]),
      );
      await Future<void>.delayed(Duration.zero);
      expect(sut.currentStatus.connectionStatus, ChatConnectionStatus.live);

      final Future<Result<ChatSendMessageReply>> sendFuture = sut.sendMessage(
        conversationId: 'conv-1',
        body: 'Arrived outside',
        clientMsgId: 'c-101',
      );
      await Future<void>.delayed(Duration.zero);
      expect(transport.handles.single.sent, hasLength(2));

      transport.listeners.single.onPacketReceived(
        new Mqtt5PublishPacket(
          topic: ChatMqttTopics.replies('courier-1'),
          qos: 1,
          dup: false,
          retain: false,
          packetId: 88,
          correlationData: Uint8List.fromList(utf8.encode('c-101')),
          payload: _encodeAcceptedSendReply(
            correlationId: 'c-101',
            messageId: 'msg-500',
            conversationId: 'conv-1',
            sender: 'courier-1',
            body: 'Arrived outside',
          ),
        ),
      );

      final Result<ChatSendMessageReply> result = await sendFuture;
      expect(result, isA<Ok<ChatSendMessageReply>>());
      final ChatSendMessageReply reply =
          (result as Ok<ChatSendMessageReply>).value;
      expect(reply.status, ChatCommandStatus.accepted);
      expect(reply.message?.id, 'msg-500');

      await sub.cancel();
      await Future<void>.delayed(Duration.zero);
      expect(transport.handles.single.closed, isTrue);
    },
  );

  test('renews JWT once when CONNACK refuses auth with 0x86', () async {
    const DriverSession renewed = DriverSession(
      courierPrincipalId: CourierPrincipalId('courier-1'),
      token: 'access-token-2',
      refreshToken: 'refresh-2',
    );
    when(
      () => renewer.renew(),
    ).thenAnswer((_) async => const Ok<DriverSession>(renewed));

    final StreamSubscription<ChatStreamSnapshot> sub = sut
        .acquireConnection()
        .listen((_) {});
    await Future<void>.delayed(Duration.zero);

    transport.listeners.first.onPacketReceived(
      const Mqtt5ConnAckPacket(
        sessionPresent: false,
        reasonCode: Mqtt5PacketCodec.reasonBadUsernameOrPassword,
      ),
    );
    await Future<void>.delayed(Duration.zero);

    verify(() => renewer.renew()).called(1);
    expect(transport.configs, hasLength(2));
    expect(utf8.decode(transport.configs.last.password), 'access-token-2');

    await sub.cancel();
  });

  test('emits incoming ChatMessage events and ACKs QoS 1 publish', () async {
    final List<ChatRealtimeEvent> events = <ChatRealtimeEvent>[];
    final StreamSubscription<ChatRealtimeEvent> evSub = sut.events.listen(
      events.add,
    );
    final StreamSubscription<ChatStreamSnapshot> connSub = sut
        .acquireConnection()
        .listen((_) {});
    await Future<void>.delayed(Duration.zero);

    transport.listeners.single.onPacketReceived(
      const Mqtt5ConnAckPacket(
        sessionPresent: false,
        reasonCode: Mqtt5PacketCodec.reasonSuccess,
      ),
    );
    await Future<void>.delayed(Duration.zero);
    transport.listeners.single.onPacketReceived(
      const Mqtt5SubAckPacket(packetId: 1, reasonCodes: <int>[1, 1, 1]),
    );
    await Future<void>.delayed(Duration.zero);

    final BytesBuilder msg = new BytesBuilder(copy: false);
    void writeStr(int field, String val) {
      final List<int> b = utf8.encode(val);
      msg
        ..addByte((field << 3) | 2)
        ..addByte(b.length)
        ..add(b);
    }

    writeStr(1, 'msg-77');
    writeStr(2, 'conv-1');
    writeStr(3, 'buyer-9');
    writeStr(4, 'Gate is open');

    transport.listeners.single.onPacketReceived(
      new Mqtt5PublishPacket(
        topic: ChatMqttTopics.messages('courier-1'),
        qos: 1,
        dup: false,
        retain: false,
        packetId: 77,
        payload: msg.takeBytes(),
      ),
    );
    await Future<void>.delayed(Duration.zero);

    expect(events, hasLength(1));
    final ChatRealtimeMessageEvent received =
        events.single as ChatRealtimeMessageEvent;
    expect(received.message.id, 'msg-77');
    expect(received.message.body, 'Gate is open');
    expect(transport.handles.single.sent, hasLength(2));

    await evSub.cancel();
    await connSub.cancel();
  });
}
