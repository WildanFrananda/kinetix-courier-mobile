import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/wallet/driver_wallet.dart';

abstract interface class WalletRepository {
  Future<Result<DriverWallet>> balance();
}
