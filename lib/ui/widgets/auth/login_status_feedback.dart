part of '../../screens/auth/login_screen.dart';

class _LoginStatusFeedback extends StatelessWidget {
  const _LoginStatusFeedback({required this.staticError});

  final Failure? staticError;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final SignInDelayedFailure? delayFailure = context
        .select<LoginViewModel, SignInDelayedFailure?>(
          (LoginViewModel vm) => vm.delayFailure,
        );

    if (delayFailure != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: StatusBanner(
          message: FailureMessageMapper.resolve(l10n, delayFailure),
          tone: StatusBannerTone.warning,
          liveRegion: false,
        ),
      );
    }

    if (staticError != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: StatusBanner(
          message: FailureMessageMapper.resolve(l10n, staticError!),
          liveRegion: true,
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
