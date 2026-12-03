import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart' show PaletteX;
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/metal.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../../../../data/models/asset_quote_model.dart';
import '../../../../data/models/history_point_model.dart';
import '../../../../l10n/app_localizations.dart';

// Cartão desenhado neste tamanho-base e escalado inteiro (texto incluso)
// para a largura que o layout pedir.
const _cardW = 212.0;
const _cardH = 268.0;
const _maxSpacing = 300.0;

/// Quantos cartões aparecem e o tamanho de cada um. A tela comporta 1
/// (celular), 3 ou 5 cartões.
/// [fit]: todos os ativos cabem na tela (poucos ativos ou tela grande): ficam
/// lado a lado, todos em foco e do mesmo tamanho, sem carrossel.
/// Senão é carrossel em laço com um no centro: [visible] é ímpar e os vizinhos
/// só espiam nas bordas quando sobram ao menos dois ativos fora da janela,
/// assim nenhum cartão aparece repetido.
@visibleForTesting
({bool fit, int visible, double spacing, double strip, bool peek})
carouselLayout(double width, int n) {
  final byWidth = width < 640 ? 1 : (width < 1000 ? 3 : 5);
  // Com mais de um cartão, a faixa respeita a margem de 20 px da página.
  if (byWidth > 1) width -= 40;
  if (n <= byWidth) {
    final spacing = math.min(width / math.max(n, 1), _maxSpacing);
    return (
      fit: true,
      visible: n,
      spacing: spacing,
      strip: spacing * n,
      peek: false,
    );
  }
  final byCount = n.isOdd ? n : n - 1;
  final visible = math.max(1, math.min(byWidth, byCount));
  final peek = n < visible + 2 ? 0.0 : (visible == 1 ? 0.98 : 0.6);
  final slots = visible + peek;
  final spacing = math.min(width / slots, _maxSpacing);
  return (
    fit: false,
    visible: visible,
    spacing: spacing,
    strip: spacing * slots,
    peek: peek > 0,
  );
}

/// Recorta só nas laterais: sombra e elevação do cartão podem passar em cima
/// e embaixo.
double _shrink(num a) => 1 - math.min(a, 1.5) * 0.13;

/// Distância do centro do cartão que está a [a] páginas do foco, para que o
/// vão entre cartões vizinhos (já encolhidos) seja sempre o mesmo: 5% do passo.
@visibleForTesting
double carouselCentre(double a, double w, double spacing) =>
    _centre(a, w, spacing);

double _centre(double a, double w, double spacing) {
  final gap = spacing * 0.05;
  double step(int k) => w * (_shrink(k) + _shrink(k + 1)) / 2 + gap;
  var x = 0.0;
  var k = 0;
  for (; k + 1 <= a; k++) {
    x += step(k);
  }
  return x + (a - k) * step(k);
}

class _SideClip extends CustomClipper<Rect> {
  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, -200, size.width, size.height + 200);

  @override
  bool shouldReclip(_SideClip old) => false;
}

/// Carrossel horizontal infinito de cartões de metal. Para sempre com um
/// cartão no centro; tocar num lateral traz ele ao centro, tocar no do
/// centro abre o ativo.
class AssetCarousel extends StatefulWidget {
  final List<AssetQuoteModel> quotes;
  final Map<String, List<HistoryPointModel>> history;
  final bool refreshing;
  final ValueChanged<AssetQuoteModel> onOpen;
  final VoidCallback onSeeAll;

  const AssetCarousel({
    super.key,
    required this.quotes,
    required this.history,
    required this.onOpen,
    required this.onSeeAll,
    this.refreshing = false,
  });

  @override
  State<AssetCarousel> createState() => _AssetCarouselState();
}

class _AssetCarouselState extends State<AssetCarousel> {
  PageController? _ctrl;
  (double, int)? _key;
  int _page = 0;

  int get _n => widget.quotes.length;

  PageController _controllerFor(double strip, double spacing) {
    final key = (strip, _n);
    if (_ctrl != null && key == _key) return _ctrl!;
    final keep = _ctrl?.hasClients == true ? _ctrl!.page!.round() % _n : null;
    _ctrl?.dispose();
    _key = key;
    _page = _n * 1000 + (keep ?? 0);
    _ctrl = PageController(
      viewportFraction: math.min(1, spacing / strip),
      initialPage: _page,
    );
    return _ctrl!;
  }

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    return LayoutBuilder(
      builder: (context, c) {
        final lay = carouselLayout(c.maxWidth, _n);
        final current = _n == 0 ? 0 : _page % _n;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            l10n.yourAssets,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (widget.refreshing) ...[
                          const SizedBox(width: 10),
                          SizedBox.square(
                            dimension: 13,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: p.textMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (!lay.fit)
                    Text(
                      l10n.positionOf(current + 1, _n),
                      style: TextStyle(
                        color: p.textMuted,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        fontFeatures: AppTheme.tabular,
                      ),
                    ),
                  TextButton(
                    onPressed: widget.onSeeAll,
                    child: Text(l10n.seeAll),
                  ),
                ],
              ),
            ),
            if (lay.fit)
              _FitRow(
                quotes: widget.quotes,
                history: widget.history,
                spacing: lay.spacing,
                onOpen: widget.onOpen,
              )
            else
              _carousel(lay.strip, lay.spacing, lay.peek),
            if (_n > 1 && !lay.fit)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _n; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      margin: const EdgeInsets.symmetric(horizontal: 2.5),
                      width: i == current ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == current ? p.brand : p.border,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _carousel(double strip, double spacing, bool peek) {
    final ctrl = _controllerFor(strip, spacing);
    final scale = spacing * 1.02 / _cardW;
    return Center(
      child: SizedBox(
        width: strip,
        child: ClipRect(
          clipper: _SideClip(),
          child: ShaderMask(
            shaderCallback: (r) => LinearGradient(
              colors: const [
                Colors.transparent,
                Colors.white,
                Colors.white,
                Colors.transparent,
              ],
              // Esmaece só o que espia; cartões inteiros não.
              stops: peek ? const [0, 0.07, 0.93, 1] : const [0, 0, 1, 1],
            ).createShader(r),
            blendMode: BlendMode.dstIn,
            child: SizedBox(
              height: (_cardH + 44) * scale,
              child: PageView.builder(
                controller: ctrl,
                clipBehavior: Clip.none,
                itemCount: null,
                onPageChanged: (i) {
                  HapticFeedback.selectionClick();
                  setState(() => _page = i);
                },
                itemBuilder: (context, i) {
                  final q = widget.quotes[i % _n];
                  return AnimatedBuilder(
                    animation: ctrl,
                    builder: (context, _) {
                      final page =
                          ctrl.hasClients && ctrl.position.haveDimensions
                          ? ctrl.page!
                          : ctrl.initialPage.toDouble();
                      final o = i - page;
                      final a = o.abs();
                      final dx =
                          o.sign *
                          (_centre(a, _cardW * scale, spacing) - a * spacing);
                      return OverflowBox(
                        maxWidth: _cardW * scale,
                        minWidth: _cardW * scale,
                        child: Transform.translate(
                          offset: Offset(dx, (math.min(a, 1) - 1) * 6 * scale),
                          child: Transform.scale(
                            scale: 1 - math.min(a, 1.5) * 0.13,
                            child: GestureDetector(
                              onTap: () {
                                if (a < 0.5) {
                                  HapticFeedback.selectionClick();
                                  widget.onOpen(q);
                                } else {
                                  ctrl.animateToPage(
                                    i,
                                    duration: const Duration(milliseconds: 380),
                                    curve: Curves.easeOutCubic,
                                  );
                                }
                              },
                              child: SizedBox(
                                width: _cardW * scale,
                                height: _cardH * scale,
                                child: FittedBox(
                                  child: _MetalAssetCard(
                                    quote: q,
                                    history: widget.history[q.ticker],
                                    bandShift: o,
                                    dim: math.min(a, 1.5) * 0.2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Poucos ativos ou tela grande: todos lado a lado, mesmo tamanho, em foco.
class _FitRow extends StatelessWidget {
  final List<AssetQuoteModel> quotes;
  final Map<String, List<HistoryPointModel>> history;
  final double spacing;
  final ValueChanged<AssetQuoteModel> onOpen;
  const _FitRow({
    required this.quotes,
    required this.history,
    required this.spacing,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    const gap = 16.0;
    final w = spacing - gap;
    final scale = w / _cardW;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 22 * scale),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final q in quotes)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: gap / 2),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  onOpen(q);
                },
                child: SizedBox(
                  width: w,
                  height: _cardH * scale,
                  child: FittedBox(
                    child: _MetalAssetCard(
                      quote: q,
                      history: history[q.ticker],
                      bandShift: 0,
                      dim: 0,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MetalAssetCard extends StatelessWidget {
  final AssetQuoteModel quote;
  final List<HistoryPointModel>? history;
  final double bandShift;
  final double dim;

  const _MetalAssetCard({
    required this.quote,
    required this.history,
    required this.bandShift,
    required this.dim,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final m = context.palette.asset;
    final dir = Formatters.trendOf(quote.changePercent, quote.direction);
    final color = dir == 'up'
        ? m.gain
        : dir == 'flat'
        ? m.muted
        : m.loss;
    final pct = quote.changePercent == null
        ? '—'
        : Formatters.percent(quote.changePercent!);

    final card = SizedBox(
      width: _cardW,
      height: _cardH,
      child: MetalSurface(
        style: m,
        radius: 26,
        raised: true,
        bandShift: bandShift,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AssetAvatar(
                  ticker: quote.ticker,
                  iconUrl: quote.iconUrl,
                  size: 36,
                ),
                const SizedBox(width: 8),
                Text(
                  quote.currency,
                  style: TextStyle(
                    color: m.muted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withValues(alpha: 0.35),
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 7),
                Text(
                  pct,
                  style: TextStyle(
                    color: m.ink,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    fontFeatures: AppTheme.tabular,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 56,
              width: double.infinity,
              child: CustomPaint(
                painter: _GlowLine(
                  (history ?? const []).map((h) => h.close).toList(),
                  color,
                ),
              ),
            ),
            const Spacer(),
            Text(
              quote.ticker,
              style: TextStyle(
                color: m.ink,
                fontSize: 25,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
                height: 1.1,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              quote.name,
              style: TextStyle(
                color: m.muted,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.priceNow,
                        style: TextStyle(
                          color: m.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          Formatters.currency(quote.priceUsd, quote.currency),
                          style: TextStyle(
                            color: m.ink,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            fontFeatures: AppTheme.tabular,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _TrendTile(dir: dir, color: color),
              ],
            ),
          ],
        ),
      ),
    );
    if (dim <= 0.005) return card;
    return Stack(
      children: [
        card,
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: dim),
                borderRadius: BorderRadius.circular(26),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TrendTile extends StatelessWidget {
  final String dir;
  final Color color;
  const _TrendTile({required this.dir, required this.color});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: p.isDark
              ? const [Color(0xFF3B404B), Color(0xFF262A32)]
              : const [Colors.white, Color(0xFFE9EBEF)],
        ),
        border: Border.all(color: p.asset.boxLine),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.5 : 0.18),
            blurRadius: 10,
            offset: const Offset(0, 5),
            spreadRadius: -5,
          ),
        ],
      ),
      child: Icon(
        dir == 'up'
            ? Icons.trending_up_rounded
            : dir == 'flat'
            ? Icons.trending_flat_rounded
            : Icons.trending_down_rounded,
        color: color,
        size: 20,
      ),
    );
  }
}

/// Linha do gráfico com brilho, sem eixos nem preenchimento.
class _GlowLine extends CustomPainter {
  final List<double> values;
  final Color color;
  _GlowLine(this.values, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final lo = values.reduce(math.min), hi = values.reduce(math.max);
    final span = hi - lo == 0 ? 1 : hi - lo;
    const pad = 6.0;
    // Sangra 16 px para os lados: a linha encosta nas bordas do cartão.
    final w = size.width + 32;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = -16 + i / (values.length - 1) * w;
      final y = pad + (1 - (values[i] - lo) / span) * (size.height - pad * 2);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_GlowLine old) =>
      old.color != color || !identical(old.values, values);
}
