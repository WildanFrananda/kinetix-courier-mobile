part of '../../screens/tracking_screen.dart';

class _TrackingMessageBanner extends StatelessWidget {
  const _TrackingMessageBanner();

  @override
  Widget build(BuildContext context) {
    final String? message = context.select<TrackingViewModel, String?>(
      (TrackingViewModel model) => switch (model.state) {
        TrackingOnline(:final String? lastMessage) => lastMessage,
        _ => null,
      },
    );

    if (message == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: StatusBanner(
        message: message,
        tone: StatusBannerTone.warning,
        liveRegion: true,
      ),
    );
  }
}
