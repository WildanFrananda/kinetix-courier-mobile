import 'package:flutter/material.dart';
import 'package:kinetix_courier/state/approval_check_state.dart';
import 'package:kinetix_courier/ui/theme/app_theme.dart';
import 'package:kinetix_courier/ui/widgets/common/adaptive_page_body.dart';
import 'package:kinetix_courier/viewmodels/pending_approval_view_model.dart';
import 'package:provider/provider.dart';

class PendingApprovalScreen extends StatelessWidget {
  const PendingApprovalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PendingApprovalViewModel vm = context
        .read<PendingApprovalViewModel>();
    final ApprovalCheckState state = context
        .select<PendingApprovalViewModel, ApprovalCheckState>(
          (PendingApprovalViewModel model) => model.state,
        );
    final bool checking = state is ApprovalChecking;

    return Scaffold(
      appBar: AppBar(title: const Text('Pending Approval')),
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
                'Your account is awaiting admin approval',
                style: context.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'This courier account is not approved to drive, or its approval '
              'was withdrawn. You can go on duty once an administrator '
              'approves it.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            switch (state) {
              ApprovalWaiting() || ApprovalChecking() => const SizedBox.shrink(),
              ApprovalStillPending() => const StatusBanner(
                message: 'Still waiting for approval.',
                tone: StatusBannerTone.info,
                liveRegion: true,
              ),
              ApprovalCheckFailed(:final String message) => StatusBanner(
                message: message,
                liveRegion: true,
              ),
            },
            const SizedBox(height: 16),
            Semantics(
              label: checking ? 'Checking approval status' : null,
              child: FilledButton(
                onPressed: checking ? null : vm.checkAgain,
                child: checking
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: 'Checking approval status',
                        ),
                      )
                    : const Text('Check again'),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: checking ? null : vm.backToLogin,
              child: const Text('Back to Login'),
            ),
          ],
        ),
      ),
    );
  }
}
