// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../models/wallet/driver_wallet.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DriverWallet _$DriverWalletFromJson(Map<String, dynamic> json) =>
    _DriverWallet(
      ownerPrincipalId: const CourierPrincipalIdConverter().fromJson(
        json['ownerPrincipalId'] as String,
      ),
      exists: json['exists'] as bool,
      availableMinor: (json['availableMinor'] as num).toInt(),
      pendingMinor: (json['pendingMinor'] as num).toInt(),
      currency: json['currency'] as String,
      id: (json['id'] as num?)?.toInt(),
    );

Map<String, dynamic> _$DriverWalletToJson(_DriverWallet instance) =>
    <String, dynamic>{
      'ownerPrincipalId': const CourierPrincipalIdConverter().toJson(
        instance.ownerPrincipalId,
      ),
      'exists': instance.exists,
      'availableMinor': instance.availableMinor,
      'pendingMinor': instance.pendingMinor,
      'currency': instance.currency,
      'id': instance.id,
    };
