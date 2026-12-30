part of '../../screens/tracking/tracking_screen.dart';

class _DutyNavIcon extends StatelessWidget {
  const _DutyNavIcon({required this.activeCount, required this.selected});

  final int activeCount;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final Icon icon = Icon(selected ? Icons.radar : Icons.radar_outlined);
    if (activeCount <= 0) {
      return icon;
    }

    return Badge.count(count: activeCount, child: icon);
  }
}
