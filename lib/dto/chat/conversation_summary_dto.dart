import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kinetix_courier/dto/chat/proto_int64_parser.dart';

part '../../generated/dto/chat/conversation_summary_dto.freezed.dart';
part '../../generated/dto/chat/conversation_summary_dto.g.dart';

@freezed
abstract class ConversationSummaryDto with _$ConversationSummaryDto {
  const factory ConversationSummaryDto({
    required String id,
    required String counterpart,
    String? orderNumber,
    @JsonKey(fromJson: parseProtoInt64) int? startedAtMs,
    @JsonKey(fromJson: parseProtoInt64) int? unreadCount,
    String? lastReadMessageId,
    @Default(false) bool counterpartOnline,
  }) = _ConversationSummaryDto;

  factory ConversationSummaryDto.fromJson(Map<String, dynamic> json) =>
      _$ConversationSummaryDtoFromJson(json);
}
