import 'package:freezed_annotation/freezed_annotation.dart';

part '../../generated/dto/auth/login_request.freezed.dart';
part '../../generated/dto/auth/login_request.g.dart';

@freezed
abstract class LoginRequest with _$LoginRequest {
  const factory LoginRequest({
    required String email,
    required String password,
  }) = _LoginRequest;

  factory LoginRequest.fromJson(Map<String, dynamic> json) =>
      _$LoginRequestFromJson(json);
}
