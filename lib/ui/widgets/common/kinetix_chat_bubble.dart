import 'package:flutter/material.dart';
import 'package:kinetix_courier/models/chat/chat_outgoing_status.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';

class KinetixChatBubble extends StatelessWidget {
  const KinetixChatBubble({
    required this.body,
    required this.timestampLabel,
    required this.isFromCourier,
    super.key,
    this.senderLabel,
    this.outgoingStatus,
    this.statusLabel,
    this.isReadByCounterpart = false,
    this.retryTapHint,
    this.onRetry,
  });

  final String body;
  final String timestampLabel;
  final bool isFromCourier;
  final String? senderLabel;
  final ChatOutgoingStatus? outgoingStatus;
  final String? statusLabel;
  final bool isReadByCounterpart;
  final String? retryTapHint;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final KinetixSemanticColors semantic = context.semanticColors;
    final bool failed = outgoingStatus == ChatOutgoingStatus.failed;
    final bool retryable = failed && onRetry != null;

    final Color background = failed
        ? scheme.errorContainer
        : isFromCourier
        ? scheme.primaryContainer
        : scheme.surfaceContainerHigh;
    final Color foreground = failed
        ? scheme.onErrorContainer
        : isFromCourier
        ? scheme.onPrimaryContainer
        : scheme.onSurface;
    final Color borderColor = failed
        ? scheme.error
        : isFromCourier
        ? scheme.primary.withValues(alpha: 0.32)
        : scheme.outlineVariant;
    final Color metaColor = failed
        ? scheme.onErrorContainer
        : isFromCourier
        ? scheme.onPrimaryContainer
        : scheme.onSurfaceVariant;

    final BorderRadius radius = BorderRadius.only(
      topLeft: const Radius.circular(12),
      topRight: const Radius.circular(12),
      bottomLeft: Radius.circular(isFromCourier ? 12 : 4),
      bottomRight: Radius.circular(isFromCourier ? 4 : 12),
    );

    final IconData? statusIcon = switch (outgoingStatus) {
      ChatOutgoingStatus.sending => Icons.schedule,
      ChatOutgoingStatus.sent =>
        isReadByCounterpart ? Icons.done_all : Icons.done,
      ChatOutgoingStatus.failed => Icons.error_outline,
      null => null,
    };

    final Color statusIconColor = failed
        ? scheme.error
        : isReadByCounterpart
        ? semantic.success
        : metaColor;

    final bool hasMeta =
        timestampLabel.isNotEmpty ||
        statusIcon != null ||
        (statusLabel != null && statusLabel!.isNotEmpty);

    final Widget bubbleInner = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: retryable ? 48 : 0,
        minHeight: 48,
        maxWidth: 320,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              body,
              style: context.textTheme.bodyMedium?.copyWith(
                color: foreground,
                height: 1.38,
              ),
            ),
            if (hasMeta) ...<Widget>[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  if (timestampLabel.isNotEmpty)
                    Text(
                      timestampLabel,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: metaColor,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                  if (statusIcon != null)
                    ExcludeSemantics(
                      child: Icon(statusIcon, size: 14, color: statusIconColor),
                    ),
                  if (statusLabel != null && statusLabel!.isNotEmpty)
                    Text(
                      statusLabel!,
                      style: context.textTheme.labelSmall?.copyWith(
                        color: failed ? scheme.onErrorContainer : metaColor,
                        fontWeight: failed ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );

    final String semanticSummary = <String>[
      if (senderLabel != null && senderLabel!.isNotEmpty) senderLabel!,
      body,
      if (timestampLabel.isNotEmpty) timestampLabel,
      if (statusLabel != null && statusLabel!.isNotEmpty) statusLabel!,
    ].join(', ');

    final Widget surface = Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: retryable
          ? InkWell(onTap: onRetry, borderRadius: radius, child: bubbleInner)
          : bubbleInner,
    );

    return Align(
      alignment: isFromCourier ? Alignment.centerRight : Alignment.centerLeft,
      child: Semantics(
        container: true,
        button: retryable,
        label: semanticSummary,
        onTapHint: retryable ? retryTapHint : null,
        excludeSemantics: true,
        child: surface,
      ),
    );
  }
}
