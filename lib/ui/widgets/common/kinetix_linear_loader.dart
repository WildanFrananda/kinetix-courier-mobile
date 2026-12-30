import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';

class KinetixLinearLoader extends StatefulWidget {
  const KinetixLinearLoader({
    this.width,
    this.height = 4,
    this.semanticsLabel,
    super.key,
  });

  final double? width;
  final double height;
  final String? semanticsLabel;

  @override
  State<KinetixLinearLoader> createState() => _KinetixLinearLoaderState();
}

class _KinetixLinearLoaderState extends State<KinetixLinearLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = new AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    if (reduced) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      unawaited(_controller.repeat());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    final BorderRadius radius = BorderRadius.circular(widget.height);

    final Widget bar = SizedBox(
      width: widget.width ?? double.infinity,
      height: widget.height,
      child: ClipRRect(
        borderRadius: radius,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: radius,
          ),
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double totalWidth = constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : 160.0;
              final double segmentWidth = totalWidth * 0.36;

              if (reduced) {
                return Align(
                  alignment: Alignment.center,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      borderRadius: radius,
                    ),
                    child: SizedBox(width: segmentWidth, height: widget.height),
                  ),
                );
              }

              return AnimatedBuilder(
                animation: _controller,
                builder: (BuildContext context, Widget? child) {
                  final double t = Curves.easeInOutCubic.transform(
                    _controller.value,
                  );
                  final double dx =
                      -segmentWidth + (totalWidth + segmentWidth) * t;

                  return Stack(
                    children: <Widget>[
                      Positioned(
                        left: dx,
                        top: 0,
                        bottom: 0,
                        width: segmentWidth,
                        child: child!,
                      ),
                    ],
                  );
                },
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: radius,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );

    if (widget.semanticsLabel == null) {
      return ExcludeSemantics(child: bar);
    }

    return Semantics(
      container: true,
      label: widget.semanticsLabel,
      excludeSemantics: true,
      child: bar,
    );
  }
}
