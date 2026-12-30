part of '../../screens/order/order_screen.dart';

class _CancelledView extends StatelessWidget {
  const _CancelledView({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return AdaptivePageBody(
      centerVertically: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          StatusBanner(
            message: title,
            tone: StatusBannerTone.warning,
            liveRegion: true,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onBack, child: Text(l10n.commonBack)),
        ],
      ),
    );
  }
}
