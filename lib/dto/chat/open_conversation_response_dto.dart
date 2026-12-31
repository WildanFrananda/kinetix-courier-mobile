import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kinetix_courier/dto/chat/conversation_summary_dto.dart';

part '../../generated/dto/chat/open_conversation_response_dto.freezed.dart';
part '../../generated/dto/chat/open_conversation_response_dto.g.dart';

@freezed
abstract class OpenConversationResponseDto with _$OpenConversationResponseDto {
  const factory OpenConversationResponseDto({
    required ConversationSummaryDto conversation,
  }) = _OpenConversationResponseDto;

  factory OpenConversationResponseDto.fromJson(Map<String, dynamic> json) =>
      _$OpenConversationResponseDtoFromJson(json);
}
