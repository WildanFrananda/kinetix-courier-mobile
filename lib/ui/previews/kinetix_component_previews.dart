import 'package:flutter/material.dart';
import 'package:kinetix_courier/models/chat/chat_outgoing_status.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/previews/kinetix_preview_annotations.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_bottom_action_bar.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_card_skeleton.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_chat_bubble.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_conversation_tile.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_copyable_detail_row.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_dots_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_icon_badge.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_linear_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_mark.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_mini_route_preview.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_notification_banner.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_route_stops_card.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_section_header.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_signature_thumbnail.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_slide_to_confirm.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_stage_step.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_stage_stepper.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_status_pill.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_tone.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_wallet_balance_card.dart';
import 'package:kinetix_courier/ui/widgets/common/responsive_key_value_row.dart';
import 'package:kinetix_courier/ui/widgets/common/status_banner.dart';

abstract final class KinetixComponentPreviews {
  static const String _previewSignaturePng =
      'data:image/png;base64,'
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';

  static void _noop() {}

  @KinetixComponentPreview(
    name: 'Brand Marks',
    group: 'Brand & Status',
    size: Size(360, 140),
  )
  static Widget kinetixMarkPreview() => const Wrap(
    spacing: 16,
    runSpacing: 12,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: <Widget>[
      KinetixMark(size: 24),
      KinetixMark(size: 32),
      KinetixMark(size: 48),
      KinetixMark(size: 60),
    ],
  );

  @KinetixComponentPreview(
    name: 'Status Pills',
    group: 'Brand & Status',
    size: Size(390, 220),
    includeHighContrast: true,
  )
  static Widget kinetixStatusPillsPreview() => Builder(
    builder: (BuildContext context) {
      final AppLocalizations l10n = context.l10n;

      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: <Widget>[
          KinetixStatusPill(
            label: l10n.connectionStatusConnected,
            tone: KinetixTone.success,
            icon: Icons.check,
          ),
          KinetixStatusPill(
            label: l10n.orderStatusPickedUp,
            tone: KinetixTone.accent,
            compact: true,
          ),
          KinetixStatusPill(
            label: l10n.orderStatusAssigned,
            tone: KinetixTone.info,
            compact: true,
          ),
          KinetixStatusPill(
            label: l10n.trackingAvailabilityLabel(l10n.availabilityBusy),
            tone: KinetixTone.warning,
            compact: true,
          ),
          KinetixStatusPill(
            label: l10n.connectionStatusDisconnected,
            tone: KinetixTone.error,
            compact: true,
          ),
          KinetixStatusPill(
            label: l10n.availabilityOffline,
            tone: KinetixTone.neutral,
            compact: true,
          ),
        ],
      );
    },
  );

  @KinetixComponentPreview(
    name: 'Icon Badges',
    group: 'Brand & Status',
    size: Size(390, 140),
  )
  static Widget kinetixIconBadgesPreview() => const Wrap(
    spacing: 12,
    runSpacing: 12,
    children: <Widget>[
      KinetixIconBadge(icon: Icons.verified_user_outlined),
      KinetixIconBadge(icon: Icons.hourglass_top, tone: KinetixTone.warning),
      KinetixIconBadge(
        icon: Icons.check_circle_outline,
        tone: KinetixTone.success,
      ),
      KinetixIconBadge(icon: Icons.storefront_outlined, tone: KinetixTone.info),
      KinetixIconBadge(icon: Icons.cloud_off_outlined, tone: KinetixTone.error),
    ],
  );

  @KinetixComponentPreview(
    name: 'Status Banners',
    group: 'Brand & Status',
    size: Size(412, 340),
    includeIndonesian: true,
  )
  static Widget kinetixStatusBannersPreview() => Builder(
    builder: (BuildContext context) {
      final AppLocalizations l10n = context.l10n;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          StatusBanner(
            message: l10n.trackingOfflineBanner,
            tone: StatusBannerTone.warning,
          ),
          const SizedBox(height: 10),
          StatusBanner(
            message: l10n.pendingApprovalStillWaiting,
            tone: StatusBannerTone.info,
          ),
          const SizedBox(height: 10),
          StatusBanner(
            message: l10n.registerSubmittedSuccess,
            tone: StatusBannerTone.success,
          ),
          const SizedBox(height: 10),
          StatusBanner(message: l10n.errorAuthInvalidCredentials),
        ],
      );
    },
  );

  @KinetixComponentPreview(
    name: 'Section Header',
    group: 'Brand & Status',
    size: Size(412, 120),
  )
  static Widget kinetixSectionHeaderPreview() => Builder(
    builder: (BuildContext context) {
      final AppLocalizations l10n = context.l10n;

      return KinetixSectionHeader(
        title: l10n.trackingActiveDeliveriesHeading,
        countBadge: '2',
        trailing: IconButton(
          tooltip: l10n.trackingRefreshDeliveriesTooltip,
          onPressed: _noop,
          icon: const Icon(Icons.refresh, size: 20),
        ),
      );
    },
  );

  @KinetixComponentPreview(
    name: 'Delivery Stage Stepper',
    group: 'Courier Operations',
    size: Size(412, 120),
    edgeToEdge: true,
    includeIndonesian: true,
  )
  static Widget kinetixStageStepperPreview() => Builder(
    builder: (BuildContext context) {
      final AppLocalizations l10n = context.l10n;

      return KinetixStageStepper(
        activeIndex: 1,
        steps: <KinetixStageStep>[
          KinetixStageStep(
            label: l10n.orderStageDispatch,
            semanticsLabel: l10n.orderStageCompletedSemantics(
              l10n.orderStageDispatch,
            ),
          ),
          KinetixStageStep(
            label: l10n.orderStageTransit,
            semanticsLabel: l10n.orderStageCurrentSemantics(
              l10n.orderStageTransit,
            ),
          ),
          KinetixStageStep(
            label: l10n.orderStageComplete,
            semanticsLabel: l10n.orderStageUpcomingSemantics(
              l10n.orderStageComplete,
            ),
          ),
        ],
      );
    },
  );

  @KinetixComponentPreview(
    name: 'Route Stops Card',
    group: 'Courier Operations',
    size: Size(412, 260),
    includeIndonesian: true,
    includeHighContrast: true,
  )
  static Widget kinetixRouteStopsCardPreview() => Builder(
    builder: (BuildContext context) {
      final AppLocalizations l10n = context.l10n;

      return KinetixRouteStopsCard(
        pickupTitle: l10n.orderPickupStoreLabel('Kinetix Official Store'),
        pickupAddress: 'Jl. Merdeka Utara No. 10, Jakarta Pusat',
        pickupNavigateTooltip: l10n.orderNavigateToPickupTooltip,
        onNavigatePickup: _noop,
        dropoffTitle: l10n.orderDropoffRecipientLabel('Siti Rahma'),
        dropoffAddress: 'Jl. Sudirman Kav. 52, Jakarta Selatan',
        dropoffNavigateTooltip: l10n.orderNavigateToDropoffTooltip,
        onNavigateDropoff: _noop,
        highlightDropoff: true,
      );
    },
  );

  @KinetixComponentPreview(
    name: 'Mini Route Preview',
    group: 'Courier Operations',
    size: Size(412, 180),
  )
  static Widget kinetixMiniRoutePreviewCard() => Builder(
    builder: (BuildContext context) {
      final AppLocalizations l10n = context.l10n;

      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: KinetixMiniRoutePreview(
            pickupSemanticsPrefix: l10n.orderPickupLabel,
            dropoffSemanticsPrefix: l10n.orderDropoffLabel,
            pickupPrimary: 'Kinetix Official Store',
            pickupSecondary: 'Jl. Merdeka Utara No. 10, Jakarta Pusat',
            dropoffPrimary: 'Siti Rahma',
            dropoffSecondary: 'Jl. Sudirman Kav. 52, Jakarta Selatan',
          ),
        ),
      );
    },
  );

  @KinetixComponentPreview(
    name: 'Slide To Confirm',
    group: 'Courier Operations',
    size: Size(412, 190),
    includeIndonesian: true,
    includeHighContrast: true,
  )
  static Widget kinetixSlideToConfirmPreview() => Builder(
    builder: (BuildContext context) {
      final AppLocalizations l10n = context.l10n;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          KinetixSlideToConfirm(
            label: l10n.orderMarkPickedUpButton,
            hint: l10n.orderSlideToPickup,
            icon: Icons.inventory_2_outlined,
            onConfirmed: _noop,
          ),
          const SizedBox(height: 12),
          KinetixSlideToConfirm(
            label: l10n.orderMarkDeliveredButton,
            hint: l10n.orderSlideToDeliver,
            enabled: false,
            icon: Icons.check_circle_outline,
            onConfirmed: _noop,
          ),
        ],
      );
    },
  );

  @KinetixComponentPreview(
    name: 'Signature Thumbnail',
    group: 'Courier Operations',
    size: Size(412, 140),
  )
  static Widget kinetixSignatureThumbnailPreview() => const Card(
    child: Padding(
      padding: EdgeInsets.all(14),
      child: KinetixSignatureThumbnail(signatureDataUri: _previewSignaturePng),
    ),
  );

  @KinetixComponentPreview(
    name: 'Sticky Bottom Action Bar',
    group: 'Courier Operations',
    size: Size(412, 110),
    edgeToEdge: true,
    includeIndonesian: true,
  )
  static Widget kinetixBottomActionBarPreview() => Builder(
    builder: (BuildContext context) {
      final AppLocalizations l10n = context.l10n;

      return Align(
        alignment: Alignment.bottomCenter,
        child: KinetixBottomActionBar(
          child: FilledButton(
            onPressed: _noop,
            child: Text(l10n.orderMarkDeliveredButton),
          ),
        ),
      );
    },
  );

  @KinetixComponentPreview(
    name: 'Copyable Long Details',
    group: 'Data & Loading',
    size: Size(412, 220),
  )
  static Widget kinetixCopyableDetailRowsPreview() => Builder(
    builder: (BuildContext context) {
      final AppLocalizations l10n = context.l10n;

      return Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              KinetixCopyableDetailRow(
                label: l10n.accountFieldEmail,
                value: 'wildan.frananda.driver@kinetix.dev',
                copyTooltip: l10n.orderCopyTooltip,
                copiedMessage: l10n.orderCopiedToast,
                emphasizeValue: true,
              ),
              const Divider(height: 1),
              KinetixCopyableDetailRow(
                label: l10n.orderFieldWaybill,
                value: 'KNX-20261108-4Q4PY6WRWE2T2',
                copyTooltip: l10n.orderCopyTooltip,
                copiedMessage: l10n.orderCopiedToast,
                tabularValue: true,
                emphasizeValue: true,
              ),
            ],
          ),
        ),
      );
    },
  );

  @KinetixComponentPreview(
    name: 'Delivery Details Card',
    group: 'Data & Loading',
    size: Size(412, 260),
  )
  static Widget kinetixKeyValueRowsPreview() => Builder(
    builder: (BuildContext context) {
      final AppLocalizations l10n = context.l10n;

      return Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                l10n.orderDetailsHeading,
                style: context.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              ResponsiveKeyValueRow(
                label: l10n.orderFieldWaybill,
                value: 'KX-42',
                tabularValue: true,
              ),
              const Divider(height: 1),
              ResponsiveKeyValueRow(
                label: l10n.orderFieldWeight,
                value: l10n.orderWeightValue(3),
                tabularValue: true,
              ),
              const Divider(height: 1),
              ResponsiveKeyValueRow(
                label: l10n.orderFieldService,
                value: l10n.serviceTierInstant,
              ),
              const Divider(height: 1),
              ResponsiveKeyValueRow(
                label: l10n.orderFieldShippingFee,
                value: 'Rp 15,000',
                tabularValue: true,
                emphasizeValue: true,
              ),
            ],
          ),
        ),
      );
    },
  );

  @KinetixComponentPreview(
    name: 'Delivery Details (200% Scale)',
    group: 'Accessibility',
    size: Size(412, 380),
    textScaleFactor: 2.0,
  )
  static Widget kinetixKeyValueRowsLargeScalePreview() =>
      kinetixKeyValueRowsPreview();

  @KinetixComponentPreview(
    name: 'Card Skeletons',
    group: 'Data & Loading',
    size: Size(412, 240),
  )
  static Widget kinetixSkeletonsPreview() => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      KinetixCardSkeleton(lines: 2),
      SizedBox(height: 12),
      KinetixCardSkeleton(lines: 1),
    ],
  );

  @KinetixComponentPreview(
    name: 'Architectural Loaders',
    group: 'Data & Loading',
    size: Size(412, 160),
    includeHighContrast: true,
  )
  static Widget kinetixLoadersPreview() => const Card(
    child: Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          KinetixLinearLoader(height: 4),
          SizedBox(height: 20),
          Center(child: KinetixDotsLoader(dotSize: 7, spacing: 6)),
        ],
      ),
    ),
  );

  @KinetixComponentPreview(
    name: 'Courier Wallet Balance Card',
    group: 'Courier Operations',
    size: Size(412, 340),
    includeIndonesian: true,
    includeHighContrast: true,
  )
  static Widget kinetixWalletBalanceCardPreview() => Builder(
    builder: (BuildContext context) {
      final AppLocalizations l10n = context.l10n;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          KinetixWalletBalanceCard(
            sectionLabel: l10n.walletSectionLabel,
            availableLabel: l10n.walletAvailableLabel,
            pendingLabel: l10n.walletPendingLabel,
            hiddenMask: l10n.walletHiddenMask,
            hideBalanceTooltip: l10n.walletHideBalanceTooltip,
            showBalanceTooltip: l10n.walletShowBalanceTooltip,
            balanceHiddenSemantics: l10n.walletBalanceHiddenSemantics,
            retryLabel: l10n.walletRetryAction,
            loadingSemantics: l10n.walletLoadingSemantics,
            hidden: false,
            loading: false,
            availableFormatted: 'Rp 245,000',
            pendingFormatted: 'Rp 30,000',
            onToggleVisibility: _noop,
          ),
          const SizedBox(height: 12),
          KinetixWalletBalanceCard(
            sectionLabel: l10n.walletSectionLabel,
            availableLabel: l10n.walletAvailableLabel,
            pendingLabel: l10n.walletPendingLabel,
            hiddenMask: l10n.walletHiddenMask,
            hideBalanceTooltip: l10n.walletHideBalanceTooltip,
            showBalanceTooltip: l10n.walletShowBalanceTooltip,
            balanceHiddenSemantics: l10n.walletBalanceHiddenSemantics,
            retryLabel: l10n.walletRetryAction,
            loadingSemantics: l10n.walletLoadingSemantics,
            hidden: true,
            loading: false,
            availableFormatted: 'Rp 245,000',
            onToggleVisibility: _noop,
          ),
        ],
      );
    },
  );

  @KinetixComponentPreview(
    name: 'Notification Permission Banner',
    group: 'Courier Operations',
    size: Size(412, 220),
    includeIndonesian: true,
    includeHighContrast: true,
  )
  static Widget kinetixNotificationBannerPreview() => Builder(
    builder: (BuildContext context) {
      final AppLocalizations l10n = context.l10n;

      return KinetixNotificationBanner(
        title: l10n.notificationPromptTitle,
        body: l10n.notificationPromptBody,
        actionLabel: l10n.notificationPromptEnableAction,
        dismissTooltip: l10n.notificationPromptDismissTooltip,
        onAction: _noop,
        onDismiss: _noop,
      );
    },
  );

  @KinetixComponentPreview(
    name: 'Chat Bubbles',
    group: 'Messaging',
    size: Size(412, 320),
    includeIndonesian: true,
    includeHighContrast: true,
  )
  static Widget kinetixChatBubblesPreview() => Builder(
    builder: (BuildContext context) {
      final AppLocalizations l10n = context.l10n;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const KinetixChatBubble(
            body: 'Package is sealed at the north loading dock.',
            timestampLabel: '14:21',
            isFromCourier: false,
          ),
          const SizedBox(height: 10),
          KinetixChatBubble(
            body: 'On my way now, arriving in 3 minutes.',
            timestampLabel: '14:22',
            isFromCourier: true,
            outgoingStatus: ChatOutgoingStatus.sent,
            statusLabel: l10n.chatMessageStatusRead,
            isReadByCounterpart: true,
          ),
          const SizedBox(height: 10),
          KinetixChatBubble(
            body: 'Waiting by the lobby gate.',
            timestampLabel: '14:24',
            isFromCourier: true,
            outgoingStatus: ChatOutgoingStatus.failed,
            statusLabel: l10n.chatMessageStatusFailed,
            retryTapHint: l10n.chatMessageRetryTapHint,
            onRetry: _noop,
          ),
        ],
      );
    },
  );

  @KinetixComponentPreview(
    name: 'Conversation Tiles',
    group: 'Messaging',
    size: Size(412, 260),
    includeIndonesian: true,
    includeHighContrast: true,
  )
  static Widget kinetixConversationTilesPreview() => Builder(
    builder: (BuildContext context) {
      final AppLocalizations l10n = context.l10n;

      return Card(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            KinetixConversationTile(
              counterpartLabel: 'Kinetix Flagship Store',
              previewText: 'Order is packed and ready at counter 2.',
              timestampLabel: '14:22',
              presenceLabel: l10n.chatPresenceOnline,
              counterpartOnline: true,
              unreadCount: 2,
              orderTag: l10n.chatOrderTag('ORD-2026-0891'),
              onTap: _noop,
            ),
            const Divider(height: 1),
            KinetixConversationTile(
              counterpartLabel: 'Siti Rahma',
              previewText: l10n.chatNoMessagesYetPreview,
              timestampLabel: '13:05',
              presenceLabel: l10n.chatPresenceOffline,
              counterpartOnline: false,
              unreadCount: 0,
              orderTag: l10n.chatOrderTag('ORD-2026-0884'),
              onTap: _noop,
            ),
          ],
        ),
      );
    },
  );
}
