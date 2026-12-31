import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kinetix_courier/dto/chat/chat_message_dto.dart';

part '../../generated/dto/chat/list_messages_response_dto.freezed.dart';
part '../../generated/dto/chat/list_messages_response_dto.g.dart';

@freezed
abstract class ListMessagesResponseDto with _$ListMessagesResponseDto {
  const factory ListMessagesResponseDto({
    @Default(<ChatMessageDto>[]) List<ChatMessageDto> messages,
    String? nextBefore,
  }) = _ListMessagesResponseDto;

  factory ListMessagesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ListMessagesResponseDtoFromJson(json);
}
