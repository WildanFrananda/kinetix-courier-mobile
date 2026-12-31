import 'dart:convert';

import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/core.dart';

@lazySingleton
class ChatInputValidator {
  const ChatInputValidator();

  static const int maxMessageBodyBytes = 4000;
  static const int maxClientIdLength = 64;
  static const int maxOutboxPayloadBytes = 16384;
  static const int maxReadPayloadBytes = 512;

  Result<String> validateMessageBody(String rawBody) {
    final String trimmed = _trimCommunicationWhitespace(rawBody);
    if (trimmed.isEmpty) {
      return const Err<String>(
        ValidationFailure(ValidationReason.chatMessageEmpty),
      );
    }

    final List<int> utf8Bytes = utf8.encode(trimmed);
    if (utf8Bytes.length > maxMessageBodyBytes) {
      return const Err<String>(
        ValidationFailure(ValidationReason.chatMessageTooLong),
      );
    }

    if (!_isPrintableWithLayout(utf8Bytes)) {
      return const Err<String>(
        ValidationFailure(ValidationReason.chatMessageInvalidChars),
      );
    }

    return new Ok<String>(trimmed);
  }

  bool validateClientRequestId(String rawId) {
    final String trimmed = _trimCommunicationWhitespace(rawId);
    if (trimmed.isEmpty) {
      return false;
    }

    final List<int> bytes = utf8.encode(trimmed);
    if (bytes.length > maxClientIdLength) {
      return false;
    }

    for (final int byte in bytes) {
      final int unsigned = byte & 0xFF;
      if (unsigned < 0x20 || unsigned == 0x7F) {
        return false;
      }
    }

    return true;
  }

  String sanitizeClientIdSegment(String rawSegment) {
    final StringBuffer buffer = new StringBuffer();
    for (int i = 0; i < rawSegment.length; i++) {
      final int code = rawSegment.codeUnitAt(i);
      final bool allowed =
          code >= 0x21 &&
          code <= 0x7E &&
          code != 0x2F &&
          code != 0x2B &&
          code != 0x23;
      if (allowed) {
        buffer.writeCharCode(code);
      }
    }

    return buffer.toString();
  }

  String _trimCommunicationWhitespace(String raw) {
    int start = 0;
    int end = raw.length;
    while (start < end && _isCommunicationWhitespace(raw.codeUnitAt(start))) {
      start += 1;
    }
    while (end > start && _isCommunicationWhitespace(raw.codeUnitAt(end - 1))) {
      end -= 1;
    }

    return raw.substring(start, end);
  }

  bool _isCommunicationWhitespace(int codeUnit) {
    return codeUnit == 0x20 ||
        codeUnit == 0x09 ||
        codeUnit == 0x0A ||
        codeUnit == 0x0D ||
        codeUnit == 0x0B ||
        codeUnit == 0x0C;
  }

  bool _isPrintableWithLayout(List<int> bytes) {
    for (final int byte in bytes) {
      final int unsigned = byte & 0xFF;
      final bool allowed =
          unsigned == 0x09 ||
          unsigned == 0x0A ||
          (unsigned >= 0x20 && unsigned != 0x7F);
      if (!allowed) {
        return false;
      }
    }

    return true;
  }
}
