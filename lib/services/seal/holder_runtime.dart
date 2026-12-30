import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:injectable/injectable.dart';
import 'package:kinetix_courier/core/config/app_config.dart';
import 'package:kinetix_courier/core/logging/app_logger.dart';
import 'package:kinetix_courier/services/seal/holder_answers.dart';
import 'package:kinetix_courier/services/seal/holder_runtime_exception.dart';
import 'package:webview_flutter/webview_flutter.dart';

@lazySingleton
class HolderRuntime {
  HolderRuntime();

  static const Duration _startTimeout = Duration(seconds: 90);
  static const Duration _answerTimeout = Duration(minutes: 5);
  static const String _bridgeName = 'SealHolderBridge';

  final HolderAnswers _answers = new HolderAnswers();
  WebViewController? _controller;

  WebViewController get controller => _controller ??= new WebViewController();

  late final Future<void> _configured = _configure();

  Uri? _loaded;
  String? _allowedHost;

  @visibleForTesting
  static bool shouldAllowUrl(String rawUrl, String? allowedHost) {
    if (rawUrl == 'about:blank') {
      return true;
    }

    final Uri? uri = Uri.tryParse(rawUrl);
    if (uri == null || uri.scheme.toLowerCase() != 'https') {
      return false;
    }

    final String host = uri.host.toLowerCase();
    final String? expected =
        allowedHost ?? Uri.tryParse(AppConfig.httpBase)?.host.toLowerCase();

    return expected != null && expected.isNotEmpty && host == expected;
  }

  Future<void> start(Uri entry) async {
    if (entry.scheme.toLowerCase() != 'https' || entry.host.isEmpty) {
      throw const HolderRuntimeException('the holder entry address is invalid');
    }

    if (_loaded == entry) {
      return _answers.ready;
    }

    _answers.restart();
    _allowedHost = entry.host.toLowerCase();
    _loaded = entry;
    await _configured;
    await controller.loadRequest(entry);

    try {
      await _answers.ready.timeout(_startTimeout);
    } on TimeoutException {
      _loaded = null;

      throw const HolderRuntimeException('the holder page did not start');
    }
  }

  Future<Map<String, String>> call(
    String method,
    List<String> arguments,
  ) async {
    final Completer<Map<String, String>> answer =
        new Completer<Map<String, String>>();
    final String id = _answers.expect(answer);
    final String argumentList = <String>[
      jsonEncode(id),
      ...arguments.map(jsonEncode),
    ].join(', ');

    await controller.runJavaScript('sealHolder.$method($argumentList)');

    try {
      return await answer.future.timeout(_answerTimeout);
    } on TimeoutException {
      _answers.forget(id);

      throw const HolderRuntimeException('the holder did not answer');
    }
  }

  @disposeMethod
  Future<void> dispose() async {
    _loaded = null;
    _allowedHost = null;
    _answers.cancelAll();

    final WebViewController? active = _controller;
    if (active == null) {
      return;
    }

    try {
      await active.removeJavaScriptChannel(_bridgeName);
      await active.setNavigationDelegate(new NavigationDelegate());
      await active.loadRequest(Uri.parse('about:blank'));
    } on Object catch (e) {
      AppLogger.debug('holder runtime teardown skipped: $e');
    }
  }

  Future<void> _configure() async {
    await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await controller.setNavigationDelegate(
      new NavigationDelegate(
        onNavigationRequest: (NavigationRequest request) {
          return shouldAllowUrl(request.url, _allowedHost)
              ? NavigationDecision.navigate
              : NavigationDecision.prevent;
        },
      ),
    );
    await controller.addJavaScriptChannel(
      _bridgeName,
      onMessageReceived: (JavaScriptMessage message) =>
          _answers.received(message.message),
    );
  }
}
