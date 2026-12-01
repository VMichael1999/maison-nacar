import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../l10n/l10n_ext.dart';
import '../theme/nacar_tokens.dart';
import '../theme/nacar_typography.dart';
import 'nacar_icon.dart';

enum SlideToConfirmVariant {
  primary,
  danger,
}

enum _SliderPhase {
  idle,
  dragging,
  busy,
  done,
}

class SlideToConfirm extends StatefulWidget {
  const SlideToConfirm({
    super.key,
    required this.label,
    required this.loadingLabel,
    required this.doneLabel,
    this.variant = SlideToConfirmVariant.primary,
    this.loadingDuration = const Duration(milliseconds: 1600),
    this.doneHoldDuration = const Duration(milliseconds: 700),
    this.canStart,
    this.onBlocked,
    this.onTapNudge,
    required this.onConfirm,
    this.shouldAbortBusy,
    this.onAborted,
  });

  final String label;
  final String loadingLabel;
  final String doneLabel;
  final SlideToConfirmVariant variant;
  final Duration loadingDuration;
  final Duration doneHoldDuration;
  final bool Function()? canStart;
  final VoidCallback? onBlocked;
  final VoidCallback? onTapNudge;
  final VoidCallback onConfirm;
  final bool Function()? shouldAbortBusy;
  final VoidCallback? onAborted;

  static const double completionThreshold = 0.82;

  @override
  State<SlideToConfirm> createState() => SlideToConfirmState();
}

class SlideToConfirmState extends State<SlideToConfirm>
    with TickerProviderStateMixin {
  _SliderPhase _phase = _SliderPhase.idle;
  double _dragOffset = 0.0;
  double _maxDrag = 260.0;
  bool _hasMovedSignificantly = false;

  late final AnimationController _returnController;
  late final AnimationController _nudgeController;
  late final AnimationController _shimmerController;
  late final AnimationController _busyController;
  late final AnimationController _doneCheckController;

  double _returnStartOffset = 0.0;
  Timer? _busyTimer;
  Timer? _doneTimer;
  Timer? _blockedTimer;

  @override
  void initState() {
    super.initState();
    _returnController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    )..addListener(() {
        final t = Curves.easeOutBack.transform(_returnController.value);
        setState(() {
          _dragOffset = (_returnStartOffset * (1.0 - t)).clamp(0.0, _maxDrag);
        });
      });

    _nudgeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..addListener(() {
        final v = _nudgeController.value;
        // 0..0.4 -> 0..46px, 0.4..1.0 -> 46..0px
        final px = v < 0.4 ? (v / 0.4) * 46.0 : ((1.0 - v) / 0.6) * 46.0;
        setState(() {
          _dragOffset = px.clamp(0.0, _maxDrag);
        });
      });

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );

    _busyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );

    _doneCheckController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _shimmerController.stop();
    } else if (!_shimmerController.isAnimating) {
      _shimmerController.repeat();
    }
  }

  @override
  void dispose() {
    _busyTimer?.cancel();
    _doneTimer?.cancel();
    _blockedTimer?.cancel();
    _returnController.dispose();
    _nudgeController.dispose();
    _shimmerController.dispose();
    _busyController.dispose();
    _doneCheckController.dispose();
    super.dispose();
  }

  void reset() {
    _busyTimer?.cancel();
    _doneTimer?.cancel();
    _blockedTimer?.cancel();
    _busyController.stop();
    _doneCheckController.value = 0;
    if (!mounted) return;
    setState(() {
      _phase = _SliderPhase.idle;
      _dragOffset = 0.0;
    });
  }

  void _animateBackToStart() {
    _returnStartOffset = _dragOffset;
    _returnController.forward(from: 0.0);
  }

  void _triggerComplete() {
    setState(() {
      _dragOffset = _maxDrag;
    });

    final allowed = widget.canStart?.call() ?? true;
    if (!allowed) {
      _blockedTimer?.cancel();
      _blockedTimer = Timer(const Duration(milliseconds: 260), () {
        if (!mounted) return;
        reset();
        widget.onBlocked?.call();
      });
      return;
    }

    if (widget.loadingDuration == Duration.zero) {
      if (widget.shouldAbortBusy?.call() ?? false) {
        reset();
        widget.onAborted?.call();
        return;
      }
      widget.onConfirm();
      return;
    }

    setState(() {
      _phase = _SliderPhase.busy;
    });
    _busyController.repeat();

    _busyTimer?.cancel();
    _busyTimer = Timer(widget.loadingDuration, () {
      if (!mounted) return;
      _busyController.stop();
      if (widget.shouldAbortBusy?.call() ?? false) {
        reset();
        widget.onAborted?.call();
        return;
      }
      setState(() {
        _phase = _SliderPhase.done;
      });
      _doneCheckController.forward(from: 0.0);
      _doneTimer?.cancel();
      _doneTimer = Timer(widget.doneHoldDuration, () {
        if (!mounted) return;
        widget.onConfirm();
      });
    });
  }

  void _handleTapWithoutDrag() {
    _nudgeController.forward(from: 0.0);
    widget.onTapNudge?.call();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l10n = context.l10n;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final isDanger = widget.variant == SlideToConfirmVariant.danger;

    final Color trackColor;
    final LinearGradient fillGradient;
    final Color knobIconColor;

    if (_phase == _SliderPhase.done) {
      trackColor = isDanger ? t.ink : t.success;
      fillGradient = isDanger
          ? NacarTokens.slideFillDangerDoneGradient
          : NacarTokens.slideFillSuccessGradient;
      knobIconColor = isDanger ? t.ink : t.success;
    } else {
      trackColor = isDanger ? t.danger : t.rose;
      fillGradient = isDanger
          ? NacarTokens.slideFillDangerGradient
          : NacarTokens.slideFillPrimaryGradient;
      knobIconColor = isDanger ? t.danger : t.rose;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth.isFinite &&
                constraints.maxWidth > 0
            ? constraints.maxWidth
            : 360.0;
        _maxDrag = math.max(
          1.0,
          totalWidth - NacarTokens.slideKnobSize - 10.0,
        );
        if (_phase == _SliderPhase.busy || _phase == _SliderPhase.done) {
          _dragOffset = _maxDrag;
        } else {
          _dragOffset = _dragOffset.clamp(0.0, _maxDrag);
        }
        final progress = (_dragOffset / _maxDrag).clamp(0.0, 1.0);

        return Semantics(
          button: true,
          label: l10n.slideSemanticsHint(widget.label),
          onTap: () {
            if (_phase == _SliderPhase.idle) {
              _triggerComplete();
            }
          },
          child: Focus(
            onKeyEvent: (node, event) {
              if (event is KeyDownEvent && _phase == _SliderPhase.idle) {
                if (event.logicalKey == LogicalKeyboardKey.enter ||
                    event.logicalKey == LogicalKeyboardKey.space ||
                    event.logicalKey == LogicalKeyboardKey.arrowRight ||
                    event.logicalKey == LogicalKeyboardKey.end) {
                  _triggerComplete();
                  return KeyEventResult.handled;
                }
              }
              return KeyEventResult.ignored;
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (_phase == _SliderPhase.idle) {
                  _handleTapWithoutDrag();
                }
              },
              onHorizontalDragStart: (_) {
                if (_phase != _SliderPhase.idle) return;
                _returnController.stop();
                _nudgeController.stop();
                _hasMovedSignificantly = false;
                setState(() {
                  _phase = _SliderPhase.dragging;
                });
              },
              onHorizontalDragUpdate: (details) {
                if (_phase != _SliderPhase.dragging) return;
                final next = (_dragOffset + details.delta.dx).clamp(
                  0.0,
                  _maxDrag,
                );
                if (next > 4.0) {
                  _hasMovedSignificantly = true;
                }
                setState(() {
                  _dragOffset = next;
                });
              },
              onHorizontalDragEnd: (_) {
                if (_phase != _SliderPhase.dragging) return;
                final ratio = _dragOffset / _maxDrag;
                if (ratio >= SlideToConfirm.completionThreshold) {
                  _triggerComplete();
                } else {
                  setState(() {
                    _phase = _SliderPhase.idle;
                  });
                  if (!_hasMovedSignificantly) {
                    _handleTapWithoutDrag();
                  } else {
                    _animateBackToStart();
                  }
                }
              },
              child: Container(
                height: NacarTokens.slideTrackHeight,
                decoration: BoxDecoration(
                  color: trackColor,
                  borderRadius: BorderRadius.circular(31),
                  boxShadow: isDanger
                      ? NacarTokens.dangerButtonShadow
                      : NacarTokens.primaryButtonShadow,
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    // Trail fill
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: _dragOffset + NacarTokens.slideTrackHeight,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: fillGradient,
                          borderRadius: BorderRadius.circular(31),
                        ),
                      ),
                    ),

                    // Busy pearl sheen
                    if (_phase == _SliderPhase.busy && !disableAnimations)
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: _busyController,
                          builder: (context, _) {
                            final dx = 1.2 - 2.4 * _busyController.value;
                            return FractionalTranslation(
                              translation: Offset(dx, 0),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    stops: const [0.30, 0.50, 0.70],
                                    colors: [
                                      t.transparent,
                                      t.white.withValues(alpha: 0.32),
                                      t.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                    // Center label
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 40, right: 16),
                        child: Center(
                          child: _buildLabelContent(
                            t: t,
                            progress: progress,
                            disableAnimations: disableAnimations,
                          ),
                        ),
                      ),
                    ),

                    // Double chevrons on the right
                    if (_phase == _SliderPhase.idle ||
                        _phase == _SliderPhase.dragging)
                      Positioned(
                        right: 16,
                        top: 0,
                        bottom: 0,
                        child: Opacity(
                          opacity: (0.55 - progress).clamp(0.0, 0.55),
                          child: AnimatedBuilder(
                            animation: _shimmerController,
                            builder: (context, child) {
                              final nudge = disableAnimations
                                  ? 0.0
                                  : math.sin(
                                        _shimmerController.value * 2 * math.pi,
                                      ) *
                                      2.0 +
                                      2.0;
                              return Transform.translate(
                                offset: Offset(nudge, 0),
                                child: child,
                              );
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                NacarIcon('i-chev', size: 18, color: t.white),
                                Transform.translate(
                                  offset: const Offset(-9, 0),
                                  child: Opacity(
                                    opacity: 0.6,
                                    child: NacarIcon(
                                      'i-chev',
                                      size: 18,
                                      color: t.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                    // Draggable Knob
                    Positioned(
                      left: 5 + _dragOffset,
                      top: 5,
                      child: Container(
                        width: NacarTokens.slideKnobSize,
                        height: NacarTokens.slideKnobSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: t.white,
                          boxShadow: [
                            BoxShadow(
                              color: t.ink.withValues(alpha: 0.35),
                              offset: const Offset(0, 6),
                              blurRadius: 14,
                              spreadRadius: -4,
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: _buildKnobIcon(knobIconColor),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLabelContent({
    required NacarTokens t,
    required double progress,
    required bool disableAnimations,
  }) {
    if (_phase == _SliderPhase.busy) {
      return Text(
        widget.loadingLabel,
        style: NacarTypography.jost(
          size: 16,
          weight: FontWeight.w500,
          color: t.white,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    if (_phase == _SliderPhase.done) {
      return Text(
        widget.doneLabel,
        style: NacarTypography.jost(
          size: 16,
          weight: FontWeight.w500,
          color: t.white,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    final opacity = (1.0 - progress * 1.6).clamp(0.0, 1.0);
    final labelWidget = Text(
      widget.label,
      style: NacarTypography.jost(
        size: 16,
        weight: FontWeight.w500,
        color: t.white,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );

    if (disableAnimations) {
      return Opacity(opacity: opacity, child: labelWidget);
    }

    return Opacity(
      opacity: opacity,
      child: AnimatedBuilder(
        animation: _shimmerController,
        builder: (context, child) {
          final slide = _shimmerController.value * 2.0 - 0.5;
          return ShaderMask(
            shaderCallback: (bounds) {
              return LinearGradient(
                begin: Alignment(slide - 0.6, 0),
                end: Alignment(slide + 0.6, 0),
                colors: [
                  t.white.withValues(alpha: 0.65),
                  t.white,
                  t.white.withValues(alpha: 0.65),
                ],
              ).createShader(bounds);
            },
            child: child,
          );
        },
        child: labelWidget,
      ),
    );
  }

  Widget _buildKnobIcon(Color color) {
    if (_phase == _SliderPhase.busy) {
      return AnimatedBuilder(
        animation: _busyController,
        builder: (context, _) {
          return Transform.rotate(
            angle: _busyController.value * 2 * math.pi,
            child: CustomPaint(
              size: const Size(28, 28),
              painter: _KnobSpinnerPainter(
                color: color,
                phase: _busyController.value,
              ),
            ),
          );
        },
      );
    }
    if (_phase == _SliderPhase.done) {
      return NacarIcon(
        'i-check',
        size: 24,
        color: color,
      );
    }
    return NacarIcon(
      'arrow_right',
      size: 24,
      color: color,
    );
  }
}

class _KnobSpinnerPainter extends CustomPainter {
  const _KnobSpinnerPainter({
    required this.color,
    required this.phase,
  });

  final Color color;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final sweep = (0.3 + 0.5 * math.sin(phase * math.pi)) * 2 * math.pi;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromLTWH(2, 2, size.width - 4, size.height - 4),
      0,
      sweep,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _KnobSpinnerPainter oldDelegate) {
    return oldDelegate.phase != phase || oldDelegate.color != color;
  }
}
