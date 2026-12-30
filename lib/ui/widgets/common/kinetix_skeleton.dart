import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/kinetix_shapes.dart';
import 'package:kinetix_courier/ui/theme/kinetix_theme.dart';

class KinetixSkeletonBox extends StatelessWidget {
  const KinetixSkeletonBox({
    required this.height,
    this.width = double.infinity,
    this.borderRadius = KinetixShapes.smallRadius,
    super.key,
  });

  final double width;
  final double height;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: context.colorScheme.surfaceContainerHighest,
          borderRadius: borderRadius,
        ),
        child: SizedBox(width: width, height: height),
      ),
    );
  }
}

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
