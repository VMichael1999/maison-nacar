import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'nacar_tokens.dart';

class PearlSeal extends StatefulWidget {
  const PearlSeal({
    super.key,
    this.size = 132,
  });

  final double size;

  @override
  State<PearlSeal> createState() => _PearlSealState();
}

class _PearlSealState extends State<PearlSeal> with TickerProviderStateMixin {
  late final AnimationController _turnController;
  late final AnimationController _checkController;

  @override
  void initState() {
    super.initState();
    _turnController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _turnController.stop();
      _checkController.value = 1.0;
    } else {
      if (!_turnController.isAnimating) {
        _turnController.repeat();
      }
      if (!_checkController.isAnimating && _checkController.value == 0) {
        _checkController.forward();
      }
    }
  }

  @override
  void dispose() {
    _turnController.dispose();
    _checkController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final checkProgress = CurvedAnimation(
      parent: _checkController,
      curve: const Interval(0.29, 1.0, curve: Curves.easeOut),
    );

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _turnController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _turnController.value * 2 * math.pi,
                child: child,
              );
            },
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  startAngle: 3.665, // 210 deg
                  endAngle: 3.665 + 2 * math.pi,
                  colors: NacarTokens.pearlSweepColors,
                ),
              ),
            ),
          ),
          Container(
            width: widget.size - 16,
            height: widget.size - 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: t.bg,
            ),
          ),
          AnimatedBuilder(
            animation: checkProgress,
            builder: (context, _) {
              return CustomPaint(
                size: const Size(56, 56),
                painter: _AnimatedCheckPainter(
                  progress: checkProgress.value,
                  color: t.rose,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AnimatedCheckPainter extends CustomPainter {
  const _AnimatedCheckPainter({
    required this.progress,
    required this.color,
  });

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final scale = size.width / 24.0;
    final path = Path()
      ..moveTo(5 * scale, 12.5 * scale)
      ..lineTo(9.5 * scale, 17 * scale)
      ..lineTo(19 * scale, 7.5 * scale);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6 * scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final metric in path.computeMetrics()) {
      final extract = metric.extractPath(0, metric.length * progress);
      canvas.drawPath(extract, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AnimatedCheckPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
