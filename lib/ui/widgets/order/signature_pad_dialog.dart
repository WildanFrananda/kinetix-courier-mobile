import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_dots_loader.dart';
import 'package:signature/signature.dart';

Future<Uint8List?> showSignaturePadDialog(
  BuildContext context, {
  String? initialRecipientName,
}) {
  return showDialog<Uint8List>(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext _) =>
        SignaturePadDialog(initialRecipientName: initialRecipientName),
  );
}

enum _SignatureError { typedMin, emptyPad, captureFailed }

class SignaturePadDialog extends StatefulWidget {
  const SignaturePadDialog({this.initialRecipientName, super.key});

  final String? initialRecipientName;

  @override
  State<SignaturePadDialog> createState() => _SignaturePadDialogState();
}

class _SignaturePadDialogState extends State<SignaturePadDialog> {
  late final SignatureController _controller;
  late final TextEditingController _typedNameController;
  bool _typedMode = false;
  bool _exporting = false;
  _SignatureError? _validationError;

  @override
  void initState() {
    super.initState();
    _controller = SignatureController(
      penStrokeWidth: 3,
      penColor: KinetixSemanticColors.light.signatureInk,
      exportBackgroundColor: KinetixSemanticColors.light.signatureCanvas,
    );
    _typedNameController = TextEditingController(
      text: widget.initialRecipientName?.trim() ?? '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _typedNameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_exporting) {
      return;
    }

    setState(() {
      _exporting = true;
      _validationError = null;
    });

    final Uint8List? bytes;
    if (_typedMode) {
      final String name = _typedNameController.text.trim();
      if (name.length < 2) {
        setState(() {
          _exporting = false;
          _validationError = _SignatureError.typedMin;
        });

        return;
      }

      bytes = await _rasterizeTypedSignature(name);
    } else {
      if (_controller.isEmpty) {
        setState(() {
          _exporting = false;
          _validationError = _SignatureError.emptyPad;
        });

        return;
      }

      bytes = await _controller.toPngBytes();
    }

    if (!mounted) {
      return;
    }

    if (bytes == null || bytes.isEmpty) {
      setState(() {
        _exporting = false;
        _validationError = _SignatureError.captureFailed;
      });

      return;
    }

    Navigator.of(context).pop(bytes);
  }

  Future<Uint8List?> _rasterizeTypedSignature(String name) async {
    const int width = 600;
    const int height = 220;
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas =
        Canvas(
          recorder,
          Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
        )..drawRect(
          Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
          Paint()..color = KinetixSemanticColors.light.signatureCanvas,
        );

    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: name,
        style: TextStyle(
          color: KinetixSemanticColors.light.signatureInk,
          fontSize: 40,
          fontStyle: FontStyle.italic,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: width - 48);

    final Offset textOrigin = Offset(
      (width - painter.width) / 2,
      (height - painter.height) / 2,
    );
    painter.paint(canvas, textOrigin);

    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = await picture.toImage(width, height);
    final ByteData? data = await image.toByteData(
      format: ui.ImageByteFormat.png,
    );
    image.dispose();
    picture.dispose();

    return data?.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final KinetixSemanticColors semantic = context.semanticColors;
    final Size screen = MediaQuery.sizeOf(context);
    final double padWidth = min(
      max(screen.width - 72, 160.0),
      440.0,
    ).toDouble();
    final double padHeight = min(
      screen.height * 0.36,
      240.0,
    ).clamp(140.0, 240.0).toDouble();
    final String? validationText = switch (_validationError) {
      null => null,
      _SignatureError.typedMin => l10n.signatureValidationTypedMin,
      _SignatureError.emptyPad => l10n.signatureValidationEmptyPad,
      _SignatureError.captureFailed => l10n.signatureValidationCaptureFailed,
    };

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      title: Text(l10n.signatureDialogTitle),
      content: SingleChildScrollView(
        child: SizedBox(
          width: padWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (_typedMode)
                TextField(
                  key: const ValueKey<String>('typed-signature-input'),
                  controller: _typedNameController,
                  textInputAction: TextInputAction.done,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: l10n.signatureTypedNameLabel,
                    helperText: l10n.signatureTypedNameHelper,
                  ),
                  onSubmitted: (_) => _save(),
                )
              else
                Semantics(
                  label: l10n.signatureDrawingSemanticsLabel,
                  hint: l10n.signatureDrawingSemanticsHint,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: semantic.signatureCanvas,
                      border: Border.all(color: scheme.outline, width: 1.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: SizedBox(
                        width: padWidth,
                        height: padHeight,
                        child: RepaintBoundary(
                          child: Signature(
                            controller: _controller,
                            backgroundColor: semantic.signatureCanvas,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _exporting
                      ? null
                      : () {
                          setState(() {
                            _typedMode = !_typedMode;
                            _validationError = null;
                          });
                        },
                  icon: Icon(_typedMode ? Icons.draw : Icons.keyboard),
                  label: Text(
                    _typedMode
                        ? l10n.signatureSwitchToDraw
                        : l10n.signatureSwitchToTyped,
                  ),
                ),
              ),
              if (validationText != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    child: Text(
                      validationText,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: scheme.error,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: _exporting ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        if (!_typedMode)
          TextButton(
            onPressed: _exporting ? null : _controller.clear,
            child: Text(l10n.commonClear),
          ),
        FilledButton(
          onPressed: _exporting ? null : _save,
          child: _exporting
              ? KinetixDotsLoader(
                  color: scheme.primary,
                  semanticsLabel: l10n.signatureSavingSemantics,
                )
              : Text(l10n.commonSave),
        ),
      ],
    );
  }
}
