import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kinetix_courier/dto/chat/conversation_summary_dto.dart';

part '../../generated/dto/chat/list_conversations_response_dto.freezed.dart';
part '../../generated/dto/chat/list_conversations_response_dto.g.dart';

@freezed
abstract class ListConversationsResponseDto
    with _$ListConversationsResponseDto {
  const factory ListConversationsResponseDto({
    @Default(<ConversationSummaryDto>[])
    List<ConversationSummaryDto> conversations,
  }) = _ListConversationsResponseDto;

  factory ListConversationsResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ListConversationsResponseDtoFromJson(json);
}
