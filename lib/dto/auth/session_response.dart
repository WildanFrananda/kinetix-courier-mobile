import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kinetix_courier/dto/auth/authenticated_account.dart';

part '../../generated/dto/auth/session_response.freezed.dart';
part '../../generated/dto/auth/session_response.g.dart';

@freezed
abstract class SessionResponse with _$SessionResponse {
  const factory SessionResponse({
    required String accessToken,
    required String refreshToken,
    required int expiresIn,
    required String tokenType,
    required AuthenticatedAccount user,
  }) = _SessionResponse;

  factory SessionResponse.fromJson(Map<String, dynamic> json) =>
      _$SessionResponseFromJson(json);
}
