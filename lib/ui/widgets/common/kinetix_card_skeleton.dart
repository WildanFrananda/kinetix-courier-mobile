import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_skeleton_box.dart';

class KinetixCardSkeleton extends StatelessWidget {
  const KinetixCardSkeleton({this.lines = 2, super.key});

  final int lines;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  KinetixSkeletonBox(width: 132, height: 18),
                  KinetixSkeletonBox(width: 68, height: 22),
                ],
              ),
              for (int i = 0; i < lines; i++) ...<Widget>[
                const SizedBox(height: 12),
                KinetixSkeletonBox(
                  width: i.isEven ? double.infinity : 196,
                  height: 14,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
