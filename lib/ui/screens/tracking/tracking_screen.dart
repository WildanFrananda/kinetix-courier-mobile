import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/core/config/app_config.dart';
import 'package:kinetix_courier/core/failure/failure.dart';
import 'package:kinetix_courier/extensions/order_display_extensions.dart';
import 'package:kinetix_courier/models/auth/current_user.dart';
import 'package:kinetix_courier/models/auth/driver_availability.dart';
import 'package:kinetix_courier/models/auth/driver_profile.dart';
import 'package:kinetix_courier/models/common/enums.dart';
import 'package:kinetix_courier/models/notification/notification_permission_status.dart';
import 'package:kinetix_courier/models/notification/push_registration_status.dart';
import 'package:kinetix_courier/models/order/order.dart';
import 'package:kinetix_courier/models/settings/app_preferences.dart';
import 'package:kinetix_courier/models/tracking/telemetry_ping.dart';
import 'package:kinetix_courier/models/wallet/driver_wallet.dart';
import 'package:kinetix_courier/state/state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_confirm_dialog.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_copyable_detail_row.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_dots_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_linear_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_mark.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_notification_banner.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_pull_to_refresh.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_route_card.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_skeleton.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_status_pill.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_wallet_balance_card.dart';
import 'package:kinetix_courier/viewmodels/root/app_preferences_view_model.dart';
import 'package:kinetix_courier/viewmodels/tracking/tracking_view_model.dart';
import 'package:provider/provider.dart';

part '../../widgets/tracking/account_tab.dart';
part '../../widgets/tracking/active_order_card.dart';
part '../../widgets/tracking/active_orders_section.dart';
part '../../widgets/tracking/connection_status_card.dart';
part '../../widgets/tracking/dispatch_history_row.dart';
part '../../widgets/tracking/duty_control_card.dart';
part '../../widgets/tracking/duty_nav_icon.dart';
part '../../widgets/tracking/history_tab.dart';
part '../../widgets/tracking/last_ping_tile.dart';
part '../../widgets/tracking/notification_prompt_section.dart';
part '../../widgets/tracking/online_view.dart';
part '../../widgets/tracking/permission_blocked_action.dart';
part '../../widgets/tracking/recent_dispatches_section.dart';
part '../../widgets/tracking/shift_metric_cell.dart';
part '../../widgets/tracking/shift_summary_strip.dart';
part '../../widgets/tracking/tracking_message_banner.dart';
part '../../widgets/tracking/wallet_balance_section.dart';

enum _TrackingPhase { connecting, offline, online }

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  int _tabIndex = 0;

  void _selectTab(int index, TrackingViewModel vm) {
    if (_tabIndex == index) {
      return;
    }

    setState(() {
      _tabIndex = index;
    });

    if (index == 2) {
      unawaited(vm.loadAccountProfile());
    }
  }

  Future<void> _confirmSignOut(
    BuildContext context,
    TrackingViewModel vm,
    int activeOrderCount,
  ) async {
    final AppLocalizations l10n = context.l10n;
    final bool confirmed = await showKinetixConfirmDialog(
      context,
      title: l10n.confirmSignOutTitle,
      body: l10n.confirmSignOutBody,
      confirmLabel: l10n.accountSignOutButton,
      cancelLabel: l10n.commonCancel,
      icon: Icons.logout,
      tone: activeOrderCount > 0 ? KinetixTone.error : KinetixTone.warning,
      warningBanner: activeOrderCount > 0
          ? l10n.confirmSignOutActiveWarning
          : null,
      destructive: true,
    );

    if (confirmed && mounted) {
      unawaited(vm.logout());
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TrackingViewModel vm = context.read<TrackingViewModel>();
    final (_TrackingPhase phase, int activeCount) = context
        .select<TrackingViewModel, (_TrackingPhase, int)>(
          (TrackingViewModel model) => switch (model.state) {
            TrackingConnecting() => (_TrackingPhase.connecting, 0),
            TrackingOffline() => (_TrackingPhase.offline, 0),
            TrackingOnline(:final List<Order> activeOrders) => (
              _TrackingPhase.online,
              activeOrders.length,
            ),
          },
        );

    final bool useRail =
        MediaQuery.sizeOf(context).width >= LayoutBreakpoints.compact;
    final String screenTitle = switch (_tabIndex) {
      1 => l10n.navHistory,
      2 => l10n.accountTitle,
      _ => l10n.trackingTitle,
    };

    final Widget onlineContent = IndexedStack(
      index: _tabIndex,
      sizing: StackFit.expand,
      children: <Widget>[
        _OnlineView(onViewAllHistory: () => _selectTab(1, vm)),
        const _HistoryTab(),
        _AccountTab(
          onRequestSignOut: () =>
              unawaited(_confirmSignOut(context, vm, activeCount)),
        ),
      ],
    );

    final Widget body = switch (phase) {
      _TrackingPhase.connecting => AdaptivePageBody(
        maxWidth: LayoutBreakpoints.contentMaxWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            KinetixLinearLoader(
              height: 3,
              semanticsLabel: l10n.trackingConnectingSemantics,
            ),
            const SizedBox(height: 16),
            const KinetixCardSkeleton(lines: 2),
            const SizedBox(height: 12),
            const KinetixCardSkeleton(lines: 2),
          ],
        ),
      ),
      _TrackingPhase.offline => AdaptivePageBody(
        centerVertically: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const KinetixIconBadge(
              icon: Icons.cloud_off_outlined,
              tone: KinetixTone.warning,
            ),
            const SizedBox(height: 16),
            StatusBanner(
              message: l10n.trackingOfflineBanner,
              tone: StatusBannerTone.warning,
              liveRegion: true,
            ),
          ],
        ),
      ),
      _TrackingPhase.online =>
        useRail
            ? Row(
                children: <Widget>[
                  NavigationRail(
                    selectedIndex: _tabIndex,
                    labelType: NavigationRailLabelType.all,
                    onDestinationSelected: (int i) => _selectTab(i, vm),
                    destinations: <NavigationRailDestination>[
                      NavigationRailDestination(
                        icon: _DutyNavIcon(
                          activeCount: activeCount,
                          selected: false,
                        ),
                        selectedIcon: _DutyNavIcon(
                          activeCount: activeCount,
                          selected: true,
                        ),
                        label: Text(l10n.navDuty),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.receipt_long_outlined),
                        selectedIcon: const Icon(Icons.receipt_long),
                        label: Text(l10n.navHistory),
                      ),
                      NavigationRailDestination(
                        icon: const Icon(Icons.person_outline),
                        selectedIcon: const Icon(Icons.person),
                        label: Text(l10n.navAccount),
                      ),
                    ],
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: onlineContent),
                ],
              )
            : onlineContent,
    };

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const KinetixMark(size: 26),
            const SizedBox(width: 10),
            Flexible(child: Text(screenTitle, overflow: TextOverflow.ellipsis)),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: l10n.trackingMyCredentialTooltip,
            onPressed: vm.openCredential,
            icon: const Icon(Icons.verified_outlined),
          ),
          IconButton(
            tooltip: l10n.trackingSignOutTooltip,
            onPressed: () =>
                unawaited(_confirmSignOut(context, vm, activeCount)),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      bottomNavigationBar: phase == _TrackingPhase.online && !useRail
          ? DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: context.colorScheme.outlineVariant),
                ),
              ),
              child: NavigationBar(
                height: MediaQuery.textScalerOf(context).scale(1) >= 1.4
                    ? 96
                    : 80,
                selectedIndex: _tabIndex,
                onDestinationSelected: (int i) => _selectTab(i, vm),
                destinations: <NavigationDestination>[
                  NavigationDestination(
                    icon: _DutyNavIcon(
                      activeCount: activeCount,
                      selected: false,
                    ),
                    selectedIcon: _DutyNavIcon(
                      activeCount: activeCount,
                      selected: true,
                    ),
                    label: l10n.navDuty,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.receipt_long_outlined),
                    selectedIcon: const Icon(Icons.receipt_long),
                    label: l10n.navHistory,
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.person_outline),
                    selectedIcon: const Icon(Icons.person),
                    label: l10n.navAccount,
                  ),
                ],
              ),
            )
          : null,
      body: body,
    );
  }
}
