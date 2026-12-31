import 'package:kinetix_courier/core/result/result.dart';
import 'package:kinetix_courier/models/chat/chat_mark_read_reply.dart';
import 'package:kinetix_courier/models/chat/chat_realtime_event.dart';
import 'package:kinetix_courier/models/chat/chat_send_message_reply.dart';
import 'package:kinetix_courier/models/chat/chat_stream_snapshot.dart';

abstract interface class ChatMqttClient {
  ChatStreamSnapshot get currentStatus;

  Stream<ChatStreamSnapshot> get statusStream;

  Stream<ChatRealtimeEvent> get events;

  Stream<ChatStreamSnapshot> acquireConnection();

  Future<Result<ChatSendMessageReply>> sendMessage({
    required String conversationId,
    required String body,
    required String clientMsgId,
  });

  Future<Result<ChatMarkReadReply>> markRead({
    required String conversationId,
    required String lastReadMessageId,
    required String clientReqId,
  });

  Future<void> disconnect();

  Future<void> dispose();
}
