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

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final Order order = showing.order;
    final bool canPickup = order.status == OrderStatus.assigned;
    final bool pickedUp = order.status == OrderStatus.pickedUp;
    final String? tier = order.localizedServiceTier(l10n);
    final String? fee = order.formattedShippingFee;
    final String? awb = order.awbNumber?.trim();
    final String? store = order.merchantStoreName?.trim();
    final String? recipient = order.recipientName?.trim();
    final int activeStage = switch (order.status) {
      OrderStatus.pending || OrderStatus.assigned => 0,
      OrderStatus.pickedUp => 1,
      OrderStatus.delivered => 2,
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
    );

    final List<Widget> detailRows = <Widget>[
      if (awb != null && awb.isNotEmpty)
        ResponsiveKeyValueRow(
          label: l10n.orderFieldWaybill,
          value: awb,
          tabularValue: true,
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
                  onTap: showing.submitting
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
                  ClipRRect(
                    borderRadius: KinetixShapes.largeRadius,
                    child: stepper,
                  ),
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

class _PodChecklistRow extends StatelessWidget {
  const _PodChecklistRow({
    required this.completed,
    required this.busy,
    required this.idleIcon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool completed;
  final bool busy;
  final IconData idleIcon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final KinetixSemanticColors semantic = context.semanticColors;

    return Semantics(
      container: true,
      button: true,
      enabled: onTap != null,
      child: MergeSemantics(
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: <Widget>[
                  ExcludeSemantics(
                    child: busy
                        ? const SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            completed ? Icons.check_circle : idleIcon,
                            size: 22,
                            color: completed
                                ? semantic.success
                                : scheme.onSurfaceVariant,
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(title, style: context.textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: context.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  KinetixStatusPill(
                    label: completed
                        ? l10n.orderPodDoneBadge
                        : l10n.orderPodRequiredBadge,
                    tone: completed ? KinetixTone.success : KinetixTone.accent,
                    compact: true,
                  ),
                  const SizedBox(width: 6),
                  ExcludeSemantics(
                    child: Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: scheme.onSurfaceVariant,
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

class _OrderPrimaryActionButton extends StatelessWidget {
  const _OrderPrimaryActionButton({required this.vm, required this.showing});

  final OrderViewModel vm;
  final OrderShowing showing;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final OrderStatus status = showing.order.status;

    if (status == OrderStatus.assigned) {
      return FilledButton(
        onPressed: showing.submitting ? null : () => unawaited(vm.pickup()),
        child: showing.submitting
            ? SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  semanticsLabel: l10n.orderMarkingPickedUpSemantics,
                ),
              )
            : Text(l10n.orderMarkPickedUpButton),
      );
    }

    if (status == OrderStatus.pickedUp) {
      return FilledButton(
        onPressed: showing.canDeliver ? () => unawaited(vm.delivered()) : null,
        child: showing.submitting
            ? SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  semanticsLabel: l10n.orderSubmittingDeliverySemantics,
                ),
              )
            : Text(l10n.orderMarkDeliveredButton),
      );
    }

    return const SizedBox.shrink();
  }
}
