part of '../../screens/order_screen.dart';

class _OrderView extends StatelessWidget {
  const _OrderView({required this.vm, required this.showing});

  final OrderViewModel vm;
  final OrderShowing showing;

  @override
  Widget build(BuildContext context) {
    final Order order = showing.order;
    final bool canPickup = order.status == OrderStatus.assigned;
    final bool pickedUp = order.status == OrderStatus.pickedUp;
    final KinetixSemanticColors semantic = context.semanticColors;
    final String? tier = order.serviceTierLabel;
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
                      'Delivery details',
                      style: context.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ResponsiveKeyValueRow(
                    label: 'Status',
                    value: order.status.displayLabel,
                  ),
                  if (awb != null && awb.isNotEmpty)
                    ResponsiveKeyValueRow(label: 'Waybill', value: awb),
                  ResponsiveKeyValueRow(
                    label: 'Weight',
                    value: '${order.weightKg} kg',
                  ),
                  if (tier != null)
                    ResponsiveKeyValueRow(label: 'Service', value: tier),
                  if (fee != null)
                    ResponsiveKeyValueRow(label: 'Shipping fee', value: fee),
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
                        ? 'Pickup · $store'
                        : 'Pickup',
                  ),
                  subtitle: Text(order.pickupSummary),
                  trailing: IconButton(
                    tooltip: 'Navigate to pickup',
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
                        ? 'Dropoff · $recipient'
                        : 'Dropoff',
                  ),
                  subtitle: Text(order.dropoffSummary),
                  trailing: IconButton(
                    tooltip: 'Navigate to drop-off',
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
                'Proof of Delivery (POD)',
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
                        ? 'Uploading Photo'
                        : showing.podPhotoUrl != null
                        ? 'Photo Attached'
                        : 'Capture Photo',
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
                    showing.podSignature != null ? 'Signed' : 'Add Signature',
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
                  "A photo of the parcel and the receiver's signature are both "
                  'required.',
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
                message: 'Error: ${showing.error!.message}',
                liveRegion: true,
              ),
            ),
          const SizedBox(height: 24),
          if (canPickup)
            Semantics(
              label: showing.submitting ? 'Marking as picked up' : null,
              child: FilledButton(
                onPressed: showing.submitting
                    ? null
                    : () => unawaited(vm.pickup()),
                child: showing.submitting
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: 'Marking as picked up',
                        ),
                      )
                    : const Text('Mark as Picked Up'),
              ),
            ),
          if (pickedUp)
            Semantics(
              label: showing.submitting ? 'Submitting delivery proof' : null,
              child: FilledButton(
                onPressed: showing.canDeliver
                    ? () => unawaited(vm.delivered())
                    : null,
                child: showing.submitting
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: 'Submitting delivery proof',
                        ),
                      )
                    : const Text('Mark as Delivered'),
              ),
            ),
        ],
      ),
    );
  }
}
