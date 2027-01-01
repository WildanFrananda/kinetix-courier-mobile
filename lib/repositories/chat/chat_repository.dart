import 'package:kinetix_courier/core/result/result.dart';
import 'package:kinetix_courier/models/chat/chat_conversation.dart';
import 'package:kinetix_courier/models/chat/chat_mark_read_reply.dart';
import 'package:kinetix_courier/models/chat/chat_message_page.dart';
import 'package:kinetix_courier/models/chat/chat_realtime_event.dart';
import 'package:kinetix_courier/models/chat/chat_send_message_reply.dart';
import 'package:kinetix_courier/models/chat/chat_stream_snapshot.dart';

abstract interface class ChatRepository {
  ChatStreamSnapshot get currentConnectionStatus;

  Stream<ChatStreamSnapshot> get connectionStatus;

  Stream<ChatRealtimeEvent> get realtimeEvents;

  Stream<ChatStreamSnapshot> acquireRealtimeConnection();

  Future<String?> currentPrincipalId();

  Future<Result<ChatConversation>> openConversation({
    required String counterpartPrincipalId,
    String? orderNumber,
  });

  Future<Result<List<ChatConversation>>> listConversations({int limit = 50});

  Future<Result<ChatMessagePage>> listMessages({
    required String conversationId,
    String? before,
    int limit = 50,
  });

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

  Future<void> disconnectRealtime();
}
