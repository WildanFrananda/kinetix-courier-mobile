import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/core/core.dart';
import 'package:kinetix_courier/models/models.dart';
import 'package:kinetix_courier/state/present_ui_state.dart';
import 'package:kinetix_courier/ui/theme/app_theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/viewmodels/present_view_model.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

part '../widgets/present/answering_view.dart';
part '../widgets/present/asking_view.dart';
part '../widgets/present/qr_frame_presenter.dart';
part '../widgets/present/scanning_view.dart';

class PresentScreen extends StatelessWidget {
  const PresentScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
        title: const Text('Show to a verifier'),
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
        PresentProving() => const AdaptivePageBody(
          centerVertically: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              CircularProgressIndicator(
                semanticsLabel: 'Generating zero-knowledge proof',
              ),
              SizedBox(height: 16),
              Text(
                'Preparing your answer. This takes about a minute; keep the '
                'app open.',
                textAlign: TextAlign.center,
              ),
            ],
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
