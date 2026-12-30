part of '../../screens/order/order_screen.dart';

class _OrderView extends StatelessWidget {
  const _OrderView({required this.vm, required this.showing});

  final OrderViewModel vm;
  final OrderShowing showing;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final Order order = showing.order;
    final bool canPickup = order.status == OrderStatus.assigned;
    final bool pickedUp = order.status == OrderStatus.pickedUp;
    final KinetixSemanticColors semantic = context.semanticColors;
    final String? tier = order.localizedServiceTier(l10n);
    final String? fee = order.formattedShippingFee;
    final String? awb = order.awbNumber?.trim();
    final String? store = order.merchantStoreName?.trim();
    final String? recipient = order.recipientName?.trim();

    return AdaptivePageBody(
      maxWidth: LayoutBreakpoints.contentMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.orderDetailsHeading,
                      style: context.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ResponsiveKeyValueRow(
                    label: l10n.orderFieldStatus,
                    value: order.status.localizedLabel(l10n),
                  ),
                  if (awb != null && awb.isNotEmpty)
                    ResponsiveKeyValueRow(
                      label: l10n.orderFieldWaybill,
                      value: awb,
                    ),
                  ResponsiveKeyValueRow(
                    label: l10n.orderFieldWeight,
                    value: l10n.orderWeightValue(order.weightKg),
                  ),
                  if (tier != null)
                    ResponsiveKeyValueRow(
                      label: l10n.orderFieldService,
                      value: tier,
                    ),
                  if (fee != null)
                    ResponsiveKeyValueRow(
                      label: l10n.orderFieldShippingFee,
                      value: fee,
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const ExcludeSemantics(
                    child: Icon(Icons.storefront_outlined),
                  ),
                  title: Text(
                    store != null && store.isNotEmpty
                        ? l10n.orderPickupStoreLabel(store)
                        : l10n.orderPickupLabel,
                  ),
                  subtitle: Text(order.pickupSummary),
                  trailing: IconButton(
                    tooltip: l10n.orderNavigateToPickupTooltip,
                    icon: const Icon(Icons.navigation_outlined),
                    onPressed: () => unawaited(vm.navigateToPickup()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const ExcludeSemantics(
                    child: Icon(Icons.location_on_outlined),
                  ),
                  title: Text(
                    recipient != null && recipient.isNotEmpty
                        ? l10n.orderDropoffRecipientLabel(recipient)
                        : l10n.orderDropoffLabel,
                  ),
                  subtitle: Text(order.dropoffSummary),
                  trailing: IconButton(
                    tooltip: l10n.orderNavigateToDropoffTooltip,
                    icon: const Icon(Icons.navigation_outlined),
                    onPressed: () => unawaited(vm.navigateToDropoff()),
                  ),
                ),
              ],
            ),
          ),
          if (pickedUp) ...<Widget>[
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                l10n.orderPodHeading,
                style: context.textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                OutlinedButton.icon(
                  icon: Icon(
                    showing.podPhotoUrl != null
                        ? Icons.check_circle
                        : Icons.camera_alt,
                    color: showing.podPhotoUrl != null
                        ? semantic.success
                        : null,
                  ),
                  label: Text(
                    showing.photoUploading
                        ? l10n.orderPhotoUploading
                        : showing.podPhotoUrl != null
                        ? l10n.orderPhotoAttached
                        : l10n.orderPhotoCapture,
                  ),
                  onPressed: showing.photoUploading
                      ? null
                      : () => unawaited(vm.capturePhoto()),
                ),
                OutlinedButton.icon(
                  icon: Icon(
                    showing.podSignature != null
                        ? Icons.check_circle
                        : Icons.draw,
                    color: showing.podSignature != null
                        ? semantic.success
                        : null,
                  ),
                  label: Text(
                    showing.podSignature != null
                        ? l10n.orderSignatureSigned
                        : l10n.orderSignatureAdd,
                  ),
                  onPressed: showing.submitting
                      ? null
                      : () async {
                          final Uint8List? signatureBytes =
                              await showSignaturePadDialog(context);
                          if (signatureBytes != null &&
                              signatureBytes.isNotEmpty) {
                            await vm.saveSignatureBytes(signatureBytes);
                          }
                        },
                ),
              ],
            ),
            if (showing.podPhotoUrl == null || showing.podSignature == null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.orderPodRequirementHint,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
          if (showing.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: StatusBanner(
                message: l10n.orderErrorPrefix(
                  FailureMessageMapper.resolve(l10n, showing.error!),
                ),
                liveRegion: true,
              ),
            ),
          const SizedBox(height: 24),
          if (canPickup)
            Semantics(
              label: showing.submitting
                  ? l10n.orderMarkingPickedUpSemantics
                  : null,
              child: FilledButton(
                onPressed: showing.submitting
                    ? null
                    : () => unawaited(vm.pickup()),
                child: showing.submitting
                    ? SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: l10n.orderMarkingPickedUpSemantics,
                        ),
                      )
                    : Text(l10n.orderMarkPickedUpButton),
              ),
            ),
          if (pickedUp)
            Semantics(
              label: showing.submitting
                  ? l10n.orderSubmittingDeliverySemantics
                  : null,
              child: FilledButton(
                onPressed: showing.canDeliver
                    ? () => unawaited(vm.delivered())
                    : null,
                child: showing.submitting
                    ? SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: l10n.orderSubmittingDeliverySemantics,
                        ),
                      )
                    : Text(l10n.orderMarkDeliveredButton),
              ),
            ),
        ],
      ),
    );
  }
}
