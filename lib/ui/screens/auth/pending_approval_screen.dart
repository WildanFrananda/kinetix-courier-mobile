import 'package:flutter/material.dart';
import 'package:kinetix_courier/core/failure/failure.dart';
import 'package:kinetix_courier/state/auth/approval_check_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/viewmodels/auth/pending_approval_view_model.dart';
import 'package:provider/provider.dart';

class PendingApprovalScreen extends StatelessWidget {
  const PendingApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final PendingApprovalViewModel vm = context
        .read<PendingApprovalViewModel>();
    final ApprovalCheckState state = context
        .select<PendingApprovalViewModel, ApprovalCheckState>(
          (PendingApprovalViewModel model) => model.state,
        );
    final bool checking = state is ApprovalChecking;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.pendingApprovalTitle)),
      body: AdaptivePageBody(
        centerVertically: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ExcludeSemantics(
              child: Icon(
                Icons.hourglass_top,
                size: 64,
                color: context.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Semantics(
              header: true,
              child: Text(
                l10n.pendingApprovalHeading,
                style: context.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            Text(l10n.pendingApprovalBody, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            switch (state) {
              ApprovalWaiting() ||
              ApprovalChecking() => const SizedBox.shrink(),
              ApprovalStillPending() => StatusBanner(
                message: l10n.pendingApprovalStillWaiting,
                tone: StatusBannerTone.info,
                liveRegion: true,
              ),
              ApprovalCheckFailed(:final Failure failure) => StatusBanner(
                message: FailureMessageMapper.resolve(l10n, failure),
                liveRegion: true,
              ),
            },
            const SizedBox(height: 16),
            Semantics(
              label: checking ? l10n.pendingApprovalCheckingSemantics : null,
              child: FilledButton(
                onPressed: checking ? null : vm.checkAgain,
                child: checking
                    ? SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: l10n.pendingApprovalCheckingSemantics,
                        ),
                      )
                    : Text(l10n.pendingApprovalCheckAgain),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: checking ? null : vm.backToLogin,
              child: Text(l10n.registerBackToLogin),
            ),
          ],
        ),
      ),
    );
  }
}
