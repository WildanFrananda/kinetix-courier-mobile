part of '../../screens/tracking/tracking_screen.dart';

class _TrackingMessageBanner extends StatelessWidget {
  const _TrackingMessageBanner();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final Failure? problem = context.select<TrackingViewModel, Failure?>(
      (TrackingViewModel model) => switch (model.state) {
        TrackingOnline(:final Failure? lastProblem) => lastProblem,
        _ => null,
      },
    );

    if (problem == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: StatusBanner(
        message: FailureMessageMapper.resolve(l10n, problem),
        tone: StatusBannerTone.warning,
        liveRegion: true,
      ),
    );
  }
}
