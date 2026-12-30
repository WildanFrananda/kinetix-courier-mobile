part of '../../screens/register_screen.dart';

class _RegisterStatusFeedback extends StatelessWidget {
  const _RegisterStatusFeedback({
    required this.staticError,
    required this.successMessage,
  });

  final String? staticError;
  final String? successMessage;

  @override
  Widget build(BuildContext context) {
    final String? delayMessage = context.select<RegisterViewModel, String?>(
      (RegisterViewModel vm) => vm.delayMessage,
    );

    if (delayMessage != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: StatusBanner(
          message: delayMessage,
          tone: StatusBannerTone.warning,
          liveRegion: false,
        ),
      );
    }

    if (staticError != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: StatusBanner(message: staticError!, liveRegion: true),
      );
    }

    if (successMessage != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: StatusBanner(
          message: successMessage!,
          tone: StatusBannerTone.success,
          liveRegion: true,
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
