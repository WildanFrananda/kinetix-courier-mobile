part of '../../screens/tracking/tracking_screen.dart';

class _ChatNavIcon extends StatelessWidget {
  const _ChatNavIcon({required this.unreadCount, required this.selected});

  final int unreadCount;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final Icon icon = Icon(selected ? Icons.forum : Icons.forum_outlined);
    if (unreadCount <= 0) {
      return icon;
    }

    return Semantics(
      label: context.l10n.chatUnreadCountLabel(unreadCount),
      child: ExcludeSemantics(
        child: Badge.count(count: unreadCount, maxCount: 99, child: icon),
      ),
    );
  }
}
