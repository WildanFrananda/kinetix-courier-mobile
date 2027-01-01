// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../dto/wallet/driver_wallet_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DriverWalletResponse _$DriverWalletResponseFromJson(
  Map<String, dynamic> json,
) => _DriverWalletResponse(
  ownerPrincipalId: json['ownerPrincipalId'] as String,
  ownerType: json['ownerType'] as String,
  exists: json['exists'] as bool,
  availableBalance: const LedgerMinorConverter().fromJson(
    json['availableBalance'],
  ),
  heldOrPendingBalance: const LedgerMinorConverter().fromJson(
    json['heldOrPendingBalance'],
  ),
  currency: json['currency'] as String,
  id: (json['id'] as num?)?.toInt(),
);

Map<String, dynamic> _$DriverWalletResponseToJson(
  _DriverWalletResponse instance,
) => <String, dynamic>{
  'ownerPrincipalId': instance.ownerPrincipalId,
  'ownerType': instance.ownerType,
  'exists': instance.exists,
  'availableBalance': const LedgerMinorConverter().toJson(
    instance.availableBalance,
  ),
  'heldOrPendingBalance': const LedgerMinorConverter().toJson(
    instance.heldOrPendingBalance,
  ),
  'currency': instance.currency,
  'id': instance.id,
};
