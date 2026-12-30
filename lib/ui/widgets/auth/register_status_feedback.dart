part of '../../screens/auth/register_screen.dart';

class _RegisterStatusFeedback extends StatelessWidget {
  const _RegisterStatusFeedback({
    required this.staticError,
    required this.submitted,
  });

  final Failure? staticError;
  final bool submitted;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final SignInDelayedFailure? delayFailure = context
        .select<RegisterViewModel, SignInDelayedFailure?>(
          (RegisterViewModel vm) => vm.delayFailure,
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

    if (submitted) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: StatusBanner(
          message: l10n.registerSubmittedSuccess,
          tone: StatusBannerTone.success,
          liveRegion: true,
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
