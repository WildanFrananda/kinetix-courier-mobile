import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kinetix_courier/models/common/ids.dart';
import 'package:kinetix_courier/models/common/ledger_minor_converter.dart';
import 'package:kinetix_courier/models/wallet/driver_wallet.dart';

part '../../generated/dto/wallet/driver_wallet_response.freezed.dart';
part '../../generated/dto/wallet/driver_wallet_response.g.dart';

@freezed
abstract class DriverWalletResponse with _$DriverWalletResponse {
  const factory DriverWalletResponse({
    required String ownerPrincipalId,
    required String ownerType,
    required bool exists,
    @LedgerMinorConverter() required int availableBalance,
    @LedgerMinorConverter() required int heldOrPendingBalance,
    required String currency,
    int? id,
  }) = _DriverWalletResponse;

  const DriverWalletResponse._();

  factory DriverWalletResponse.fromJson(Map<String, dynamic> json) =>
      _$DriverWalletResponseFromJson(json);

  DriverWallet toDomain() {
    return new DriverWallet(
      id: id,
      ownerPrincipalId: new CourierPrincipalId(ownerPrincipalId),
      exists: exists,
      availableMinor: availableBalance,
      pendingMinor: heldOrPendingBalance,
      currency: currency,
    );
  }
}
