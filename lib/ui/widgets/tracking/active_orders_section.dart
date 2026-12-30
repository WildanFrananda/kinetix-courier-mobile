part of '../../screens/tracking/tracking_screen.dart';

class _ActiveOrdersSection extends StatelessWidget {
  const _ActiveOrdersSection();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TrackingViewModel vm = context.read<TrackingViewModel>();
    final List<Order> activeOrders = context
        .select<TrackingViewModel, List<Order>>(
          (TrackingViewModel model) => switch (model.state) {
            TrackingOnline(:final List<Order> activeOrders) => activeOrders,
            _ => const <Order>[],
          },
        );

    if (activeOrders.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        KinetixSectionHeader(
          title: l10n.trackingActiveDeliveriesHeading,
          countBadge: '${activeOrders.length}',
        ),
        const SizedBox(height: 10),
        for (final Order order in activeOrders)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ActiveOrderCard(
              order: order,
              onTap: () => vm.openOrder(order),
            ),
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _ActiveOrderCard extends StatelessWidget {
  const _ActiveOrderCard({required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final bool isDark = scheme.brightness == Brightness.dark;
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    final String? tier = order.localizedServiceTier(l10n);
    final String? fee = order.formattedShippingFee;
    final String? awb = order.awbNumber?.trim();
    final String? store = order.merchantStoreName?.trim();
    final String? recipient = order.recipientName?.trim();
    final KinetixTone statusTone = switch (order.status) {
      OrderStatus.assigned => KinetixTone.info,
      OrderStatus.pickedUp => KinetixTone.accent,
      OrderStatus.delivered => KinetixTone.success,
      OrderStatus.cancelled => KinetixTone.error,
      OrderStatus.pending => KinetixTone.neutral,
    };

    final List<String> metaParts = <String>[
      if (awb != null && awb.isNotEmpty) awb,
      l10n.orderWeightValue(order.weightKg),
    ];

    return Semantics(
      container: true,
      button: true,
      enabled: true,
      child: MergeSemantics(
        child: Card(
          color: isDark
              ? scheme.surfaceContainer
              : scheme.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: KinetixShapes.largeRadius,
            side: BorderSide(color: scheme.outline),
          ),
          child: InkWell(
            onTap: onTap,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(width: 4, color: scheme.primary),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 14, 12, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: <Widget>[
                                  Expanded(
                                    child: Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: <Widget>[
                                        Text(
                                          order.localizedTitle(l10n),
                                          style: context.textTheme.titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                                fontFeatures: const <FontFeature>[
                                                  FontFeature.tabularFigures(),
                                                ],
                                              ),
                                        ),
                                        KinetixStatusPill(
                                          label: order.status.localizedLabel(
                                            l10n,
                                          ),
                                          tone: statusTone,
                                          compact: true,
                                        ),
                                        if (tier != null)
                                          KinetixStatusPill(
                                            label: tier,
                                            tone: KinetixTone.accent,
                                            compact: true,
                                          ),
                                      ],
                                    ),
                                  ),
                                  ExcludeSemantics(
                                    child: Icon(
                                      Icons.chevron_right,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              KinetixMiniRoutePreview(
                                pickupSemanticsPrefix: l10n.orderPickupLabel,
                                dropoffSemanticsPrefix: l10n.orderDropoffLabel,
                                pickupPrimary: store != null && store.isNotEmpty
                                    ? store
                                    : l10n.orderPickupLabel,
                                pickupSecondary: order.pickupSummary,
                                dropoffPrimary:
                                    recipient != null && recipient.isNotEmpty
                                    ? recipient
                                    : l10n.orderDropoffLabel,
                                dropoffSecondary: order.dropoffSummary,
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: scale >= 1.4
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      metaParts.join(' · '),
                                      style: context.textTheme.bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                            fontFeatures: const <FontFeature>[
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                    ),
                                    if (fee != null) ...<Widget>[
                                      const SizedBox(height: 4),
                                      Text(
                                        fee,
                                        style: context.textTheme.titleSmall
                                            ?.copyWith(
                                              color: scheme.onSurface,
                                              fontWeight: FontWeight.w700,
                                              fontFeatures: const <FontFeature>[
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                      ),
                                    ],
                                  ],
                                )
                              : Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Text(
                                        metaParts.join(' · '),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.textTheme.bodySmall
                                            ?.copyWith(
                                              color: scheme.onSurfaceVariant,
                                              fontFeatures: const <FontFeature>[
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                      ),
                                    ),
                                    if (fee != null) ...<Widget>[
                                      const SizedBox(width: 12),
                                      Text(
                                        fee,
                                        style: context.textTheme.titleSmall
                                            ?.copyWith(
                                              color: scheme.onSurface,
                                              fontWeight: FontWeight.w700,
                                              fontFeatures: const <FontFeature>[
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
