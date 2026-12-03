import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Placa de metal escovado: corpo em gradiente, reflexo no topo, grão,
/// faixa de luz diagonal e borda polida. [raised] dá espessura (efeito 3D).
///
/// [bandShift] desloca a faixa de luz (ex.: posição no carrossel), para o
/// reflexo "andar" sobre o metal sem animação própria.
class MetalSurface extends StatelessWidget {
  final MetalStyle style;
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double bandShift;
  final bool raised;
  final List<Color>? rim;
  final double rimWidth;

  const MetalSurface({
    super.key,
    required this.style,
    required this.child,
    this.radius = 24,
    this.padding = const EdgeInsets.all(16),
    this.bandShift = 0,
    this.raised = false,
    this.rim,
    this.rimWidth = 1.2,
  });

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    final c = (0.46 - bandShift * 0.22).clamp(0.12, 0.84);
    final white = Colors.white;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          if (raised) ...[
            BoxShadow(color: style.edge, offset: const Offset(0, 4)),
            BoxShadow(
              color: style.shadow.withValues(alpha: 0.35),
              offset: const Offset(0, 6),
              blurRadius: 4,
            ),
          ],
          BoxShadow(
            color: style.shadow,
            offset: Offset(0, raised ? 26 : 18),
            blurRadius: raised ? 38 : 32,
            spreadRadius: -18,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: style.body,
                    stops: const [0, 0.55, 1],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(-0.5, -1.25),
                    radius: 1.05,
                    colors: [style.glow, style.glow.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(painter: _GrainPainter(style.grain)),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: const Alignment(-1, -0.55),
                    end: const Alignment(1, 0.55),
                    colors: [
                      white.withValues(alpha: 0),
                      white.withValues(alpha: style.band),
                      white.withValues(alpha: style.band * 0.25),
                      white.withValues(alpha: 0),
                    ],
                    stops: [c - 0.1, c, c + 0.06, c + 0.15],
                  ),
                ),
              ),
            ),
            if (raised)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 30,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        style.edge.withValues(alpha: 0),
                        style.edge.withValues(alpha: 0.45),
                      ],
                    ),
                  ),
                ),
              ),
            Padding(padding: padding, child: child),
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _RimPainter(rim ?? style.rim, radius, rimWidth),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Riscos horizontais finos e aleatórios (fixos): textura de metal escovado.
class _GrainPainter extends CustomPainter {
  final double opacity;
  _GrainPainter(this.opacity);

  @override
  void paint(Canvas canvas, Size size) {
    if (opacity <= 0) return;
    final rnd = math.Random(7);
    final paint = Paint()..strokeWidth = 1;
    for (var y = 0.0; y < size.height; y += 1.6) {
      final a = rnd.nextDouble() * opacity;
      paint.color = (rnd.nextBool() ? Colors.white : Colors.black).withValues(
        alpha: a,
      );
      final x0 = rnd.nextDouble() * size.width * 0.4;
      final x1 = x0 + size.width * (0.4 + rnd.nextDouble() * 0.8);
      canvas.drawLine(Offset(x0, y), Offset(x1, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GrainPainter old) => old.opacity != opacity;
}

/// Borda polida: traço em gradiente em volta do cartão.
class _RimPainter extends CustomPainter {
  final List<Color> colors;
  final double radius;
  final double width;
  _RimPainter(this.colors, this.radius, this.width);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors,
      ).createShader(rect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect.deflate(width / 2),
        Radius.circular(radius - width / 2),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(_RimPainter old) =>
      old.colors != colors || old.width != width || old.radius != radius;
}

/// Caixinha interna das placas (estatísticas, campos).
class MetalBox extends StatelessWidget {
  final MetalStyle style;
  final Widget child;
  final EdgeInsetsGeometry padding;
  const MetalBox({
    super.key,
    required this.style,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(11, 9, 11, 9),
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: style.box,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: style.boxLine),
    ),
    child: child,
  );
}

/// Ícone próprio do assistente: balão de conversa com uma estrela.
class AssistantIcon extends StatelessWidget {
  final double size;
  final Color? color;
  const AssistantIcon({super.key, this.size = 24, this.color});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: _AssistantPainter(color ?? IconTheme.of(context).color!),
    ),
  );
}

class _AssistantPainter extends CustomPainter {
  final Color color;
  _AssistantPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.scale(s);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final bubble = Path()
      ..moveTo(6, 3.5)
      ..lineTo(18, 3.5)
      ..arcToPoint(const Offset(21.5, 7), radius: const Radius.circular(3.5))
      ..lineTo(21.5, 14.5)
      ..arcToPoint(const Offset(18, 18), radius: const Radius.circular(3.5))
      ..lineTo(13, 18)
      ..lineTo(8.5, 21.2)
      ..lineTo(8.5, 18)
      ..lineTo(6, 18)
      ..arcToPoint(const Offset(2.5, 14.5), radius: const Radius.circular(3.5))
      ..lineTo(2.5, 7)
      ..arcToPoint(const Offset(6, 3.5), radius: const Radius.circular(3.5))
      ..close();
    canvas.drawPath(bubble, stroke);
    final star = Path()
      ..moveTo(12, 6.8)
      ..lineTo(13.25, 9.25)
      ..lineTo(15.7, 10.5)
      ..lineTo(13.25, 11.75)
      ..lineTo(12, 14.2)
      ..lineTo(10.75, 11.75)
      ..lineTo(8.3, 10.5)
      ..lineTo(10.75, 9.25)
      ..close();
    canvas.drawPath(star, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_AssistantPainter old) => old.color != color;
}
