import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/kinetix_shapes.dart';
import 'package:kinetix_courier/ui/theme/kinetix_theme.dart';

class KinetixSkeletonBox extends StatefulWidget {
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
  State<KinetixSkeletonBox> createState() => _KinetixSkeletonBoxState();
}

class _KinetixSkeletonBoxState extends State<KinetixSkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = new AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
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
    final Color base = scheme.surfaceContainerHighest;
    final Color highlight = Color.lerp(
      base,
      scheme.surfaceContainerLow,
      scheme.brightness == Brightness.dark ? 0.55 : 0.72,
    )!;

    if (reduced) {
      return ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: base,
            borderRadius: widget.borderRadius,
          ),
          child: SizedBox(width: widget.width, height: widget.height),
        ),
      );
    }

    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (BuildContext context, Widget? _) {
          final double slide = (_controller.value * 3.0) - 1.5;

          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: widget.borderRadius,
              gradient: LinearGradient(
                begin: Alignment(slide - 0.8, 0),
                end: Alignment(slide + 0.8, 0),
                colors: <Color>[base, highlight, base],
                stops: const <double>[0.1, 0.5, 0.9],
              ),
            ),
            child: SizedBox(width: widget.width, height: widget.height),
          );
        },
      ),
    );
  }
}
