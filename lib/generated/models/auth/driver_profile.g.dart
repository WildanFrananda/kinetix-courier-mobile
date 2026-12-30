// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../../../models/auth/driver_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DriverProfile _$DriverProfileFromJson(Map<String, dynamic> json) =>
    _DriverProfile(
      courierPrincipalId: const CourierPrincipalIdConverter().fromJson(
        json['courier_principal_id'] as String,
      ),
      vehiclePlate: json['vehicle_plate'] as String,
      capacityKg: (json['capacity_kg'] as num).toInt(),
      status: json['status'] as String,
      active: json['active'] as bool,
    );

Map<String, dynamic> _$DriverProfileToJson(_DriverProfile instance) =>
    <String, dynamic>{
      'courier_principal_id': const CourierPrincipalIdConverter().toJson(
        instance.courierPrincipalId,
      ),
      'vehicle_plate': instance.vehiclePlate,
      'capacity_kg': instance.capacityKg,
      'status': instance.status,
      'active': instance.active,
    };
