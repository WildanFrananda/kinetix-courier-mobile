import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kinetix_courier/models/common/courier_principal_id_converter.dart';
import 'package:kinetix_courier/models/common/ids.dart';

part '../../generated/models/wallet/driver_wallet.freezed.dart';
part '../../generated/models/wallet/driver_wallet.g.dart';

@freezed
abstract class DriverWallet with _$DriverWallet {
  const factory DriverWallet({
    @CourierPrincipalIdConverter() required CourierPrincipalId ownerPrincipalId,
    required bool exists,
    required int availableMinor,
    required int pendingMinor,
    required String currency,
    int? id,
  }) = _DriverWallet;

  factory DriverWallet.fromJson(Map<String, dynamic> json) =>
      _$DriverWalletFromJson(json);
}
