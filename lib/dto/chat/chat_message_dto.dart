import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kinetix_courier/dto/chat/proto_int64_parser.dart';

part '../../generated/dto/chat/chat_message_dto.freezed.dart';
part '../../generated/dto/chat/chat_message_dto.g.dart';

@freezed
abstract class ChatMessageDto with _$ChatMessageDto {
  const factory ChatMessageDto({
    required String id,
    required String conversationId,
    required String sender,
    required String body,
    @JsonKey(fromJson: ProtoInt64Parser.parse) int? sentAtMs,
    @Default('') String clientMsgId,
  }) = _ChatMessageDto;

  factory ChatMessageDto.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageDtoFromJson(json);
}
