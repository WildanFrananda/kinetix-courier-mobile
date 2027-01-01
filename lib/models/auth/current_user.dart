import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kinetix_courier/models/common/courier_principal_id_converter.dart';
import 'package:kinetix_courier/models/common/ids.dart';

part '../../generated/models/auth/current_user.freezed.dart';
part '../../generated/models/auth/current_user.g.dart';

@freezed
abstract class CurrentUser with _$CurrentUser {
  const factory CurrentUser({
    @CourierPrincipalIdConverter() required CourierPrincipalId principalId,
    required int userId,
    required String email,
    required String role,
    required bool isTwoFactorEnabled,
    DateTime? expiresAt,
  }) = _CurrentUser;

  factory CurrentUser.fromJson(Map<String, dynamic> json) =>
      _$CurrentUserFromJson(json);
}
