part of '../../screens/login_screen.dart';

class _LoginStatusFeedback extends StatelessWidget {
  const _LoginStatusFeedback({required this.staticError});

  final String? staticError;

  @override
  Widget build(BuildContext context) {
    final String? delayMessage = context.select<LoginViewModel, String?>(
      (LoginViewModel vm) => vm.delayMessage,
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

    return const SizedBox.shrink();
  }
}
