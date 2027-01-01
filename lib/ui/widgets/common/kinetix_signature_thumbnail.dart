import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';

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

  static Uint8List? decodeDataUriPng(String? dataUri) {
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
