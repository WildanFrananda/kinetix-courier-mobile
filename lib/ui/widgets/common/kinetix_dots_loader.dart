import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';

class KinetixDotsLoader extends StatefulWidget {
  const KinetixDotsLoader({
    this.dotSize = 6,
    this.spacing = 5,
    this.color,
    this.semanticsLabel,
    super.key,
  });

  final double dotSize;
  final double spacing;
  final Color? color;
  final String? semanticsLabel;

  @override
  State<KinetixDotsLoader> createState() => _KinetixDotsLoaderState();
}

class _KinetixDotsLoaderState extends State<KinetixDotsLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = new AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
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

  double _phaseValue(int index, double progress) {
    final double shifted = (progress - (index * 0.18)) % 1.0;
    final double wave = sin(shifted * pi * 2);

    return (wave + 1) / 2;
  }

  @override
  Widget build(BuildContext context) {
    final Color baseColor =
        widget.color ??
        IconTheme.of(context).color ??
        context.colorScheme.primary;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    final BorderRadius radius = BorderRadius.circular(widget.dotSize * 0.35);

    final Widget dots = reduced
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (int i = 0; i < 3; i++) ...<Widget>[
                if (i > 0) SizedBox(width: widget.spacing),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: baseColor.withValues(alpha: i == 1 ? 1.0 : 0.45),
                    borderRadius: radius,
                  ),
                  child: SizedBox.square(dimension: widget.dotSize),
                ),
              ],
            ],
          )
        : AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? _) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  for (int i = 0; i < 3; i++) ...<Widget>[
                    if (i > 0) SizedBox(width: widget.spacing),
                    Builder(
                      builder: (BuildContext _) {
                        final double pulse = _phaseValue(i, _controller.value);
                        final double opacity = 0.28 + (pulse * 0.72);
                        final double scale = 0.78 + (pulse * 0.28);

                        return Transform.scale(
                          scale: scale,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: baseColor.withValues(alpha: opacity),
                              borderRadius: radius,
                            ),
                            child: SizedBox.square(dimension: widget.dotSize),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              );
            },
          );

    if (widget.semanticsLabel == null) {
      return ExcludeSemantics(child: dots);
    }

    return Semantics(
      container: true,
      label: widget.semanticsLabel,
      excludeSemantics: true,
      child: dots,
    );
  }
}
