import 'dart:convert';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/logging/app_logger.dart';
import 'package:kinetix_courier/models/notification/push_token_state.dart';
import 'package:kinetix_courier/services/storage/hive_init.dart';

typedef PushBoxOpener = Future<Box<String>> Function();

@lazySingleton
class PushTokenStore {
  PushTokenStore() : _open = _openOnDevice;

  @visibleForTesting
  PushTokenStore.withOpener(this._open);

  static const String boxName = 'push_device_state';
  static const String _stateKey = 'state';

  final PushBoxOpener _open;
  Future<Box<String>>? _box;

  static Future<Box<String>> _openOnDevice() async {
    await HiveInit.ensureInitialized();

    return Hive.openBox<String>(boxName);
  }

  Future<PushTokenState> read() async {
    try {
      final Box<String> box = await _opened();
      final String? raw = box.get(_stateKey);
      if (raw == null || raw.isEmpty) {
        return const PushTokenState();
      }

      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return const PushTokenState();
      }

      return PushTokenState.fromJson(decoded);
    } on Object catch (e) {
      AppLogger.debug('push token state read fell back to empty: $e');

      return const PushTokenState();
    }
  }

  Future<void> write(PushTokenState state) async {
    try {
      final Box<String> box = await _opened();
      await box.put(_stateKey, jsonEncode(state.toJson()));
    } on Object catch (e) {
      AppLogger.debug('push token state save skipped: $e');
    }
  }

  @disposeMethod
  Future<void> dispose() async {
    final Future<Box<String>>? opening = _box;
    _box = null;

    if (opening == null) {
      return;
    }

    try {
      final Box<String> box = await opening;
      if (box.isOpen) {
        await box.close();
      }
    } on Object catch (e) {
      AppLogger.debug('push token box close skipped: $e');
    }
  }

  Future<Box<String>> _opened() async {
    final Future<Box<String>>? opening = _box;
    if (opening != null) {
      return opening;
    }

    final Future<Box<String>> fresh = _open();
    _box = fresh;

    try {
      return await fresh;
    } on Object {
      _box = null;
      rethrow;
    }
  }
}
