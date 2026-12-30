import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/core/failure/failure.dart';
import 'package:kinetix_courier/extensions/order_display_extensions.dart';
import 'package:kinetix_courier/models/auth/driver_availability.dart';
import 'package:kinetix_courier/models/common/enums.dart';
import 'package:kinetix_courier/models/order/order.dart';
import 'package:kinetix_courier/models/tracking/telemetry_ping.dart';
import 'package:kinetix_courier/state/state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_mark.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_route_card.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_skeleton.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_status_pill.dart';
import 'package:kinetix_courier/viewmodels/tracking/tracking_view_model.dart';
import 'package:provider/provider.dart';

part '../../widgets/tracking/active_orders_section.dart';
part '../../widgets/tracking/connection_status_card.dart';
part '../../widgets/tracking/duty_control_card.dart';
part '../../widgets/tracking/last_ping_tile.dart';
part '../../widgets/tracking/online_view.dart';
part '../../widgets/tracking/permission_blocked_action.dart';
part '../../widgets/tracking/recent_dispatches_section.dart';
part '../../widgets/tracking/tracking_message_banner.dart';

enum _TrackingPhase { connecting, offline, online }

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TrackingViewModel vm = context.read<TrackingViewModel>();
    final _TrackingPhase phase = context
        .select<TrackingViewModel, _TrackingPhase>(
          (TrackingViewModel model) => switch (model.state) {
            TrackingConnecting() => _TrackingPhase.connecting,
            TrackingOffline() => _TrackingPhase.offline,
            TrackingOnline() => _TrackingPhase.online,
          },
        );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const KinetixMark(size: 26),
            const SizedBox(width: 10),
            Flexible(
              child: Text(l10n.trackingTitle, overflow: TextOverflow.ellipsis),
            ),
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
            onPressed: () => unawaited(vm.logout()),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: switch (phase) {
        _TrackingPhase.connecting => AdaptivePageBody(
          maxWidth: LayoutBreakpoints.contentMaxWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: CircularProgressIndicator(
                    semanticsLabel: l10n.trackingConnectingSemantics,
                  ),
                ),
              ),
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
        _TrackingPhase.online => const _OnlineView(),
      },
    );
  }
}
