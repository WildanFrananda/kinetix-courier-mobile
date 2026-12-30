import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/core/auth/turnstile_message_parser.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_linear_loader.dart';
import 'package:webview_flutter/webview_flutter.dart';

sealed class TurnstileDialogResult {
  const TurnstileDialogResult();
}

class TurnstileDialogToken extends TurnstileDialogResult {
  const TurnstileDialogToken(this.token);

  final String token;
}

class TurnstileDialogCancelled extends TurnstileDialogResult {
  const TurnstileDialogCancelled();
}

class TurnstileDialogFailed extends TurnstileDialogResult {
  const TurnstileDialogFailed();
}

Future<TurnstileDialogResult> showTurnstileChallengeDialog(
  BuildContext context, {
  required Uri challengeUri,
}) async {
  final TurnstileDialogResult? result = await showDialog<TurnstileDialogResult>(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext dialogContext) {
      return TurnstileChallengeDialog(
        challengeUri: challengeUri,
        onToken: (String token) =>
            Navigator.of(dialogContext).pop(TurnstileDialogToken(token)),
        onCancel: () =>
            Navigator.of(dialogContext).pop(const TurnstileDialogCancelled()),
        onError: () =>
            Navigator.of(dialogContext).pop(const TurnstileDialogFailed()),
      );
    },
  );

  return result ?? const TurnstileDialogCancelled();
}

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
  bool _resolved = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    unawaited(_configureWebView());
  }

  Future<void> _configureWebView() async {
    try {
      await _controller.setBackgroundColor(Colors.transparent);
    } on Object {
      // Ignored on platform stubs that do not support background color.
    }
    if (!mounted) {
      return;
    }

    await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    if (!mounted) {
      return;
    }

    await _controller.addJavaScriptChannel(
      _bridgeName,
      onMessageReceived: (JavaScriptMessage message) {
        if (!mounted || _resolved) {
          return;
        }

        switch (TurnstileMessageParser.parse(message.message)) {
          case TurnstileTokenReceived(:final String token):
            _finish(() => widget.onToken(token));
          case TurnstileChallengeFailed():
            _finish(widget.onError);
          case TurnstileBridgeIgnored():
            break;
        }
      },
    );
    if (!mounted) {
      return;
    }

    await _controller.setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: (NavigationRequest request) {
          return TurnstileMessageParser.shouldAllowNavigation(
                rawUrl: request.url,
                challengeUri: widget.challengeUri,
                isMainFrame: request.isMainFrame,
              )
              ? NavigationDecision.navigate
              : NavigationDecision.prevent;
        },
        onPageStarted: (String url) {
          if (!mounted || _resolved) {
            return;
          }

          if (!TurnstileMessageParser.shouldAllowNavigation(
            rawUrl: url,
            challengeUri: widget.challengeUri,
            isMainFrame: true,
          )) {
            unawaited(_controller.loadRequest(widget.challengeUri));
          }
        },
        onPageFinished: (String url) {
          if (!mounted || _resolved || url == 'about:blank') {
            return;
          }

          if (_loading &&
              TurnstileMessageParser.shouldAllowNavigation(
                rawUrl: url,
                challengeUri: widget.challengeUri,
                isMainFrame: true,
              )) {
            setState(() {
              _loading = false;
            });
          }
        },
        onHttpError: (HttpResponseError error) {
          if (mounted &&
              (error.response?.statusCode ?? 0) >= 400 &&
              TurnstileMessageParser.isMainChallengeHttpError(
                error.request?.uri,
                widget.challengeUri,
              )) {
            _finish(widget.onError);
          }
        },
        onWebResourceError: (WebResourceError error) {
          if (mounted && (error.isForMainFrame ?? true)) {
            _finish(widget.onError);
          }
        },
      ),
    );
    if (!mounted) {
      return;
    }

    await _controller.loadRequest(widget.challengeUri);
  }

  void _finish(VoidCallback callback) {
    if (_resolved || !mounted) {
      return;
    }

    _resolved = true;
    callback();
  }

  @override
  void dispose() {
    _resolved = true;
    unawaited(_teardownWebView());
    super.dispose();
  }

  Future<void> _teardownWebView() async {
    await _controller.removeJavaScriptChannel(_bridgeName);
    await _controller.setNavigationDelegate(NavigationDelegate());
    await _controller.loadRequest(Uri.parse('about:blank'));
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final Size screen = MediaQuery.sizeOf(context);
    final double dialogWidth = min(
      max(screen.width - 96, 160.0),
      380.0,
    ).toDouble();
    final double dialogHeight = min(
      screen.height * 0.35,
      220.0,
    ).clamp(140.0, 220.0).toDouble();

    return AlertDialog(
      title: Text(l10n.turnstileDialogTitle),
      content: SingleChildScrollView(
        child: SizedBox(
          width: dialogWidth,
          height: dialogHeight,
          child: Semantics(
            label: l10n.turnstileChallengeSemantics,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                WebViewWidget(controller: _controller),
                if (_loading)
                  Center(
                    child: KinetixLinearLoader(
                      width: 140,
                      height: 3,
                      semanticsLabel: l10n.turnstileChallengeSemantics,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => _finish(widget.onCancel),
          child: Text(l10n.commonCancel),
        ),
      ],
    );
  }
}
