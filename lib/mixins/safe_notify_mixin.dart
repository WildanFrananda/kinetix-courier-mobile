import 'package:flutter/foundation.dart';

mixin SafeNotifyMixin on ChangeNotifier {
  bool _disposed = false;

  bool get isDisposed => _disposed;

  void safeNotifyListeners() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
