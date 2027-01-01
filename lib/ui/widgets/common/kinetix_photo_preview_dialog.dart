import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_skeleton_box.dart';

abstract final class KinetixPhotoPreviewDialog {
  static Future<void> show(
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
}
