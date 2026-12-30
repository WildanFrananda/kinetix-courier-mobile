import 'package:hive_flutter/hive_flutter.dart';

abstract final class HiveInit {
  static Future<void>? _initializing;

  static Future<void> ensureInitialized() {
    return _initializing ??= Hive.initFlutter().catchError((Object e) {
      _initializing = null;
      throw e;
    });
  }
}
