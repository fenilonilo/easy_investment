import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Cartão que inclina seguindo o ponteiro/dedo (com reflexo) e vira em 3D.
/// [tapToFlip] vira ao tocar em qualquer ponto; sem ele, os lados chamam
/// `FlipCard.of(context)?.toggle()` nos próprios botões.
class FlipCard extends StatefulWidget {
  final Widget front;
  final Widget back;
  final double height;
  final double maxWidth;
  final double radius;
  final bool tapToFlip;
  final String? semanticLabel;

  const FlipCard({
    super.key,
    required this.front,
    required this.back,
    required this.height,
    this.maxWidth = 360,
    this.radius = 28,
    this.tapToFlip = true,
    this.semanticLabel,
  });

  static FlipCardState? of(BuildContext context) =>
      context.findAncestorStateOfType<FlipCardState>();

  @override
  State<FlipCard> createState() => FlipCardState();
}

class FlipCardState extends State<FlipCard>
    with SingleTickerProviderStateMixin {
  late final _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );
  Offset _tilt = Offset.zero; // -1..1 em cada eixo
  bool _hover = false;
  bool _back = false;

  bool get isBack => _back;

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  void _aim(Offset local, Size size) => setState(() {
    _hover = true;
    _tilt = Offset(
      (local.dx / size.width * 2 - 1).clamp(-1, 1),
      (local.dy / size.height * 2 - 1).clamp(-1, 1),
    );
  });

  void _rest() => setState(() {
    _hover = false;
    _tilt = Offset.zero;
  });

  void toggle() {
    HapticFeedback.lightImpact();
    setState(() => _back = !_back);
    _back ? _flip.forward() : _flip.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = math.min(c.maxWidth - 40, widget.maxWidth);
        final size = Size(w, widget.height);
        return Center(
          child: Semantics(
            button: widget.tapToFlip,
            label: widget.semanticLabel,
            child: MouseRegion(
              onHover: (e) => _aim(e.localPosition, size),
              onExit: (_) => _rest(),
              child: Listener(
                onPointerMove: (e) {
                  if (e.kind == PointerDeviceKind.touch) {
                    _aim(e.localPosition, size);
                  }
                },
                onPointerUp: (e) {
                  if (e.kind == PointerDeviceKind.touch) _rest();
                },
                child: GestureDetector(
                  // Opaco: a ponta dos cantos arredondados também vira.
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.tapToFlip ? toggle : null,
                  child: TweenAnimationBuilder<Offset>(
                    tween: Tween(end: _tilt),
                    duration: const Duration(milliseconds: 160),
                    curve: Curves.easeOut,
                    builder: (context, tilt, _) => AnimatedBuilder(
                      animation: _flip,
                      builder: (context, _) {
                        final t = Curves.easeOutBack.transform(_flip.value);
                        final angle = t * math.pi;
                        final showBack = angle > math.pi / 2;
                        const tiltRad = 9 * math.pi / 180;
                        final m = Matrix4.identity()
                          ..setEntry(3, 2, 0.0011)
                          ..rotateX(-tilt.dy * tiltRad)
                          ..rotateY(
                            angle + tilt.dx * tiltRad * (showBack ? -1 : 1),
                          );
                        return Transform(
                          alignment: Alignment.center,
                          transform: m,
                          child: SizedBox.fromSize(
                            size: size,
                            child: showBack
                                ? Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.rotationY(math.pi),
                                    child: _Glare(
                                      on: _hover,
                                      at: Offset(-tilt.dx, tilt.dy),
                                      radius: widget.radius,
                                      child: widget.back,
                                    ),
                                  )
                                : _Glare(
                                    on: _hover,
                                    at: tilt,
                                    radius: widget.radius,
                                    child: widget.front,
                                  ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Reflexo de luz que segue o ponteiro.
class _Glare extends StatelessWidget {
  final bool on;
  final Offset at;
  final double radius;
  final Widget child;
  const _Glare({
    required this.on,
    required this.at,
    required this.radius,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      child,
      IgnorePointer(
        child: AnimatedOpacity(
          opacity: on ? 1 : 0,
          duration: const Duration(milliseconds: 300),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(at.dx, at.dy),
                  radius: 0.9,
                  colors: [
                    Colors.white.withValues(alpha: 0.2),
                    Colors.white.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
