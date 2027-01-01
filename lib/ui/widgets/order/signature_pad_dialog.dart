import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_dots_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/layout_breakpoints.dart';
import 'package:kinetix_courier/ui/widgets/common/status_banner.dart';
import 'package:signature/signature.dart';

enum _SignatureError { typedMin, emptyPad, captureFailed }

class SignaturePadDialog extends StatefulWidget {
  const SignaturePadDialog({this.initialRecipientName, super.key});

  final String? initialRecipientName;

  static Future<Uint8List?> show(
    BuildContext context, {
    String? initialRecipientName,
  }) {
    return showDialog<Uint8List>(
      context: context,
      useSafeArea: false,
      barrierDismissible: false,
      builder: (BuildContext _) => Dialog.fullscreen(
        child: SignaturePadDialog(initialRecipientName: initialRecipientName),
      ),
    );
  }

  @override
  State<SignaturePadDialog> createState() => _SignaturePadDialogState();
}

class _SignaturePadDialogState extends State<SignaturePadDialog> {
  late final SignatureController _controller;
  late final TextEditingController _typedNameController;
  bool _typedMode = false;
  bool _exporting = false;
  bool _hasStrokes = false;
  _SignatureError? _validationError;

  @override
  void initState() {
    super.initState();
    _controller = SignatureController(
      penStrokeWidth: 3.2,
      penColor: KinetixSemanticColors.light.signatureInk,
      exportBackgroundColor: KinetixSemanticColors.light.signatureCanvas,
    )..addListener(_onStrokeChanged);
    _typedNameController = TextEditingController(
      text: widget.initialRecipientName?.trim() ?? '',
    );
  }

  void _onStrokeChanged() {
    final bool hasStrokes = _controller.isNotEmpty;
    if (hasStrokes == _hasStrokes || !mounted) {
      return;
    }

    setState(() {
      _hasStrokes = hasStrokes;
    });
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onStrokeChanged)
      ..dispose();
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
    final bool isLandscape = screen.width > screen.height;
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    final bool highContrast = MediaQuery.highContrastOf(context);
    final String? validationText = switch (_validationError) {
      null => null,
      _SignatureError.typedMin => l10n.signatureValidationTypedMin,
      _SignatureError.emptyPad => l10n.signatureValidationEmptyPad,
      _SignatureError.captureFailed => l10n.signatureValidationCaptureFailed,
    };
    final bool compactDrawScroll =
        isLandscape && (scale >= 1.4 || validationText != null);

    return Scaffold(
      key: const ValueKey<String>('signature-fullscreen-sheet'),
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.commonCancel,
          onPressed: _exporting ? null : () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
        ),
        title: Text(l10n.signatureDialogTitle),
        actions: <Widget>[
          if (!_typedMode)
            TextButton.icon(
              onPressed: _exporting || !_hasStrokes ? null : _controller.clear,
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(l10n.commonClear),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                isLandscape ? 8 : 12,
                16,
                isLandscape ? 8 : 12,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: SegmentedButton<bool>(
                      key: const ValueKey<String>('signature-mode-selector'),
                      showSelectedIcon: false,
                      segments: <ButtonSegment<bool>>[
                        ButtonSegment<bool>(
                          value: false,
                          icon: const Icon(Icons.draw_outlined, size: 18),
                          label: Text(l10n.signatureModeDrawLabel),
                        ),
                        ButtonSegment<bool>(
                          value: true,
                          icon: const Icon(Icons.keyboard_outlined, size: 18),
                          label: Text(l10n.signatureModeTypeLabel),
                        ),
                      ],
                      selected: <bool>{_typedMode},
                      onSelectionChanged: _exporting
                          ? null
                          : (Set<bool> next) {
                              if (next.isEmpty) {
                                return;
                              }

                              setState(() {
                                _typedMode = next.first;
                                _validationError = null;
                              });
                            },
                    ),
                  ),
                ],
              ),
            ),
            if (validationText != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: StatusBanner(message: validationText, liveRegion: true),
              ),
            Expanded(
              child: _typedMode
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: LayoutBreakpoints.formMaxWidth,
                          ),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: TextField(
                                key: const ValueKey<String>(
                                  'typed-signature-input',
                                ),
                                controller: _typedNameController,
                                autofocus: true,
                                textInputAction: TextInputAction.done,
                                textCapitalization: TextCapitalization.words,
                                decoration: InputDecoration(
                                  labelText: l10n.signatureTypedNameLabel,
                                  helperText: l10n.signatureTypedNameHelper,
                                ),
                                onSubmitted: (_) => _save(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  : _buildDrawBody(
                      context: context,
                      l10n: l10n,
                      scheme: scheme,
                      semantic: semantic,
                      isLandscape: isLandscape,
                      highContrast: highContrast,
                      scrollFallback: compactDrawScroll,
                    ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surface,
                border: Border(top: BorderSide(color: scheme.outlineVariant)),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  isLandscape ? 8 : 12,
                  16,
                  isLandscape ? 8 : 12,
                ),
                child: FilledButton(
                  key: const ValueKey<String>('signature-save-button'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: _exporting ? null : _save,
                  child: _exporting
                      ? Semantics(
                          container: true,
                          liveRegion: true,
                          child: KinetixDotsLoader(
                            color: scheme.primary,
                            semanticsLabel: l10n.signatureSavingSemantics,
                          ),
                        )
                      : Text(l10n.signatureSaveButton),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawBody({
    required BuildContext context,
    required AppLocalizations l10n,
    required ColorScheme scheme,
    required KinetixSemanticColors semantic,
    required bool isLandscape,
    required bool highContrast,
    required bool scrollFallback,
  }) {
    final Widget canvasBox = Semantics(
      container: true,
      label: l10n.signatureDrawingSemanticsLabel,
      hint: l10n.signatureDrawingSemanticsHint,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: semantic.signatureCanvas,
          border: Border.all(color: scheme.outline, width: 1.5),
          borderRadius: KinetixShapes.mediumRadius,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: LayoutBuilder(
            builder: (BuildContext _, BoxConstraints constraints) {
              final bool showGuide = constraints.maxHeight >= 110;

              return Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  RepaintBoundary(
                    child: Signature(
                      key: const ValueKey<String>('signature-drawing-canvas'),
                      controller: _controller,
                      backgroundColor: semantic.signatureCanvas,
                    ),
                  ),
                  if (showGuide)
                    ExcludeSemantics(
                      child: IgnorePointer(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(24, 0, 24, 18),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: semantic.signatureInk.withValues(
                                    alpha: highContrast ? 0.72 : 0.48,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  l10n.signatureDrawPrompt,
                                  textAlign: TextAlign.center,
                                  style: context.textTheme.labelSmall?.copyWith(
                                    color: semantic.signatureInk.withValues(
                                      alpha: highContrast ? 0.88 : 0.62,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );

    if (scrollFallback) {
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: SizedBox(height: 160, child: canvasBox),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, isLandscape ? 8 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(child: canvasBox),
          if (!isLandscape) ...<Widget>[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                ExcludeSemantics(
                  child: Icon(
                    Icons.screen_rotation_outlined,
                    size: 14,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    l10n.signatureRotateHint,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
