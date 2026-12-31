import 'package:freezed_annotation/freezed_annotation.dart';

part '../../generated/dto/chat/open_conversation_request_dto.freezed.dart';
part '../../generated/dto/chat/open_conversation_request_dto.g.dart';

@freezed
abstract class OpenConversationRequestDto with _$OpenConversationRequestDto {
  const factory OpenConversationRequestDto({
    required String counterpart,
    @JsonKey(includeIfNull: false) String? orderNumber,
  }) = _OpenConversationRequestDto;

  factory OpenConversationRequestDto.fromJson(Map<String, dynamic> json) =>
      _$OpenConversationRequestDtoFromJson(json);
}
