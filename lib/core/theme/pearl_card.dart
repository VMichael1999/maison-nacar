import 'package:material_ui/material_ui.dart';
import 'nacar_tokens.dart';

class PearlCard extends StatefulWidget {
  const PearlCard({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(26)),
    this.padding = const EdgeInsets.fromLTRB(18, 18, 18, 16),
    this.withSheen = false,
    this.onTap,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final bool withSheen;
  final VoidCallback? onTap;

  @override
  State<PearlCard> createState() => _PearlCardState();
}

class _PearlCardState extends State<PearlCard>
    with SingleTickerProviderStateMixin {
  AnimationController? _sheenController;

  @override
  void initState() {
    super.initState();
    if (widget.withSheen) {
      _sheenController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 5500),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ctrl = _sheenController;
    if (ctrl == null) return;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      ctrl.stop();
      ctrl.value = 0;
    } else if (!ctrl.isAnimating) {
      ctrl.repeat();
    }
  }

  @override
  void dispose() {
    _sheenController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    Widget content = Container(
      decoration: BoxDecoration(
        gradient: t.pearl,
        borderRadius: widget.borderRadius,
        border: Border.all(
          color: t.white.withValues(alpha: 0.7),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x305A2832),
            offset: Offset(0, 18),
            blurRadius: 36,
            spreadRadius: -18,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        child: Stack(
          children: [
            Padding(
              padding: widget.padding,
              child: widget.child,
            ),
            if (widget.withSheen &&
                !disableAnimations &&
                _sheenController != null)
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedBuilder(
                    animation: _sheenController!,
                    builder: (context, _) {
                      // 0..0.70 stays at -1.2, 0.70..1.0 sweeps from -1.2 to 1.2
                      final v = _sheenController!.value;
                      final progress = v < 0.70
                          ? 0.0
                          : Curves.easeInOut.transform((v - 0.70) / 0.30);
                      final dx = -1.4 + (2.8 * progress);
                      return FractionalTranslation(
                        translation: Offset(dx, 0),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: const Alignment(-0.8, -0.3),
                              end: const Alignment(0.8, 0.3),
                              stops: const [0.35, 0.50, 0.65],
                              colors: [
                                t.transparent,
                                t.white.withValues(alpha: 0.55),
                                t.transparent,
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (widget.onTap != null) {
      content = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: content,
      );
    }

    return content;
  }
}
