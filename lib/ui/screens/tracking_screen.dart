import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/extensions/order_display_extensions.dart';
import 'package:kinetix_courier/models/driver_availability.dart';
import 'package:kinetix_courier/models/enums.dart';
import 'package:kinetix_courier/models/order.dart';
import 'package:kinetix_courier/models/telemetry_ping.dart';
import 'package:kinetix_courier/state/state.dart';
import 'package:kinetix_courier/ui/theme/app_theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/viewmodels/tracking_view_model.dart';
import 'package:provider/provider.dart';

part '../widgets/tracking/active_orders_section.dart';
part '../widgets/tracking/connection_status_card.dart';
part '../widgets/tracking/duty_control_card.dart';
part '../widgets/tracking/last_ping_tile.dart';
part '../widgets/tracking/online_view.dart';
part '../widgets/tracking/permission_blocked_action.dart';
part '../widgets/tracking/recent_dispatches_section.dart';
part '../widgets/tracking/tracking_message_banner.dart';

enum _TrackingPhase { connecting, offline, online }

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
        title: const Text('Tracking'),
        actions: <Widget>[
          IconButton(
            tooltip: 'My credential',
            onPressed: vm.openCredential,
            icon: const Icon(Icons.verified_outlined),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => unawaited(vm.logout()),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: switch (phase) {
        _TrackingPhase.connecting => const AdaptivePageBody(
          centerVertically: true,
          child: Center(
            child: CircularProgressIndicator(
              semanticsLabel: 'Connecting to dispatch',
            ),
          ),
        ),
        _TrackingPhase.offline => const AdaptivePageBody(
          centerVertically: true,
          child: StatusBanner(
            message: 'Offline — reconnecting…',
            tone: StatusBannerTone.warning,
            liveRegion: true,
          ),
        ),
        _TrackingPhase.online => const _OnlineView(),
      },
    );
  }
}
