import 'dart:io' show HttpStatus;

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/dto/wallet/driver_wallet_response.dart';
import 'package:kinetix_courier/models/auth/driver_session.dart';
import 'package:kinetix_courier/models/wallet/driver_wallet.dart';
import 'package:kinetix_courier/repositories/wallet/wallet_repository.dart';
import 'package:kinetix_courier/services/auth/answer_parser.dart';
import 'package:kinetix_courier/services/auth/session_renewer.dart';
import 'package:kinetix_courier/services/auth/token_store.dart';
import 'package:kinetix_courier/services/wallet/wallet_api.dart';

@LazySingleton(as: WalletRepository)
class WalletRepositoryImpl implements WalletRepository {
  WalletRepositoryImpl(this._api, this._store, this._renewer);

  final WalletApi _api;
  final TokenStore _store;
  final SessionRenewer _renewer;

  @override
  Future<Result<DriverWallet>> balance() async {
    final DriverSession? stored = await _store.read();
    if (stored == null) {
      return const Err<DriverWallet>(AuthFailure());
    }

    final Result<DriverWallet> first = await _fetch(stored.token);
    if (first case Err<DriverWallet>(failure: AuthFailure())) {
      return switch (await _renewer.renew()) {
        Ok<DriverSession>(:final DriverSession value) => await _fetch(
          value.token,
        ),
        Err<DriverSession>(:final Failure failure) => new Err<DriverWallet>(
          failure,
        ),
      };
    }

    return first;
  }

  Future<Result<DriverWallet>> _fetch(String accessToken) async {
    final Object? raw;

    try {
      raw = await _api.driverBalance('Bearer $accessToken');
    } on DioException catch (e) {
      return switch (e.response?.statusCode) {
        null => const Err<DriverWallet>(NetworkFailure()),
        HttpStatus.unauthorized => const Err<DriverWallet>(AuthFailure()),
        HttpStatus.forbidden => const Err<DriverWallet>(RefusedFailure()),
        _ => const Err<DriverWallet>(
          ServiceUnavailableFailure(reason: ServiceUnavailableReason.wallet),
        ),
      };
    } on Object {
      return const Err<DriverWallet>(NetworkFailure());
    }

    final DriverWalletResponse? parsed = AnswerParser.parse(
      raw,
      DriverWalletResponse.fromJson,
      from: 'payment',
    );

    if (parsed == null || parsed.ownerType.trim().toUpperCase() != 'DRIVER') {
      return const Err<DriverWallet>(
        UnreadableAnswerFailure(source: UnreadableAnswerSource.wallet),
      );
    }

    return new Ok<DriverWallet>(parsed.toDomain());
  }
}
