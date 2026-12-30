import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_status_pill.dart';

Future<bool> showKinetixConfirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  required String cancelLabel,
  IconData icon = Icons.help_outline,
  KinetixTone tone = KinetixTone.warning,
  String? warningBanner,
  bool destructive = false,
}) async {
  final bool? confirmed = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      final ColorScheme scheme = dialogContext.colorScheme;

      return AlertDialog(
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            KinetixIconBadge(icon: icon, tone: tone, size: 48, iconSize: 24),
            const SizedBox(height: 14),
            Semantics(
              header: true,
              child: Text(
                title,
                style: dialogContext.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                body,
                style: dialogContext.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              if (warningBanner != null) ...<Widget>[
                const SizedBox(height: 14),
                StatusBanner(
                  message: warningBanner,
                  tone: StatusBannerTone.warning,
                  liveRegion: false,
                ),
              ],
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(cancelLabel),
          ),
          FilledButton(
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                  )
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );

  return confirmed ?? false;
}
