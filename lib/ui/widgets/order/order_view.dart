part of '../../screens/order/order_screen.dart';

class _OrderView extends StatelessWidget {
  const _OrderView({
    required this.vm,
    required this.showing,
    required this.inlineAction,
  });

  final OrderViewModel vm;
  final OrderShowing showing;
  final bool inlineAction;

  KinetixStageStep _buildStage(
    AppLocalizations l10n,
    String label,
    int index,
    int activeIndex,
  ) {
    final String semantics = index < activeIndex
        ? l10n.orderStageCompletedSemantics(label)
        : index == activeIndex
        ? l10n.orderStageCurrentSemantics(label)
        : l10n.orderStageUpcomingSemantics(label);

    return KinetixStageStep(label: label, semanticsLabel: semantics);
  }

  String _formatTimestamp(DateTime dt) {
    final DateTime local = dt.toLocal();
    final String y = local.year.toString().padLeft(4, '0');
    final String m = local.month.toString().padLeft(2, '0');
    final String d = local.day.toString().padLeft(2, '0');
    final String hh = local.hour.toString().padLeft(2, '0');
    final String mm = local.minute.toString().padLeft(2, '0');

    return '$y-$m-$d $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final Order order = showing.order;
    final bool canPickup = order.status == OrderStatus.assigned;
    final bool pickedUp = order.status == OrderStatus.pickedUp;
    final bool delivered = order.status == OrderStatus.delivered;
    final String? tier = order.localizedServiceTier(l10n);
    final String? fee = order.formattedShippingFee;
    final String? awb = order.awbNumber?.trim();
    final String? store = order.merchantStoreName?.trim();
    final String? recipient = order.recipientName?.trim();
    final int activeStage = switch (order.status) {
      OrderStatus.pending || OrderStatus.assigned => 0,
      OrderStatus.pickedUp => 1,
      OrderStatus.delivered => 3,
      OrderStatus.cancelled => 0,
    };
    final int podCompleted =
        (showing.podPhotoUrl != null ? 1 : 0) +
        (showing.podSignature != null ? 1 : 0);

    final Widget stepper = KinetixStageStepper(
      steps: <KinetixStageStep>[
        _buildStage(l10n, l10n.orderStageDispatch, 0, activeStage),
        _buildStage(l10n, l10n.orderStageTransit, 1, activeStage),
        _buildStage(l10n, l10n.orderStageComplete, 2, activeStage),
      ],
      activeIndex: activeStage,
      framed: inlineAction,
    );

    final List<Widget> detailRows = <Widget>[
      if (awb != null && awb.isNotEmpty)
        KinetixCopyableDetailRow(
          label: l10n.orderFieldWaybill,
          value: awb,
          copyTooltip: l10n.orderCopyTooltip,
          copiedMessage: l10n.orderCopiedToast,
          tabularValue: true,
          emphasizeValue: true,
        ),
      ResponsiveKeyValueRow(
        label: l10n.orderFieldWeight,
        value: l10n.orderWeightValue(order.weightKg),
        tabularValue: true,
      ),
      if (tier != null)
        ResponsiveKeyValueRow(label: l10n.orderFieldService, value: tier),
      if (fee != null)
        ResponsiveKeyValueRow(
          label: l10n.orderFieldShippingFee,
          value: fee,
          tabularValue: true,
          emphasizeValue: true,
        ),
      if (delivered || order.status == OrderStatus.cancelled)
        ResponsiveKeyValueRow(
          label: l10n.orderFieldAssignedAt,
          value: _formatTimestamp(order.assignedAt),
          tabularValue: true,
        ),
      if (order.deliveredAt != null)
        ResponsiveKeyValueRow(
          label: l10n.orderFieldDeliveredAt,
          value: _formatTimestamp(order.deliveredAt!),
          tabularValue: true,
        ),
    ];

    final Widget detailsCard = Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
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
            const SizedBox(height: 4),
            for (int i = 0; i < detailRows.length; i++) ...<Widget>[
              detailRows[i],
              if (i < detailRows.length - 1) const Divider(height: 1),
            ],
          ],
        ),
      ),
    );

    final Widget bodyContent = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (delivered) ...<Widget>[
          StatusBanner(
            message: l10n.orderDeliveredReadOnlyBanner,
            tone: StatusBannerTone.success,
            liveRegion: false,
          ),
          const SizedBox(height: 14),
        ],
        KinetixRouteStopsCard(
          pickupTitle: store != null && store.isNotEmpty
              ? l10n.orderPickupStoreLabel(store)
              : l10n.orderPickupLabel,
          pickupAddress: order.pickupSummary,
          pickupNavigateTooltip: l10n.orderNavigateToPickupTooltip,
          onNavigatePickup: () => unawaited(vm.navigateToPickup()),
          dropoffTitle: recipient != null && recipient.isNotEmpty
              ? l10n.orderDropoffRecipientLabel(recipient)
              : l10n.orderDropoffLabel,
          dropoffAddress: order.dropoffSummary,
          dropoffNavigateTooltip: l10n.orderNavigateToDropoffTooltip,
          onNavigateDropoff: () => unawaited(vm.navigateToDropoff()),
          highlightPickup: canPickup,
          highlightDropoff: pickedUp,
        ),
        if (pickedUp) ...<Widget>[
          const SizedBox(height: 18),
          KinetixSectionHeader(
            title: l10n.orderPodHeading,
            countBadge: l10n.orderPodProgressCount(podCompleted, 2),
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _PodChecklistRow(
                  completed: showing.podPhotoUrl != null,
                  busy: showing.photoUploading,
                  idleIcon: Icons.camera_alt_outlined,
                  title: showing.photoUploading
                      ? l10n.orderPhotoUploading
                      : showing.podPhotoUrl != null
                      ? l10n.orderPhotoAttached
                      : l10n.orderPhotoCapture,
                  subtitle: showing.podPhotoUrl != null
                      ? l10n.orderPodTapToRetake
                      : l10n.orderPodTapToCapture,
                  preview: showing.podPhotoUrl != null
                      ? Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => unawaited(
                              KinetixPhotoPreviewDialog.show(
                                context,
                                photoUrl: showing.podPhotoUrl!,
                                localPhotoBytes: showing.localPodPhotoBytes,
                                title: l10n.orderPodPreviewPhotoTitle,
                                unavailableMessage:
                                    l10n.orderPodPhotoPreviewUnavailable,
                                closeLabel: l10n.commonDone,
                                retakeLabel: l10n.orderPodRetakePhoto,
                                onRetake: () => unawaited(vm.capturePhoto()),
                              ),
                            ),
                            icon: const Icon(Icons.photo_outlined, size: 16),
                            label: Text(l10n.orderPodViewPhoto),
                          ),
                        )
                      : null,
                  onTap: showing.photoUploading
                      ? null
                      : () => unawaited(vm.capturePhoto()),
                ),
                const Divider(height: 1),
                _PodChecklistRow(
                  completed: showing.podSignature != null,
                  busy: false,
                  idleIcon: Icons.draw_outlined,
                  title: showing.podSignature != null
                      ? l10n.orderSignatureSigned
                      : l10n.orderSignatureAdd,
                  subtitle: showing.podSignature != null
                      ? l10n.orderPodTapToResign
                      : l10n.orderPodTapToSign,
                  preview: showing.podSignature != null
                      ? Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: KinetixSignatureThumbnail(
                            signatureDataUri: showing.podSignature!,
                          ),
                        )
                      : null,
                  onTap: showing.submitting
                      ? null
                      : () async {
                          final Uint8List? signatureBytes =
                              await SignaturePadDialog.show(
                                context,
                                initialRecipientName: recipient,
                              );
                          if (signatureBytes != null &&
                              signatureBytes.isNotEmpty) {
                            await vm.saveSignatureBytes(signatureBytes);
                          }
                        },
                ),
              ],
            ),
          ),
          if (showing.podPhotoUrl == null || showing.podSignature == null)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 2, right: 2),
              child: Text(
                l10n.orderPodRequirementHint,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
        if (delivered &&
            (showing.podPhotoUrl != null ||
                showing.podSignature != null)) ...<Widget>[
          const SizedBox(height: 18),
          KinetixSectionHeader(title: l10n.orderPodHeading),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (showing.podPhotoUrl != null)
                    OutlinedButton.icon(
                      onPressed: () => unawaited(
                        KinetixPhotoPreviewDialog.show(
                          context,
                          photoUrl: showing.podPhotoUrl!,
                          title: l10n.orderPodPreviewPhotoTitle,
                          unavailableMessage:
                              l10n.orderPodPhotoPreviewUnavailable,
                          closeLabel: l10n.commonDone,
                        ),
                      ),
                      icon: const Icon(Icons.photo_outlined, size: 18),
                      label: Text(l10n.orderPodViewPhoto),
                    ),
                  if (showing.podPhotoUrl != null &&
                      showing.podSignature != null)
                    const SizedBox(height: 12),
                  if (showing.podSignature != null)
                    KinetixSignatureThumbnail(
                      signatureDataUri: showing.podSignature!,
                      height: 84,
                      semanticsLabel: l10n.orderSignatureArchivedSemantics,
                    ),
                ],
              ),
            ),
          ),
        ],
        _OrderContactSection(vm: vm, showing: showing),
        const SizedBox(height: 16),
        detailsCard,
        if (showing.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: StatusBanner(
              message: l10n.orderErrorPrefix(
                FailureMessageMapper.resolve(l10n, showing.error!),
              ),
              liveRegion: true,
            ),
          ),
        if (inlineAction && (canPickup || pickedUp)) ...<Widget>[
          const SizedBox(height: 20),
          _OrderPrimaryActionButton(vm: vm, showing: showing),
        ],
      ],
    );

    if (inlineAction) {
      return Column(
        children: <Widget>[
          Expanded(
            child: AdaptivePageBody(
              maxWidth: LayoutBreakpoints.contentMaxWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  stepper,
                  const SizedBox(height: 16),
                  bodyContent,
                ],
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        stepper,
        Expanded(
          child: AdaptivePageBody(
            maxWidth: LayoutBreakpoints.contentMaxWidth,
            child: bodyContent,
          ),
        ),
      ],
    );
  }
}
