import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:kinetix_courier/ui/theme/theme.dart';
import 'package:kinetix_courier/ui/widgets/common/kinetix_linear_loader.dart';

class KinetixPullToRefresh extends StatefulWidget {
  const KinetixPullToRefresh({
    required this.onRefresh,
    required this.pullLabel,
    required this.releaseLabel,
    required this.refreshingLabel,
    required this.child,
    super.key,
  });

  final Future<void> Function() onRefresh;
  final String pullLabel;
  final String releaseLabel;
  final String refreshingLabel;
  final Widget child;

  @override
  State<KinetixPullToRefresh> createState() => _KinetixPullToRefreshState();
}

class _KinetixPullToRefreshState extends State<KinetixPullToRefresh> {
  static const double _triggerDistance = 64;
  static const double _maxExtent = 84;
  static const double _refreshingHeight = 52;
  static const double _largeScaleHeight = 68;
  static const Duration _minFeedbackDuration = Duration(milliseconds: 350);

  double _pullExtent = 0;
  int _activePointers = 0;
  bool _dragging = false;
  bool _armed = false;
  bool _refreshing = false;

  void _safeSetState(VoidCallback fn) {
    if (!mounted) {
      return;
    }

    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(fn);
        }
      });

      return;
    }

    setState(fn);
  }

  bool _onScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0) {
      return false;
    }

    if (_refreshing) {
      return false;
    }

    if (notification is ScrollStartNotification) {
      if (notification.dragDetails != null) {
        _dragging = true;
      }
    } else if (notification is ScrollUpdateNotification) {
      if (notification.dragDetails != null) {
        _dragging = true;
        if (notification.metrics.pixels < 0) {
          _updatePull(-notification.metrics.pixels);
        } else if (_pullExtent > 0) {
          _safeSetState(() {
            _pullExtent = 0;
            _armed = false;
          });
        }
      } else if (_dragging) {
        _finishDrag();
      }
    } else if (notification is OverscrollNotification) {
      if (notification.dragDetails != null && notification.overscroll < 0) {
        _dragging = true;
        _updatePull(_pullExtent + (-notification.overscroll * 0.55));
      }
    } else if (notification is UserScrollNotification) {
      if (notification.direction == ScrollDirection.idle && _dragging) {
        _finishDrag();
      }
    } else if (notification is ScrollEndNotification) {
      _finishDrag();
    }

    return false;
  }

  void _finishDrag() {
    _dragging = false;
    if (_armed) {
      unawaited(_triggerRefresh());
    } else if (_pullExtent > 0) {
      _safeSetState(() {
        _pullExtent = 0;
        _armed = false;
      });
    }
  }

  void _updatePull(double rawExtent) {
    final double clamped = min(rawExtent, _maxExtent);
    final bool nowArmed = clamped >= _triggerDistance;
    if (nowArmed && !_armed) {
      unawaited(HapticFeedback.selectionClick());
    }

    if ((clamped - _pullExtent).abs() >= 1 || nowArmed != _armed) {
      _safeSetState(() {
        _pullExtent = clamped;
        _armed = nowArmed;
      });
    }
  }

  Future<void> _triggerRefresh() async {
    if (_refreshing) {
      return;
    }

    _safeSetState(() {
      _refreshing = true;
      _armed = false;
      _pullExtent = _refreshingHeight;
    });

    try {
      await Future.wait<void>(<Future<void>>[
        widget.onRefresh(),
        Future<void>.delayed(_minFeedbackDuration),
      ]);
    } finally {
      _safeSetState(() {
        _refreshing = false;
        _pullExtent = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = context.colorScheme;
    final double scale = MediaQuery.textScalerOf(context).scale(1);
    final double targetHeight = scale >= 1.4
        ? _largeScaleHeight
        : _refreshingHeight;
    final double headerHeight = _refreshing
        ? targetHeight
        : (_pullExtent * 0.78).clamp(0.0, targetHeight);
    final double progress = (_pullExtent / _triggerDistance).clamp(0.0, 1.0);
    final bool showHeader = _refreshing || headerHeight > 2;
    final bool reduced = MediaQuery.disableAnimationsOf(context);
    final Duration settleDuration = reduced
        ? Duration.zero
        : const Duration(milliseconds: 180);

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _activePointers++,
      onPointerUp: (_) {
        _activePointers = max(0, _activePointers - 1);
        if (_activePointers == 0 && _dragging && !_refreshing) {
          _finishDrag();
        }
      },
      onPointerCancel: (_) {
        _activePointers = max(0, _activePointers - 1);
        if (_activePointers == 0 && _dragging && !_refreshing) {
          _finishDrag();
        }
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: _onScrollNotification,
        child: ClipRect(
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              TweenAnimationBuilder<double>(
                tween: Tween<double>(end: _refreshing ? targetHeight : 0.0),
                duration: settleDuration,
                curve: Curves.easeOutCubic,
                builder: (BuildContext context, double offsetY, Widget? child) {
                  return Transform.translate(
                    offset: Offset(0, offsetY),
                    child: child,
                  );
                },
                child: widget.child,
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: AnimatedContainer(
                    duration: _dragging && !_refreshing
                        ? Duration.zero
                        : settleDuration,
                    curve: Curves.easeOutCubic,
                    height: showHeader ? headerHeight : 0,
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLow,
                      border: showHeader
                          ? Border(
                              bottom: BorderSide(color: scheme.outlineVariant),
                            )
                          : null,
                    ),
                    child: showHeader
                        ? OverflowBox(
                            minHeight: targetHeight,
                            maxHeight: targetHeight,
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      if (!_refreshing) ...<Widget>[
                                        ExcludeSemantics(
                                          child: Icon(
                                            _armed
                                                ? Icons.refresh
                                                : Icons.arrow_downward,
                                            size: 15,
                                            color: _armed
                                                ? scheme.primary
                                                : scheme.onSurfaceVariant,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                      Flexible(
                                        child: Text(
                                          _refreshing
                                              ? widget.refreshingLabel
                                              : _armed
                                              ? widget.releaseLabel
                                              : widget.pullLabel,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: context.textTheme.labelMedium
                                              ?.copyWith(
                                                color: _refreshing || _armed
                                                    ? scheme.primary
                                                    : scheme.onSurfaceVariant,
                                                fontWeight:
                                                    _refreshing || _armed
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  if (_refreshing)
                                    KinetixLinearLoader(
                                      width: 120,
                                      height: 3,
                                      semanticsLabel: widget.refreshingLabel,
                                    )
                                  else
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(3),
                                      child: SizedBox(
                                        width: 120,
                                        height: 3,
                                        child: ColoredBox(
                                          color: scheme.surfaceContainerHighest,
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: FractionallySizedBox(
                                              widthFactor: progress,
                                              child: ColoredBox(
                                                color: scheme.primary,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          )
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
