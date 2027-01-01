import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';

part 'kinetix_route_stop_row.dart';

class KinetixRouteStopsCard extends StatelessWidget {
  const KinetixRouteStopsCard({
    required this.pickupTitle,
    required this.pickupAddress,
    required this.pickupNavigateTooltip,
    required this.onNavigatePickup,
    required this.dropoffTitle,
    required this.dropoffAddress,
    required this.dropoffNavigateTooltip,
    required this.onNavigateDropoff,
    this.highlightPickup = false,
    this.highlightDropoff = false,
    super.key,
  });

  final String pickupTitle;
  final String pickupAddress;
  final String pickupNavigateTooltip;
  final VoidCallback onNavigatePickup;
  final String dropoffTitle;
  final String dropoffAddress;
  final String dropoffNavigateTooltip;
  final VoidCallback onNavigateDropoff;
  final bool highlightPickup;
  final bool highlightDropoff;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final KinetixSemanticColors semantic = context.semanticColors;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _RouteStopRow(
              icon: Icons.storefront_outlined,
              nodeBg: semantic.infoContainer,
              nodeFg: semantic.onInfoContainer,
              title: pickupTitle,
              address: pickupAddress,
              navigateTooltip: pickupNavigateTooltip,
              onNavigate: onNavigatePickup,
              emphasizeNavigate: highlightPickup,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 36,
                    child: Center(
                      child: Container(
                        width: 2,
                        height: 20,
                        color: scheme.outlineVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(child: Divider(height: 1)),
                ],
              ),
            ),
            _RouteStopRow(
              icon: Icons.location_on_outlined,
              nodeBg: scheme.primaryContainer,
              nodeFg: scheme.onPrimaryContainer,
              title: dropoffTitle,
              address: dropoffAddress,
              navigateTooltip: dropoffNavigateTooltip,
              onNavigate: onNavigateDropoff,
              emphasizeNavigate: highlightDropoff,
            ),
          ],
        ),
      ),
    );
  }
}
