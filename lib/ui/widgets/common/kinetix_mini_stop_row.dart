part of 'kinetix_mini_route_preview.dart';

class _MiniStopRow extends StatelessWidget {
  const _MiniStopRow({
    required this.marker,
    required this.semanticsPrefix,
    required this.primary,
    this.secondary,
  });

  final Widget marker;
  final String semanticsPrefix;
  final String primary;
  final String? secondary;

  @override
  Widget build(BuildContext context) {
    final String spoken = secondary != null && secondary!.isNotEmpty
        ? '$semanticsPrefix: $primary, $secondary'
        : '$semanticsPrefix: $primary';

    return Semantics(
      label: spoken,
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(width: 16, height: 20, child: Center(child: marker)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    primary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (secondary != null && secondary!.isNotEmpty)
                    Text(
                      secondary!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
