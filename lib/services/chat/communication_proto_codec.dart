import 'dart:convert';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/models/chat/chat_command_status.dart';
import 'package:kinetix_courier/models/chat/chat_mark_read_reply.dart';
import 'package:kinetix_courier/models/chat/chat_message.dart';
import 'package:kinetix_courier/models/chat/chat_read_state.dart';
import 'package:kinetix_courier/models/chat/chat_realtime_event.dart';
import 'package:kinetix_courier/models/chat/chat_send_message_reply.dart';

@lazySingleton
class CommunicationProtoCodec {
  const CommunicationProtoCodec();

  static const int _wireVarint = 0;
  static const int _wireLengthDelimited = 2;

  Uint8List encodeSendMessageCommand({
    required String clientMsgId,
    required String conversationId,
    required String body,
  }) {
    final BytesBuilder out = new BytesBuilder(copy: false);
    _writeStringField(out, 1, clientMsgId);
    _writeStringField(out, 2, conversationId);
    _writeStringField(out, 3, body);

    return out.takeBytes();
  }

  Uint8List encodeMarkReadCommand({
    required String clientReqId,
    required String conversationId,
    required String lastReadMessageId,
  }) {
    final BytesBuilder out = new BytesBuilder(copy: false);
    _writeStringField(out, 1, clientReqId);
    _writeStringField(out, 2, conversationId);
    _writeStringField(out, 3, lastReadMessageId);

    return out.takeBytes();
  }

  ChatMessage? decodeChatMessage(Uint8List bytes) {
    final _ProtoCursor cursor = new _ProtoCursor(bytes, 0, bytes.length);

    return _readChatMessage(cursor);
  }

  ChatRealtimeReceiptEvent? decodeReadReceiptEvent(Uint8List bytes) {
    final _ProtoCursor cursor = new _ProtoCursor(bytes, 0, bytes.length);
    ChatReadState? readState;
    int? readerUnreadCount;

    while (cursor.hasRemaining) {
      final int? tag = cursor.readVarint();
      if (tag == null) {
        return null;
      }

      final int fieldNumber = tag >>> 3;
      final int wireType = tag & 0x07;
      switch (fieldNumber) {
        case 1:
          if (wireType != _wireLengthDelimited) {
            return null;
          }
          final _ProtoCursor? sub = cursor.readSubCursor();
          if (sub == null) {
            return null;
          }
          readState = _readReadState(sub);
          if (readState == null) {
            return null;
          }
        case 2:
          if (wireType != _wireVarint) {
            return null;
          }
          readerUnreadCount = cursor.readVarint();
          if (readerUnreadCount == null) {
            return null;
          }
        default:
          if (!cursor.skipField(wireType)) {
            return null;
          }
      }
    }

    if (readState == null) {
      return null;
    }

    return new ChatRealtimeReceiptEvent(
      readState: readState,
      readerUnreadCount: readerUnreadCount,
    );
  }

  ChatRealtimeEvent? decodeCommandReply(Uint8List bytes) {
    final _ProtoCursor cursor = new _ProtoCursor(bytes, 0, bytes.length);
    String correlationId = '';
    ChatSendMessageReply? sendReply;
    ChatMarkReadReply? markReadReply;

    while (cursor.hasRemaining) {
      final int? tag = cursor.readVarint();
      if (tag == null) {
        return null;
      }

      final int fieldNumber = tag >>> 3;
      final int wireType = tag & 0x07;
      switch (fieldNumber) {
        case 1:
          if (wireType != _wireLengthDelimited) {
            return null;
          }
          final String? value = cursor.readString();
          if (value == null) {
            return null;
          }
          correlationId = value;
        case 2:
          if (wireType != _wireLengthDelimited) {
            return null;
          }
          final _ProtoCursor? sub = cursor.readSubCursor();
          if (sub == null) {
            return null;
          }
          sendReply = _readSendMessageReply(sub);
          if (sendReply == null) {
            return null;
          }
          markReadReply = null;
        case 3:
          if (wireType != _wireLengthDelimited) {
            return null;
          }
          final _ProtoCursor? sub = cursor.readSubCursor();
          if (sub == null) {
            return null;
          }
          markReadReply = _readMarkReadReply(sub);
          if (markReadReply == null) {
            return null;
          }
          sendReply = null;
        default:
          if (!cursor.skipField(wireType)) {
            return null;
          }
      }
    }

    if (sendReply != null) {
      return new ChatRealtimeSendReplyEvent(
        sendReply.copyWith(correlationId: correlationId),
      );
    }

    if (markReadReply != null) {
      return new ChatRealtimeMarkReadReplyEvent(
        markReadReply.copyWith(correlationId: correlationId),
      );
    }

    return null;
  }

  ChatMessage? _readChatMessage(_ProtoCursor cursor) {
    String id = '';
    String conversationId = '';
    String sender = '';
    String body = '';
    int sentAtMs = 0;
    String clientMsgId = '';

    while (cursor.hasRemaining) {
      final int? tag = cursor.readVarint();
      if (tag == null) {
        return null;
      }

      final int fieldNumber = tag >>> 3;
      final int wireType = tag & 0x07;
      switch (fieldNumber) {
        case 1:
          if (wireType != _wireLengthDelimited) {
            return null;
          }
          final String? value = cursor.readString();
          if (value == null) {
            return null;
          }
          id = value;
        case 2:
          if (wireType != _wireLengthDelimited) {
            return null;
          }
          final String? value = cursor.readString();
          if (value == null) {
            return null;
          }
          conversationId = value;
        case 3:
          if (wireType != _wireLengthDelimited) {
            return null;
          }
          final String? value = cursor.readString();
          if (value == null) {
            return null;
          }
          sender = value;
        case 4:
          if (wireType != _wireLengthDelimited) {
            return null;
          }
          final String? value = cursor.readString();
          if (value == null) {
            return null;
          }
          body = value;
        case 5:
          if (wireType != _wireVarint) {
            return null;
          }
          final int? value = cursor.readVarint();
          if (value == null) {
            return null;
          }
          sentAtMs = value;
        case 6:
          if (wireType != _wireLengthDelimited) {
            return null;
          }
          final String? value = cursor.readString();
          if (value == null) {
            return null;
          }
          clientMsgId = value;
        default:
          if (!cursor.skipField(wireType)) {
            return null;
          }
      }
    }

    if (id.trim().isEmpty ||
        conversationId.trim().isEmpty ||
        sender.trim().isEmpty) {
      return null;
    }

    return new ChatMessage(
      id: id,
      conversationId: conversationId,
      sender: sender,
      body: body,
      sentAtEpochMillis: sentAtMs,
      clientMsgId: clientMsgId,
    );
  }

  ChatReadState? _readReadState(_ProtoCursor cursor) {
    String conversationId = '';
    String reader = '';
    String lastReadMessageId = '';
    int updatedAtMs = 0;

    while (cursor.hasRemaining) {
      final int? tag = cursor.readVarint();
      if (tag == null) {
        return null;
      }

      final int fieldNumber = tag >>> 3;
      final int wireType = tag & 0x07;
      switch (fieldNumber) {
        case 1:
          if (wireType != _wireLengthDelimited) {
            return null;
          }
          final String? value = cursor.readString();
          if (value == null) {
            return null;
          }
          conversationId = value;
        case 2:
          if (wireType != _wireLengthDelimited) {
            return null;
          }
          final String? value = cursor.readString();
          if (value == null) {
            return null;
          }
          reader = value;
        case 3:
          if (wireType != _wireLengthDelimited) {
            return null;
          }
          final String? value = cursor.readString();
          if (value == null) {
            return null;
          }
          lastReadMessageId = value;
        case 4:
          if (wireType != _wireVarint) {
            return null;
          }
          final int? value = cursor.readVarint();
          if (value == null) {
            return null;
          }
          updatedAtMs = value;
        default:
          if (!cursor.skipField(wireType)) {
            return null;
          }
      }
    }

    if (conversationId.trim().isEmpty ||
        reader.trim().isEmpty ||
        lastReadMessageId.trim().isEmpty) {
      return null;
    }

    return new ChatReadState(
      conversationId: conversationId,
      reader: reader,
      lastReadMessageId: lastReadMessageId,
      updatedAtEpochMillis: updatedAtMs,
    );
  }

  ChatSendMessageReply? _readSendMessageReply(_ProtoCursor cursor) {
    ChatCommandStatus status = ChatCommandStatus.unspecified;
    ChatMessage? message;
    String error = '';
    bool duplicate = false;
    bool deliveredLive = false;

    while (cursor.hasRemaining) {
      final int? tag = cursor.readVarint();
      if (tag == null) {
        return null;
      }

      final int fieldNumber = tag >>> 3;
      final int wireType = tag & 0x07;
      switch (fieldNumber) {
        case 1:
          if (wireType != _wireVarint) {
            return null;
          }
          final int? rawStatus = cursor.readVarint();
          if (rawStatus == null) {
            return null;
          }
          status = _parseCommandStatus(rawStatus);
        case 2:
          if (wireType != _wireLengthDelimited) {
            return null;
          }
          final _ProtoCursor? sub = cursor.readSubCursor();
          if (sub == null) {
            return null;
          }
          message = _readChatMessage(sub);
          if (message == null) {
            return null;
          }
        case 3:
          if (wireType != _wireLengthDelimited) {
            return null;
          }
          final String? value = cursor.readString();
          if (value == null) {
            return null;
          }
          error = value;
        case 4:
          if (wireType != _wireVarint) {
            return null;
          }
          final int? value = cursor.readVarint();
          if (value == null) {
            return null;
          }
          duplicate = value != 0;
        case 5:
          if (wireType != _wireVarint) {
            return null;
          }
          final int? value = cursor.readVarint();
          if (value == null) {
            return null;
          }
          deliveredLive = value != 0;
        default:
          if (!cursor.skipField(wireType)) {
            return null;
          }
      }
    }

    return new ChatSendMessageReply(
      correlationId: '',
      status: status,
      message: message,
      errorCode: error.trim().isEmpty ? null : error.trim(),
      duplicate: duplicate,
      deliveredLive: deliveredLive,
    );
  }

  ChatMarkReadReply? _readMarkReadReply(_ProtoCursor cursor) {
    ChatCommandStatus status = ChatCommandStatus.unspecified;
    ChatReadState? readState;
    int unreadCount = 0;
    bool advanced = false;
    String error = '';

    while (cursor.hasRemaining) {
      final int? tag = cursor.readVarint();
      if (tag == null) {
        return null;
      }

      final int fieldNumber = tag >>> 3;
      final int wireType = tag & 0x07;
      switch (fieldNumber) {
        case 1:
          if (wireType != _wireVarint) {
            return null;
          }
          final int? rawStatus = cursor.readVarint();
          if (rawStatus == null) {
            return null;
          }
          status = _parseCommandStatus(rawStatus);
        case 2:
          if (wireType != _wireLengthDelimited) {
            return null;
          }
          final _ProtoCursor? sub = cursor.readSubCursor();
          if (sub == null) {
            return null;
          }
          readState = _readReadState(sub);
          if (readState == null) {
            return null;
          }
        case 3:
          if (wireType != _wireVarint) {
            return null;
          }
          final int? value = cursor.readVarint();
          if (value == null) {
            return null;
          }
          unreadCount = value;
        case 4:
          if (wireType != _wireVarint) {
            return null;
          }
          final int? value = cursor.readVarint();
          if (value == null) {
            return null;
          }
          advanced = value != 0;
        case 5:
          if (wireType != _wireLengthDelimited) {
            return null;
          }
          final String? value = cursor.readString();
          if (value == null) {
            return null;
          }
          error = value;
        default:
          if (!cursor.skipField(wireType)) {
            return null;
          }
      }
    }

    return new ChatMarkReadReply(
      correlationId: '',
      status: status,
      readState: readState,
      unreadCount: unreadCount,
      advanced: advanced,
      errorCode: error.trim().isEmpty ? null : error.trim(),
    );
  }

  ChatCommandStatus _parseCommandStatus(int rawValue) {
    return switch (rawValue) {
      1 => ChatCommandStatus.accepted,
      2 => ChatCommandStatus.refused,
      _ => ChatCommandStatus.unspecified,
    };
  }

  void _writeStringField(BytesBuilder out, int fieldNumber, String value) {
    if (value.isEmpty) {
      return;
    }

    final List<int> bytes = utf8.encode(value);
    _writeVarint(out, (fieldNumber << 3) | _wireLengthDelimited);
    _writeVarint(out, bytes.length);
    out.add(bytes);
  }

  void _writeVarint(BytesBuilder out, int rawValue) {
    int remaining = rawValue;
    while ((remaining & ~0x7F) != 0) {
      out.addByte((remaining & 0x7F) | 0x80);
      remaining = remaining >>> 7;
    }
    out.addByte(remaining & 0x7F);
  }
}

class _ProtoCursor {
  _ProtoCursor(this._bytes, this._pos, this._limit);

  final Uint8List _bytes;
  int _pos;
  final int _limit;

  bool get hasRemaining => _pos < _limit;

  int? readVarint() {
    int result = 0;
    int shift = 0;

    while (shift < 64) {
      if (_pos >= _limit) {
        return null;
      }

      final int byte = _bytes[_pos++] & 0xFF;
      result |= (byte & 0x7F) << shift;
      if ((byte & 0x80) == 0) {
        return result;
      }
      shift += 7;
    }

    return null;
  }

  String? readString() {
    final int? length = readVarint();
    if (length == null || length < 0 || length > _limit - _pos) {
      return null;
    }

    try {
      final String text = utf8.decode(
        Uint8List.sublistView(_bytes, _pos, _pos + length),
      );
      _pos += length;

      return text;
    } on FormatException {
      return null;
    }
  }

  _ProtoCursor? readSubCursor() {
    final int? length = readVarint();
    if (length == null || length < 0 || length > _limit - _pos) {
      return null;
    }

    final _ProtoCursor sub = new _ProtoCursor(_bytes, _pos, _pos + length);
    _pos += length;

    return sub;
  }

  bool skipField(int wireType) {
    switch (wireType) {
      case 0:
        return readVarint() != null;
      case 1:
        return _skipBytes(8);
      case 2:
        final int? length = readVarint();
        if (length == null || length < 0 || length > _limit - _pos) {
          return false;
        }
        _pos += length;

        return true;
      case 5:
        return _skipBytes(4);
      default:
        return false;
    }
  }

  bool _skipBytes(int count) {
    if (count < 0 || _pos + count > _limit) {
      return false;
    }
    _pos += count;

    return true;
  }
}
