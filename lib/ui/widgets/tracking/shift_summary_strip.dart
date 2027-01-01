part of '../../screens/tracking/tracking_screen.dart';

class _ShiftSummaryStrip extends StatelessWidget {
  const _ShiftSummaryStrip();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final (List<Order> activeOrders, List<Order> recentDispatches) = context
        .select<TrackingViewModel, (List<Order>, List<Order>)>(
          (TrackingViewModel model) => switch (model.state) {
            TrackingOnline(
              :final List<Order> activeOrders,
              :final List<Order> recentDispatches,
            ) =>
              (activeOrders, recentDispatches),
            _ => (const <Order>[], const <Order>[]),
          },
        );

    final List<Order> delivered = <Order>[
      for (final Order order in recentDispatches)
        if (order.status == OrderStatus.delivered) order,
    ];

    if (activeOrders.isEmpty && delivered.isEmpty) {
      return const SizedBox.shrink();
    }

    final String? totalFeesLabel = _formatRecordedFees(delivered);
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    final ColorScheme scheme = context.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Card(
        child: scale >= 1.4
            ? Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Column(
                  children: <Widget>[
                    ResponsiveKeyValueRow(
                      label: l10n.trackingShiftActiveLabel,
                      value: '${activeOrders.length}',
                      tabularValue: true,
                      emphasizeValue: true,
                    ),
                    const Divider(height: 1),
                    ResponsiveKeyValueRow(
                      label: l10n.trackingShiftDeliveredLabel,
                      value: '${delivered.length}',
                      tabularValue: true,
                      emphasizeValue: true,
                    ),
                    if (totalFeesLabel != null) ...<Widget>[
                      const Divider(height: 1),
                      ResponsiveKeyValueRow(
                        label: l10n.trackingShiftEarningsLabel,
                        value: totalFeesLabel,
                        tabularValue: true,
                        emphasizeValue: true,
                      ),
                    ],
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: IntrinsicHeight(
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: _ShiftMetricCell(
                          value: '${activeOrders.length}',
                          label: l10n.trackingShiftActiveLabel,
                        ),
                      ),
                      VerticalDivider(width: 1, color: scheme.outlineVariant),
                      Expanded(
                        child: _ShiftMetricCell(
                          value: '${delivered.length}',
                          label: l10n.trackingShiftDeliveredLabel,
                        ),
                      ),
                      if (totalFeesLabel != null) ...<Widget>[
                        VerticalDivider(width: 1, color: scheme.outlineVariant),
                        Expanded(
                          flex: 2,
                          child: _ShiftMetricCell(
                            value: totalFeesLabel,
                            label: l10n.trackingShiftEarningsLabel,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  String? _formatRecordedFees(List<Order> delivered) {
    int sumMinor = 0;
    String? currency;

    for (final Order order in delivered) {
      final int? fee = order.shippingFeeMinor;
      final String? curr = order.shippingFeeCurrency?.trim().toUpperCase();
      if (fee == null || fee <= 0 || curr == null || curr.isEmpty) {
        continue;
      }

      if (currency != null && currency != curr) {
        return null;
      }

      currency = curr;
      sumMinor += fee;
    }

    if (currency == null || sumMinor <= 0) {
      return null;
    }

    return MoneyFormatter.formatMinor(sumMinor, currency: currency);
  }
}
