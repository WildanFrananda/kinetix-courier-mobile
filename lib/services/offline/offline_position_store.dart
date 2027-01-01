import 'dart:collection';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/logging/app_logger.dart';
import 'package:kinetix_courier/models/common/ids.dart';
import 'package:kinetix_courier/models/tracking/telemetry_ping.dart';
import 'package:kinetix_courier/services/storage/hive_init.dart';

typedef PositionBoxOpener = Future<LazyBox<Map<dynamic, dynamic>>> Function();

@lazySingleton
class OfflinePositionStore {
  OfflinePositionStore() : _open = _openOnDevice, capacity = defaultCapacity;

  @visibleForTesting
  OfflinePositionStore.withOpener(
    this._open, {
    this.capacity = defaultCapacity,
  });

  static const String boxName = 'offline_positions';
  static const int defaultCapacity = 21600;
  static const int _keyDigits = 17;
  static const String _ownerSeparator = ':';

  static const String _fLatitude = 'latitude';
  static const String _fLongitude = 'longitude';
  static const String _fRecordedAt = 'recorded_at';
  static const String _fSpeedKmh = 'speed_kmh';
  static const String _fBearingDeg = 'bearing_deg';

  final PositionBoxOpener _open;
  final int capacity;

  final SplayTreeSet<String> _index = new SplayTreeSet<String>(_compareKeys);

  Future<LazyBox<Map<dynamic, dynamic>>>? _box;

  static Future<LazyBox<Map<dynamic, dynamic>>> _openOnDevice() async {
    await HiveInit.ensureInitialized();

    return Hive.openLazyBox<Map<dynamic, dynamic>>(boxName);
  }

  Future<int> count() async {
    final LazyBox<Map<dynamic, dynamic>> box = await _opened();

    return box.length;
  }

  Future<int> countForOwner(CourierPrincipalId owner) async {
    final LazyBox<Map<dynamic, dynamic>> box = await _opened();
    _syncIndex(box);

    final String prefix = '${owner.value}$_ownerSeparator';
    int total = 0;

    for (final String key in _index) {
      if (key.startsWith(prefix)) {
        total++;
      }
    }

    return total;
  }

  Future<void> add(CourierPrincipalId owner, TelemetryPing ping) async {
    final LazyBox<Map<dynamic, dynamic>> box = await _opened();
    final String key = _keyOf(owner, ping.recordedAt);

    await box.put(key, _encode(ping));
    _syncIndex(box);
    _index.add(key);

    final int excess = box.length - capacity;

    if (excess > 0) {
      final List<String> evicted = <String>[];

      for (int i = 0; i < excess && _index.isNotEmpty; i++) {
        final String oldestKey = _index.first;
        _index.remove(oldestKey);
        evicted.add(oldestKey);
      }

      if (evicted.isNotEmpty) {
        await box.deleteAll(evicted);
      }
    }
  }

  Future<List<TelemetryPing>> oldest(
    CourierPrincipalId owner,
    int limit,
  ) async {
    final LazyBox<Map<dynamic, dynamic>> box = await _opened();
    _syncIndex(box);

    final String prefix = '${owner.value}$_ownerSeparator';
    final List<TelemetryPing> pings = <TelemetryPing>[];
    final List<String> candidates = <String>[
      for (final String key in _index)
        if (key.startsWith(prefix)) key,
    ];

    for (final String key in candidates) {
      if (pings.length >= limit) {
        break;
      }

      final Map<dynamic, dynamic>? raw = await box.get(key);
      final TelemetryPing? ping = raw == null ? null : _decode(raw);

      if (ping == null) {
        await box.delete(key);
        _index.remove(key);
      } else {
        pings.add(ping);
      }
    }

    return pings;
  }

  Future<void> remove(
    CourierPrincipalId owner,
    Iterable<TelemetryPing> pings,
  ) async {
    final LazyBox<Map<dynamic, dynamic>> box = await _opened();
    final List<String> keys = <String>[
      for (final TelemetryPing ping in pings) _keyOf(owner, ping.recordedAt),
    ];

    await box.deleteAll(keys);
    _index.removeAll(keys);
  }

  Future<int> discardRecordedBefore(DateTime cutoff) async {
    final LazyBox<Map<dynamic, dynamic>> box = await _opened();
    _syncIndex(box);

    final String limit = _moment(cutoff);
    final List<String> stale = <String>[];

    while (_index.isNotEmpty &&
        (_momentOf(_index.first) ?? '').compareTo(limit) < 0) {
      final String key = _index.first;
      _index.remove(key);
      stale.add(key);
    }

    if (stale.isNotEmpty) {
      await box.deleteAll(stale);
    }

    return stale.length;
  }

  @disposeMethod
  Future<void> dispose() async {
    final Future<LazyBox<Map<dynamic, dynamic>>>? opening = _box;
    _box = null;
    _index.clear();

    if (opening == null) {
      return;
    }

    try {
      final LazyBox<Map<dynamic, dynamic>> box = await opening;
      if (box.isOpen) {
        await box.close();
      }
    } on Object catch (e) {
      AppLogger.debug('offline position box close skipped: $e');
    }
  }

  Future<LazyBox<Map<dynamic, dynamic>>> _opened() async {
    final Future<LazyBox<Map<dynamic, dynamic>>>? opening = _box;

    if (opening != null) {
      return opening;
    }

    final Future<LazyBox<Map<dynamic, dynamic>>> fresh = _open().then(
      _withoutOrphans,
    );

    _box = fresh;

    try {
      return await fresh;
    } on Object {
      _box = null;
      rethrow;
    }
  }

  Future<LazyBox<Map<dynamic, dynamic>>> _withoutOrphans(
    LazyBox<Map<dynamic, dynamic>> box,
  ) async {
    final List<dynamic> orphans = <dynamic>[
      for (final dynamic key in box.keys)
        if (key is! String || _momentOf(key) == null) key,
    ];

    if (orphans.isNotEmpty) {
      AppLogger.error(
        'dropped ${orphans.length} offline positions kept without a courier',
      );
      await box.deleteAll(orphans);
    }

    _index
      ..clear()
      ..addAll(box.keys.whereType<String>());

    return box;
  }

  void _syncIndex(LazyBox<Map<dynamic, dynamic>> box) {
    if (_index.length == box.length) {
      return;
    }

    _index
      ..clear()
      ..addAll(
        box.keys.whereType<String>().where(
          (String key) => _momentOf(key) != null,
        ),
      );
  }

  static int _compareKeys(String a, String b) {
    final int momentDiff = (_momentOf(a) ?? '').compareTo(_momentOf(b) ?? '');
    if (momentDiff != 0) {
      return momentDiff;
    }

    return a.compareTo(b);
  }

  String _keyOf(CourierPrincipalId owner, DateTime at) {
    return '${owner.value}$_ownerSeparator${_moment(at)}';
  }

  String _moment(DateTime at) {
    return at.toUtc().microsecondsSinceEpoch.toString().padLeft(
      _keyDigits,
      '0',
    );
  }

  static String? _momentOf(String key) {
    final int separator = key.indexOf(_ownerSeparator);

    if (separator <= 0) {
      return null;
    }

    final String owner = key.substring(0, separator);
    if (owner.isEmpty || owner.contains(_ownerSeparator)) {
      return null;
    }

    final String moment = key.substring(separator + 1);

    return moment.length == _keyDigits && int.tryParse(moment) != null
        ? moment
        : null;
  }

  Map<String, Object?> _encode(TelemetryPing ping) {
    return <String, Object?>{
      _fLatitude: ping.latitude,
      _fLongitude: ping.longitude,
      _fRecordedAt: ping.recordedAt.toUtc().toIso8601String(),
      _fSpeedKmh: ping.speedKmh,
      _fBearingDeg: ping.bearingDeg,
    };
  }

  TelemetryPing? _decode(Map<dynamic, dynamic> raw) {
    final Object? latitude = raw[_fLatitude];
    final Object? longitude = raw[_fLongitude];
    final Object? recordedAt = raw[_fRecordedAt];
    final Object? speedKmh = raw[_fSpeedKmh];
    final Object? bearingDeg = raw[_fBearingDeg];
    final DateTime? at = recordedAt is String
        ? DateTime.tryParse(recordedAt)
        : null;

    if (latitude is! num || longitude is! num || at == null) {
      return null;
    }

    return new TelemetryPing(
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
      recordedAt: at.toUtc(),
      speedKmh: speedKmh is num ? speedKmh.toDouble() : null,
      bearingDeg: bearingDeg is num ? bearingDeg.toDouble() : null,
    );
  }
}
