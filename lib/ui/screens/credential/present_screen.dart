import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/state/credential/present_ui_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_confirm_dialog.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_icon_badge.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_linear_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_status_pill.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_tone.dart';
import 'package:kinetix_courier/ui/widgets/common/layout_breakpoints.dart';
import 'package:kinetix_courier/ui/widgets/common/responsive_key_value_row.dart';
import 'package:kinetix_courier/ui/widgets/common/status_banner.dart';
import 'package:kinetix_courier/viewmodels/credential/present_view_model.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

part '../../widgets/present/answering_view.dart';
part '../../widgets/present/asking_view.dart';
part '../../widgets/present/qr_frame_presenter.dart';
part '../../widgets/present/scan_viewfinder_painter.dart';
part '../../widgets/present/scanning_view.dart';

class PresentScreen extends StatefulWidget {
  const PresentScreen({super.key});

  @override
  State<PresentScreen> createState() => _PresentScreenState();
}

class _PresentScreenState extends State<PresentScreen> {
  bool? _lastReduceMotion;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (_lastReduceMotion == disableAnimations) {
      return;
    }

    _lastReduceMotion = disableAnimations;
    final PresentViewModel vm = context.read<PresentViewModel>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        vm.setReduceMotion(enabled: disableAnimations);
      }
    });
  }

  Future<void> _handleBack(
    BuildContext context,
    PresentViewModel vm, {
    required bool isProving,
  }) async {
    if (!isProving) {
      vm.done();

      return;
    }

    final AppLocalizations l10n = context.l10n;
    final bool leave = await KinetixConfirmDialog.show(
      context,
      title: l10n.confirmAbortProofTitle,
      body: l10n.confirmAbortProofBody,
      confirmLabel: l10n.confirmAbortProofAction,
      cancelLabel: l10n.commonCancel,
      icon: Icons.hourglass_bottom,
      tone: KinetixTone.warning,
      destructive: true,
    );

    if (leave && mounted) {
      vm.done();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final PresentViewModel vm = context.read<PresentViewModel>();

    final PresentUiState phaseState = context
        .select<PresentViewModel, PresentUiState>((PresentViewModel model) {
          final PresentUiState current = model.state;
          if (current is PresentAnswering) {
            return PresentAnswering(
              current.offer,
              current.answer,
              0,
              paused: false,
            );
          }

          return current;
        });

    final bool isProving = phaseState is PresentProving;

    return PopScope(
      canPop: !isProving,
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (!didPop && isProving) {
          unawaited(_handleBack(context, vm, isProving: true));
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(
            onPressed: () =>
                unawaited(_handleBack(context, vm, isProving: isProving)),
          ),
          title: Text(l10n.presentTitle),
        ),
        body: switch (phaseState) {
          PresentScanning(:final Failure? error) => _Scanning(
            error: error,
            onScanned: (String text) => unawaited(vm.scanned(text)),
          ),
          PresentAsking(
            :final PresentationOffer offer,
            :final Failure? error,
          ) =>
            _Asking(
              offer: offer,
              error: error,
              onConfirm: () => unawaited(vm.confirm()),
              onDecline: vm.decline,
            ),
          PresentProving() => AdaptivePageBody(
            centerVertically: true,
            child: Semantics(
              container: true,
              liveRegion: true,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      const KinetixIconBadge(
                        icon: Icons.verified_user_outlined,
                        tone: KinetixTone.accent,
                      ),
                      const SizedBox(height: 18),
                      KinetixLinearLoader(
                        width: 180,
                        height: 4,
                        semanticsLabel: l10n.presentProvingSemantics,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.presentProvingBody,
                        textAlign: TextAlign.center,
                        style: context.textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          PresentAnswering(:final PresentedAnswer answer) => _Answering(
            answer: answer,
            onShare: () => unawaited(vm.shareLink()),
            onDone: vm.done,
          ),
        },
      ),
    );
  }
}
