import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_skeleton.dart';

Uint8List? decodeDataUriPng(String? dataUri) {
  if (dataUri == null || dataUri.isEmpty) {
    return null;
  }

  final int comma = dataUri.indexOf(',');
  final String encoded = comma >= 0 ? dataUri.substring(comma + 1) : dataUri;

  try {
    final Uint8List bytes = base64Decode(encoded);

    return bytes.isEmpty ? null : bytes;
  } on FormatException {
    return null;
  }
}

class KinetixSignatureThumbnail extends StatelessWidget {
  const KinetixSignatureThumbnail({
    required this.signatureDataUri,
    this.height = 68,
    this.semanticsLabel,
    super.key,
  });

  final String signatureDataUri;
  final double height;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final Uint8List? bytes = decodeDataUriPng(signatureDataUri);
    if (bytes == null) {
      return const SizedBox.shrink();
    }

    final KinetixSemanticColors semantic = context.semanticColors;
    final Widget preview = DecoratedBox(
      decoration: BoxDecoration(
        color: semantic.signatureCanvas,
        borderRadius: KinetixShapes.smallRadius,
        border: Border.all(color: context.colorScheme.outlineVariant),
      ),
      child: ClipRRect(
        borderRadius: KinetixShapes.smallRadius,
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Image.memory(
              bytes,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );

    if (semanticsLabel != null) {
      return Semantics(
        container: true,
        image: true,
        excludeSemantics: true,
        label: semanticsLabel,
        child: preview,
      );
    }

    return ExcludeSemantics(child: preview);
  }
}

Future<void> showKinetixPhotoPreviewDialog(
  BuildContext context, {
  required String photoUrl,
  required String title,
  required String unavailableMessage,
  required String closeLabel,
  Uint8List? localPhotoBytes,
  String? loadingSemantics,
  String? retakeLabel,
  VoidCallback? onRetake,
}) {
  return showDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) {
      final ColorScheme scheme = dialogContext.colorScheme;
      final Widget unavailable = DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: KinetixShapes.mediumRadius,
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ExcludeSemantics(
                child: Icon(
                  Icons.photo_outlined,
                  size: 36,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                unavailableMessage,
                textAlign: TextAlign.center,
                style: dialogContext.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );

      final bool hasLocalBytes =
          localPhotoBytes != null && localPhotoBytes.isNotEmpty;

      return AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400, maxHeight: 360),
            child: ClipRRect(
              borderRadius: KinetixShapes.mediumRadius,
              child: hasLocalBytes
                  ? Image.memory(
                      localPhotoBytes,
                      semanticLabel: title,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => unavailable,
                    )
                  : Image.network(
                      photoUrl,
                      semanticLabel: title,
                      fit: BoxFit.contain,
                      loadingBuilder:
                          (
                            BuildContext _,
                            Widget child,
                            ImageChunkEvent? progress,
                          ) {
                            if (progress == null) {
                              return child;
                            }

                            return Semantics(
                              container: true,
                              liveRegion: true,
                              excludeSemantics: true,
                              label: loadingSemantics ?? title,
                              child: const KinetixSkeletonBox(
                                width: 320,
                                height: 220,
                              ),
                            );
                          },
                      errorBuilder: (_, _, _) => unavailable,
                    ),
            ),
          ),
        ),
        actions: <Widget>[
          if (retakeLabel != null && onRetake != null)
            OutlinedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                onRetake();
              },
              child: Text(retakeLabel),
            ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(closeLabel),
          ),
        ],
      );
    },
  );
}

class KinetixCopyButton extends StatefulWidget {
  const KinetixCopyButton({
    required this.value,
    required this.tooltip,
    required this.copiedMessage,
    super.key,
  });

  final String value;
  final String tooltip;
  final String copiedMessage;

  @override
  State<KinetixCopyButton> createState() => _KinetixCopyButtonState();
}

class _KinetixCopyButtonState extends State<KinetixCopyButton> {
  Timer? _resetTimer;
  bool _copied = false;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: widget.value));
    unawaited(HapticFeedback.selectionClick());

    if (!mounted) {
      return;
    }

    _resetTimer?.cancel();
    setState(() {
      _copied = true;
    });
    _resetTimer = new Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _copied = false;
        });
      }
    });

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(widget.copiedMessage),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final KinetixSemanticColors semantic = context.semanticColors;

    return IconButton(
      tooltip: widget.tooltip,
      onPressed: () => unawaited(_copy(context)),
      color: _copied ? semantic.success : context.colorScheme.onSurfaceVariant,
      icon: Icon(_copied ? Icons.check : Icons.copy_outlined, size: 18),
    );
  }
}
