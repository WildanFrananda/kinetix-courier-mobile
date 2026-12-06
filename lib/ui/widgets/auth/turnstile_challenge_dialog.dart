import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class TurnstileChallengeDialog extends StatefulWidget {
  const TurnstileChallengeDialog({
    required this.challengeUri,
    required this.onToken,
    required this.onCancel,
    required this.onError,
    super.key,
  });

  final Uri challengeUri;
  final ValueChanged<String> onToken;
  final VoidCallback onCancel;
  final VoidCallback onError;

  @override
  State<TurnstileChallengeDialog> createState() =>
      _TurnstileChallengeDialogState();
}

class _TurnstileChallengeDialogState extends State<TurnstileChallengeDialog> {
  static const String _bridgeName = 'TurnstileBridge';
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    unawaited(_configureWebView());
  }

  Future<void> _configureWebView() async {
    final String allowedHost = widget.challengeUri.host.toLowerCase();
    await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await _controller.addJavaScriptChannel(
      _bridgeName,
      onMessageReceived: (JavaScriptMessage message) {
        _handleBridgeMessage(message.message);
      },
    );
    await _controller.setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: (NavigationRequest request) {
          return _shouldAllowUrl(request.url, allowedHost)
              ? NavigationDecision.navigate
              : NavigationDecision.prevent;
        },
        onHttpError: (HttpResponseError error) {
          if ((error.response?.statusCode ?? 0) >= 400) {
            widget.onError();
          }
        },
        onWebResourceError: (WebResourceError error) {
          if (error.isForMainFrame ?? true) {
            widget.onError();
          }
        },
      ),
    );
    await _controller.loadRequest(widget.challengeUri);
  }

  void _handleBridgeMessage(String raw) {
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map<dynamic, dynamic>) {
        widget.onError();
        return;
      }

      final Object? eventType = decoded['type'];
      final Object? value = decoded['value'];
      if (eventType == 'token' && value is String) {
        final String trimmed = value.trim();
        if (trimmed.isEmpty) {
          widget.onError();
        } else {
          widget.onToken(trimmed);
        }
        return;
      }

      if (eventType == 'error') {
        widget.onError();
      }
    } on Object {
      widget.onError();
    }
  }

  static bool _shouldAllowUrl(String rawUrl, String allowedHost) {
    if (rawUrl == 'about:blank') {
      return true;
    }

    final Uri? uri = Uri.tryParse(rawUrl);
    if (uri == null || uri.scheme.toLowerCase() != 'https') {
      return false;
    }

    final String host = uri.host.toLowerCase();
    return host == 'challenges.cloudflare.com' ||
        host.endsWith('.cloudflare.com') ||
        (allowedHost.isNotEmpty && host == allowedHost);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        ModalBarrier(
          dismissible: true,
          color: Colors.black54,
          onDismiss: widget.onCancel,
        ),
        Center(
          child: AlertDialog(
            title: const Text('Security Verification'),
            content: SizedBox(
              width: 320,
              height: 150,
              child: WebViewWidget(controller: _controller),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: widget.onCancel,
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
