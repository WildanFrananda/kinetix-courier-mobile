import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/state/credential/present_ui_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_status_pill.dart';
import 'package:kinetix_courier/viewmodels/credential/present_view_model.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

part '../../widgets/present/answering_view.dart';
part '../../widgets/present/asking_view.dart';
part '../../widgets/present/qr_frame_presenter.dart';
part '../../widgets/present/scanning_view.dart';

class PresentScreen extends StatelessWidget {
  const PresentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final PresentViewModel vm = context.read<PresentViewModel>();
    final bool disableAnimations = MediaQuery.disableAnimationsOf(context);
    vm.setReduceMotion(enabled: disableAnimations);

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

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: vm.done),
        title: Text(l10n.presentTitle),
      ),
      body: switch (phaseState) {
        PresentScanning(:final Failure? error) => _Scanning(
          error: error,
          onScanned: (String text) => unawaited(vm.scanned(text)),
        ),
        PresentAsking(:final PresentationOffer offer, :final Failure? error) =>
          _Asking(
            offer: offer,
            error: error,
            onConfirm: () => unawaited(vm.confirm()),
            onDecline: vm.decline,
          ),
        PresentProving() => AdaptivePageBody(
          centerVertically: true,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  CircularProgressIndicator(
                    semanticsLabel: l10n.presentProvingSemantics,
                  ),
                  const SizedBox(height: 18),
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
        PresentAnswering(:final PresentedAnswer answer) => _Answering(
          answer: answer,
          onShare: () => unawaited(vm.shareLink()),
          onDone: vm.done,
        ),
      },
    );
  }
}
