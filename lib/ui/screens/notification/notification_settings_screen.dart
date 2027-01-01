import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/models/notification/notification_permission_status.dart';
import 'package:kinetix_courier/models/notification/push_device_snapshot.dart';
import 'package:kinetix_courier/models/notification/push_registration_status.dart';
import 'package:kinetix_courier/state/notification/notification_settings_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_dots_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_linear_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_status_pill.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_tone.dart';
import 'package:kinetix_courier/ui/widgets/common/layout_breakpoints.dart';
import 'package:kinetix_courier/ui/widgets/common/responsive_key_value_row.dart';
import 'package:kinetix_courier/ui/widgets/common/status_banner.dart';
import 'package:kinetix_courier/viewmodels/notification/notification_settings_view_model.dart';
import 'package:provider/provider.dart';

part '../../widgets/notification/notification_channels_card.dart';
part '../../widgets/notification/notification_device_card.dart';
part '../../widgets/notification/notification_permission_card.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (mounted) {
          unawaited(context.read<NotificationSettingsViewModel>().refresh());
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final ColorScheme scheme = context.colorScheme;
    final NotificationSettingsViewModel vm = context
        .read<NotificationSettingsViewModel>();
    final NotificationSettingsState state = context
        .select<NotificationSettingsViewModel, NotificationSettingsState>(
          (NotificationSettingsViewModel model) => model.state,
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.notificationSettingsTitle)),
      body: Column(
        children: <Widget>[
          if (state.syncing || state.requestingPermission)
            const ExcludeSemantics(child: KinetixLinearLoader(height: 3)),
          Expanded(
            child: AdaptivePageBody(
              maxWidth: LayoutBreakpoints.contentMaxWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _NotificationPermissionCard(
                    status: state.permissionStatus,
                    requesting: state.requestingPermission,
                    onRequestPermission: () =>
                        unawaited(vm.requestPermission()),
                    onOpenSystemSettings: () =>
                        unawaited(vm.openSystemSettings()),
                  ),
                  const SizedBox(height: 14),
                  _NotificationDeviceCard(
                    platformWireName: vm.platformWireName,
                    snapshot: state.registration,
                    syncing: state.syncing,
                    syncSucceeded: state.syncSucceeded,
                    syncError: state.syncError == null
                        ? null
                        : FailureMessageMapper.resolve(l10n, state.syncError!),
                    onSync: () => unawaited(vm.syncDeviceRegistration()),
                  ),
                  const SizedBox(height: 14),
                  _NotificationChannelsCard(
                    onOpenSystemSettings: () =>
                        unawaited(vm.openSystemSettings()),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    color: scheme.surfaceContainerHighest,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        l10n.notificationSignOutFooter,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
