import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/models/chat/chat_command_status.dart';
import 'package:kinetix_courier/models/chat/chat_message.dart';
import 'package:kinetix_courier/models/chat/chat_realtime_event.dart';
import 'package:kinetix_courier/services/chat/communication_proto_codec.dart';

void _writeVarint(BytesBuilder out, int value) {
  int remaining = value;
  while ((remaining & ~0x7F) != 0) {
    out.addByte((remaining & 0x7F) | 0x80);
    remaining = remaining >>> 7;
  }
  out.addByte(remaining & 0x7F);
}

void _writeString(BytesBuilder out, int field, String value) {
  final List<int> bytes = utf8.encode(value);
  _writeVarint(out, (field << 3) | 2);
  _writeVarint(out, bytes.length);
  out.add(bytes);
}

void _writeVarintField(BytesBuilder out, int field, int value) {
  _writeVarint(out, field << 3);
  _writeVarint(out, value);
}

void _writeBytesField(BytesBuilder out, int field, Uint8List payload) {
  _writeVarint(out, (field << 3) | 2);
  _writeVarint(out, payload.length);
  out.add(payload);
}

Uint8List _chatMessageBytes({
  required String id,
  required String conversationId,
  required String sender,
  required String body,
  required int sentAtMs,
  String clientMsgId = '',
}) {
  final BytesBuilder out = new BytesBuilder(copy: false);
  _writeString(out, 1, id);
  _writeString(out, 2, conversationId);
  _writeString(out, 3, sender);
  _writeString(out, 4, body);
  _writeVarintField(out, 5, sentAtMs);
  if (clientMsgId.isNotEmpty) {
    _writeString(out, 6, clientMsgId);
  }

  return out.takeBytes();
}

void main() {
  const CommunicationProtoCodec codec = CommunicationProtoCodec();

  test(
    'encodes SendMessageCommand and MarkReadCommand with exact proto tags',
    () {
      final Uint8List sendBytes = codec.encodeSendMessageCommand(
        clientMsgId: 'c-1',
        conversationId: 'conv-1',
        body: 'Arrived at gate',
      );
      expect(sendBytes, isNotEmpty);
      expect(sendBytes[0], (1 << 3) | 2);

      final Uint8List readBytes = codec.encodeMarkReadCommand(
        clientReqId: 'r-1',
        conversationId: 'conv-1',
        lastReadMessageId: 'msg-9',
      );
      expect(readBytes, isNotEmpty);
      expect(readBytes[0], (1 << 3) | 2);
    },
  );

  test('decodes ChatMessage including UTF-8 text and int64 timestamp', () {
    final Uint8List bytes = _chatMessageBytes(
      id: 'msg-42',
      conversationId: 'conv-7',
      sender: 'merchant-1',
      body: 'Paket siap di loket 2',
      sentAtMs: 1735600123456,
      clientMsgId: 'client-42',
    );

    final ChatMessage? decoded = codec.decodeChatMessage(bytes);
    expect(decoded, isNotNull);
    expect(decoded!.id, 'msg-42');
    expect(decoded.conversationId, 'conv-7');
    expect(decoded.sender, 'merchant-1');
    expect(decoded.body, 'Paket siap di loket 2');
    expect(decoded.sentAtEpochMillis, 1735600123456);
    expect(decoded.clientMsgId, 'client-42');
  });

  test('decodes ReadReceiptEvent with reader unread count', () {
    final BytesBuilder state = new BytesBuilder(copy: false);
    _writeString(state, 1, 'conv-7');
    _writeString(state, 2, 'buyer-1');
    _writeString(state, 3, 'msg-42');
    _writeVarintField(state, 4, 1735600200000);

    final BytesBuilder event = new BytesBuilder(copy: false);
    _writeBytesField(event, 1, state.takeBytes());
    _writeVarintField(event, 2, 0);

    final ChatRealtimeReceiptEvent? decoded = codec.decodeReadReceiptEvent(
      event.takeBytes(),
    );
    expect(decoded, isNotNull);
    expect(decoded!.readState.conversationId, 'conv-7');
    expect(decoded.readState.reader, 'buyer-1');
    expect(decoded.readState.lastReadMessageId, 'msg-42');
    expect(decoded.readerUnreadCount, 0);
  });

  test('decodes CommandReply for SendMessageReply and MarkReadReply', () {
    final BytesBuilder sendReply = new BytesBuilder(copy: false);
    _writeVarintField(sendReply, 1, 1);
    _writeBytesField(
      sendReply,
      2,
      _chatMessageBytes(
        id: 'msg-99',
        conversationId: 'conv-7',
        sender: 'courier-1',
        body: 'Delivered',
        sentAtMs: 1735600300000,
        clientMsgId: 'c-99',
      ),
    );
    _writeVarintField(sendReply, 4, 0);
    _writeVarintField(sendReply, 5, 1);

    final BytesBuilder envelope = new BytesBuilder(copy: false);
    _writeString(envelope, 1, 'c-99');
    _writeBytesField(envelope, 2, sendReply.takeBytes());

    final ChatRealtimeEvent? decoded = codec.decodeCommandReply(
      envelope.takeBytes(),
    );
    expect(decoded, isA<ChatRealtimeSendReplyEvent>());
    final ChatRealtimeSendReplyEvent event =
        decoded! as ChatRealtimeSendReplyEvent;
    expect(event.reply.correlationId, 'c-99');
    expect(event.reply.status, ChatCommandStatus.accepted);
    expect(event.reply.deliveredLive, isTrue);
    expect(event.reply.message?.id, 'msg-99');

    final BytesBuilder markReply = new BytesBuilder(copy: false);
    _writeVarintField(markReply, 1, 2);
    _writeString(markReply, 5, 'conversation_not_found');
    final BytesBuilder markEnvelope = new BytesBuilder(copy: false);
    _writeString(markEnvelope, 1, 'r-99');
    _writeBytesField(markEnvelope, 3, markReply.takeBytes());

    final ChatRealtimeEvent? markDecoded = codec.decodeCommandReply(
      markEnvelope.takeBytes(),
    );
    expect(markDecoded, isA<ChatRealtimeMarkReadReplyEvent>());
    final ChatRealtimeMarkReadReplyEvent markEvent =
        markDecoded! as ChatRealtimeMarkReadReplyEvent;
    expect(markEvent.reply.status, ChatCommandStatus.refused);
    expect(markEvent.reply.errorCode, 'conversation_not_found');
  });
}
