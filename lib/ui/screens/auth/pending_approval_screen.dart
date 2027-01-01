import 'package:flutter/material.dart';
import 'package:kinetix_courier/core/failure/failure.dart';
import 'package:kinetix_courier/state/auth/approval_check_state.dart';
import 'package:kinetix_courier/ui/l10n/l10n.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_dots_loader.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_icon_badge.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_tone.dart';
import 'package:kinetix_courier/ui/widgets/common/status_banner.dart';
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
            Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(height: 5, color: context.semanticColors.warning),
                  Padding(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const KinetixIconBadge(
                          icon: Icons.hourglass_top,
                          tone: KinetixTone.warning,
                        ),
                        const SizedBox(height: 16),
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.pendingApprovalHeading,
                            style: context.textTheme.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l10n.pendingApprovalBody,
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: context.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        switch (state) {
                          ApprovalWaiting() ||
                          ApprovalChecking() => const SizedBox.shrink(),
                          ApprovalStillPending() => Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: StatusBanner(
                              message: l10n.pendingApprovalStillWaiting,
                              tone: StatusBannerTone.info,
                              liveRegion: true,
                            ),
                          ),
                          ApprovalCheckFailed(:final Failure failure) =>
                            Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: StatusBanner(
                                message: FailureMessageMapper.resolve(
                                  l10n,
                                  failure,
                                ),
                                liveRegion: true,
                              ),
                            ),
                        },
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: checking ? null : vm.checkAgain,
              child: checking
                  ? KinetixDotsLoader(
                      color: context.colorScheme.primary,
                      semanticsLabel: l10n.pendingApprovalCheckingSemantics,
                    )
                  : Text(l10n.pendingApprovalCheckAgain),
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
