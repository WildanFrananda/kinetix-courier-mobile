import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/logging/app_logger.dart';
import 'package:kinetix_courier/models/order/delivery_proof_draft.dart';
import 'package:kinetix_courier/models/common/ids.dart';
import 'package:kinetix_courier/services/storage/hive_init.dart';

typedef ProofDraftBoxOpener = Future<Box<Map<dynamic, dynamic>>> Function();

@lazySingleton
class ProofDraftStore {
  ProofDraftStore() : _open = _openOnDevice;

  @visibleForTesting
  ProofDraftStore.withOpener(this._open);

  static const String boxName = 'delivery_proof_drafts';
  static const Duration maxAge = Duration(hours: 24);

  static const String _fPhotoUrl = 'photo_url';
  static const String _fSignature = 'signature';
  static const String _fSavedAt = 'saved_at';

  final ProofDraftBoxOpener _open;

  Future<Box<Map<dynamic, dynamic>>>? _box;

  static Future<Box<Map<dynamic, dynamic>>> _openOnDevice() async {
    await HiveInit.ensureInitialized();

    return Hive.openBox<Map<dynamic, dynamic>>(boxName);
  }

  Future<DeliveryProofDraft> read(
    CourierPrincipalId courier,
    OrderId order,
  ) async {
    final Box<Map<dynamic, dynamic>> box = await _opened();
    final String key = _keyOf(courier, order);
    final Map<dynamic, dynamic>? raw = box.get(key);

    if (raw == null) {
      return const DeliveryProofDraft();
    }

    final Object? savedAt = raw[_fSavedAt];
    final DateTime? at = savedAt is String ? DateTime.tryParse(savedAt) : null;

    if (at == null || clock.now().toUtc().difference(at) > maxAge) {
      await box.delete(key);

      return const DeliveryProofDraft();
    }

    final Object? photoUrl = raw[_fPhotoUrl];
    final Object? signature = raw[_fSignature];

    return new DeliveryProofDraft(
      photoUrl: photoUrl is String ? photoUrl : null,
      signature: signature is String ? signature : null,
    );
  }

  Future<void> keepPhoto(
    CourierPrincipalId courier,
    OrderId order,
    String photoUrl,
  ) {
    return _merge(courier, order, _fPhotoUrl, photoUrl);
  }

  Future<void> keepSignature(
    CourierPrincipalId courier,
    OrderId order,
    String signature,
  ) {
    return _merge(courier, order, _fSignature, signature);
  }

  Future<void> forget(CourierPrincipalId courier, OrderId order) async {
    final Box<Map<dynamic, dynamic>> box = await _opened();

    await box.delete(_keyOf(courier, order));
  }

  @disposeMethod
  Future<void> dispose() async {
    final Future<Box<Map<dynamic, dynamic>>>? opening = _box;
    _box = null;

    if (opening == null) {
      return;
    }

    try {
      final Box<Map<dynamic, dynamic>> box = await opening;
      if (box.isOpen) {
        await box.close();
      }
    } on Object catch (e) {
      AppLogger.debug('proof draft box close skipped: $e');
    }
  }

  Future<void> _merge(
    CourierPrincipalId courier,
    OrderId order,
    String field,
    String value,
  ) async {
    final Box<Map<dynamic, dynamic>> box = await _opened();
    final String key = _keyOf(courier, order);

    await box.put(key, <dynamic, dynamic>{
      ...?box.get(key),
      field: value,
      _fSavedAt: clock.now().toUtc().toIso8601String(),
    });
  }

  Future<Box<Map<dynamic, dynamic>>> _opened() async {
    final Future<Box<Map<dynamic, dynamic>>>? opening = _box;

    if (opening != null) {
      return opening;
    }

    final Future<Box<Map<dynamic, dynamic>>> fresh = _open();

    _box = fresh;

    try {
      return await fresh;
    } on Object {
      _box = null;
      rethrow;
    }
  }

  String _keyOf(CourierPrincipalId courier, OrderId order) {
    return '${courier.value}:${order.value}';
  }
}
