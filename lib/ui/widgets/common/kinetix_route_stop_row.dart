part of 'kinetix_route_stops_card.dart';

class _RouteStopRow extends StatelessWidget {
  const _RouteStopRow({
    required this.icon,
    required this.nodeBg,
    required this.nodeFg,
    required this.title,
    required this.address,
    required this.navigateTooltip,
    required this.onNavigate,
    required this.emphasizeNavigate,
  });

  final IconData icon;
  final Color nodeBg;
  final Color nodeFg;
  final String title;
  final String address;
  final String navigateTooltip;
  final VoidCallback onNavigate;
  final bool emphasizeNavigate;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        ExcludeSemantics(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: nodeBg,
              shape: BoxShape.circle,
              border: Border.all(color: nodeFg.withValues(alpha: 0.25)),
            ),
            child: SizedBox.square(
              dimension: 36,
              child: Icon(icon, size: 18, color: nodeFg),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: context.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  address,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        DecoratedBox(
          decoration: BoxDecoration(
            color: emphasizeNavigate
                ? scheme.primaryContainer
                : scheme.surfaceContainerHigh,
            borderRadius: KinetixShapes.mediumRadius,
            border: Border.all(
              color: emphasizeNavigate
                  ? scheme.primary.withValues(alpha: 0.45)
                  : scheme.outlineVariant,
            ),
          ),
          child: IconButton(
            tooltip: navigateTooltip,
            onPressed: onNavigate,
            color: emphasizeNavigate
                ? scheme.onPrimaryContainer
                : scheme.onSurface,
            icon: const Icon(Icons.near_me_outlined, size: 20),
          ),
        ),
      ],
    );
  }
}
