import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/services/chat/chat_input_validator.dart';

void main() {
  const ChatInputValidator validator = ChatInputValidator();

  test('trims surrounding ASCII whitespace and accepts valid UTF-8 text', () {
    final Result<String> res = validator.validateMessageBody(
      '  \t Sampai di lobi utara \n ',
    );

    expect(res, isA<Ok<String>>());
    expect((res as Ok<String>).value, 'Sampai di lobi utara');
  });

  test('rejects empty, oversized UTF-8, and control-character messages', () {
    final Result<String> empty = validator.validateMessageBody('   \n\t  ');
    expect(empty, isA<Err<String>>());
    expect(
      (empty as Err<String>).failure,
      const ValidationFailure(ValidationReason.chatMessageEmpty),
    );

    final Result<String> long = validator.validateMessageBody('a' * 4001);
    expect(long, isA<Err<String>>());
    expect(
      (long as Err<String>).failure,
      const ValidationFailure(ValidationReason.chatMessageTooLong),
    );

    final Result<String> ctrl = validator.validateMessageBody('hello\x00world');
    expect(ctrl, isA<Err<String>>());
    expect(
      (ctrl as Err<String>).failure,
      const ValidationFailure(ValidationReason.chatMessageInvalidChars),
    );

    final Result<String> multiline = validator.validateMessageBody(
      'line1\nline2\tok',
    );
    expect(multiline, isA<Ok<String>>());
    expect((multiline as Ok<String>).value, 'line1\nline2\tok');
  });

  test('validates and sanitizes MQTT client request IDs', () {
    expect(validator.validateClientRequestId('c-12345'), isTrue);
    expect(validator.validateClientRequestId('   '), isFalse);
    expect(validator.validateClientRequestId('a' * 65), isFalse);
    expect(validator.validateClientRequestId('bad\nid'), isFalse);
    expect(validator.sanitizeClientIdSegment('ab/+cd#12 '), 'abcd12');
  });
}
