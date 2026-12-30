import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_dots_loader.dart';

class KinetixSlideToConfirm extends StatefulWidget {
  const KinetixSlideToConfirm({
    required this.label,
    required this.onConfirmed,
    this.onSinglePointerTap,
    this.hint,
    this.enabled = true,
    this.busy = false,
    this.busySemanticsLabel,
    this.icon = Icons.double_arrow_rounded,
    super.key,
  });

  final String label;
  final String? hint;
  final bool enabled;
  final bool busy;
  final String? busySemanticsLabel;
  final IconData icon;
  final VoidCallback onConfirmed;
  final VoidCallback? onSinglePointerTap;

  @override
  State<KinetixSlideToConfirm> createState() => _KinetixSlideToConfirmState();
}

class _KinetixSlideToConfirmState extends State<KinetixSlideToConfirm>
    with SingleTickerProviderStateMixin {
  static const double _trackHeight = 56;
  static const double _thumbSize = 48;
  static const double _padding = 4;
  static const double _commitThreshold = 0.80;

  late final AnimationController _resetController;
  double _progress = 0;
  double _resetStart = 0;
  bool _committed = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _resetController =
        new AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 200),
        )..addListener(() {
          setState(() {
            _progress =
                _resetStart *
                (1 - Curves.easeOutCubic.transform(_resetController.value));
          });
        });
  }

  @override
  void didUpdateWidget(covariant KinetixSlideToConfirm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.busy && oldWidget.busy) {
      _committed = false;
      _progress = 0;
    }
    if (!widget.enabled && oldWidget.enabled) {
      _committed = false;
      _progress = 0;
    }
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  bool get _interactive => widget.enabled && !widget.busy && !_committed;

  void _onDragUpdate(DragUpdateDetails details, double maxDrag) {
    if (!_interactive || maxDrag <= 0) {
      return;
    }

    _resetController.stop();
    final double next = (_progress + details.delta.dx / maxDrag).clamp(
      0.0,
      1.0,
    );
    setState(() {
      _progress = next;
    });
  }

  void _onDragEnd(DragEndDetails _) {
    if (!_interactive) {
      return;
    }

    if (_progress >= _commitThreshold) {
      _commit();
    } else {
      _animateReset();
    }
  }

  void _commit() {
    if (!_interactive) {
      return;
    }

    _committed = true;
    setState(() {
      _progress = 1.0;
    });
    unawaited(HapticFeedback.mediumImpact());
    widget.onConfirmed();
  }

  void _handleKeyboardOrTap() {
    if (!_interactive) {
      return;
    }

    final VoidCallback? fallback = widget.onSinglePointerTap;
    if (fallback != null) {
      fallback();

      return;
    }

    _commit();
  }

  void _animateReset() {
    if (MediaQuery.disableAnimationsOf(context)) {
      setState(() {
        _progress = 0;
      });

      return;
    }

    _resetStart = _progress;
    unawaited(_resetController.forward(from: 0));
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final bool active = widget.enabled && !widget.busy;
    final double scale = MediaQuery.textScalerOf(context).scale(1);

    final Color trackBg = active
        ? scheme.primaryContainer
        : scheme.surfaceContainerHigh;
    final Color trackBorder = active ? scheme.primary : scheme.outline;
    final Color labelColor = active
        ? scheme.onPrimaryContainer
        : scheme.onSurfaceVariant;
    final Color thumbBg = active
        ? scheme.primary
        : scheme.surfaceContainerHighest;
    final Color thumbFg = active ? scheme.onPrimary : scheme.onSurfaceVariant;

    return Semantics(
      container: true,
      excludeSemantics: true,
      focusable: active,
      focused: _focused,
      button: true,
      enabled: active,
      label: widget.busy
          ? widget.busySemanticsLabel ?? widget.label
          : widget.label,
      hint: widget.hint,
      onTap: active ? _commit : null,
      child: FocusableActionDetector(
        enabled: active,
        onShowFocusHighlight: (bool focused) {
          if (_focused != focused) {
            setState(() {
              _focused = focused;
            });
          }
        },
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _handleKeyboardOrTap();

              return null;
            },
          ),
        },
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final double width = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : 320.0;
            final double maxDrag = max(
              0.0,
              width - _thumbSize - (_padding * 2),
            );
            final double thumbOffset = _padding + (maxDrag * _progress);

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: active && widget.onSinglePointerTap != null
                  ? widget.onSinglePointerTap
                  : null,
              onHorizontalDragUpdate: active
                  ? (DragUpdateDetails d) => _onDragUpdate(d, maxDrag)
                  : null,
              onHorizontalDragEnd: active ? _onDragEnd : null,
              onHorizontalDragCancel: active ? _animateReset : null,
              child: ClipRRect(
                borderRadius: KinetixShapes.mediumRadius,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: trackBg,
                    borderRadius: KinetixShapes.mediumRadius,
                    border: Border.all(
                      color: trackBorder,
                      width: _focused ? 2.5 : 1.5,
                    ),
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: _trackHeight,
                      minWidth: double.infinity,
                    ),
                    child: widget.busy
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: KinetixDotsLoader(
                                dotSize: 7,
                                spacing: 6,
                                color: scheme.primary,
                              ),
                            ),
                          )
                        : Stack(
                            alignment: Alignment.center,
                            children: <Widget>[
                              if (_progress > 0)
                                Positioned(
                                  left: 0,
                                  top: 0,
                                  bottom: 0,
                                  width: thumbOffset + (_thumbSize * 0.5),
                                  child: ColoredBox(
                                    color: scheme.primary.withValues(
                                      alpha: 0.22,
                                    ),
                                  ),
                                ),
                              Padding(
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                  _thumbSize + 14,
                                  10,
                                  16,
                                  10,
                                ),
                                child: Text(
                                  widget.label,
                                  maxLines: scale >= 1.4 ? 2 : 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: context.textTheme.labelLarge?.copyWith(
                                    color: labelColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Positioned(
                                left: thumbOffset,
                                top: _padding,
                                bottom: _padding,
                                child: Center(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: thumbBg,
                                      borderRadius: KinetixShapes.smallRadius,
                                    ),
                                    child: SizedBox.square(
                                      dimension: _thumbSize,
                                      child: Icon(
                                        widget.icon,
                                        size: 22,
                                        color: thumbFg,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
