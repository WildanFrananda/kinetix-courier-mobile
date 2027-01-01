import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/widgets/common/layout_breakpoints.dart';

class AdaptivePageBody extends StatelessWidget {
  const AdaptivePageBody({
    required this.child,
    this.maxWidth = LayoutBreakpoints.formMaxWidth,
    this.centerVertically = false,
    this.fillViewport = false,
    this.scrollable = true,
    this.physics,
    this.scrollKey,
    super.key,
  });

  final Widget child;
  final double maxWidth;
  final bool centerVertically;
  final bool fillViewport;
  final bool scrollable;
  final ScrollPhysics? physics;
  final Key? scrollKey;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double horizontal =
              constraints.maxWidth >= LayoutBreakpoints.compact ? 28 : 20;
          final EdgeInsets padding = EdgeInsets.fromLTRB(
            horizontal,
            16,
            horizontal,
            28,
          );

          final Widget constrained = Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: child,
            ),
          );

          if (!scrollable) {
            return Padding(padding: padding, child: constrained);
          }

          if (centerVertically || fillViewport) {
            final double minHeight = max(
              0.0,
              constraints.maxHeight - padding.vertical,
            );

            return SingleChildScrollView(
              key: scrollKey,
              physics: physics,
              padding: padding,
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minHeight),
                child: Align(
                  alignment: centerVertically
                      ? Alignment.center
                      : Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    child: child,
                  ),
                ),
              ),
            );
          }

          return SingleChildScrollView(
            key: scrollKey,
            physics: physics,
            padding: padding,
            child: constrained,
          );
        },
      ),
    );
  }
}
