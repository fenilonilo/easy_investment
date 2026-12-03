import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart' show PaletteX;
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../../../../data/models/asset_quote_model.dart';
import '../../../../data/models/history_point_model.dart';
import '../../../../l10n/app_localizations.dart';

/// Gráfico de preço com seletor de período (tela de detalhe do ativo).
/// A cor segue a variação do PERÍODO exibido (primeiro x último ponto).
class HistoricalChartCard extends StatelessWidget {
  final AssetQuoteModel quote;

  /// null = falha ao carregar o histórico deste ativo.
  final List<HistoryPointModel>? history;
  final bool loading;
  final String selectedPeriod;
  final List<String> periods;
  final void Function(String) onPeriodChanged;

  const HistoricalChartCard({
    super.key,
    required this.quote,
    required this.history,
    required this.selectedPeriod,
    required this.periods,
    required this.onPeriodChanged,
    this.loading = false,
  });

  static String periodLabel(AppLocalizations l10n, String p) => switch (p) {
    '1D' => l10n.period1D,
    '1W' => l10n.period1W,
    '1M' => l10n.period1M,
    '1Y' => l10n.period1Y,
    'ALL' => l10n.periodAll,
    _ => p,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final points = history ?? const <HistoryPointModel>[];
    final enough = points.length >= 2;

    final change = enough && points.first.close != 0
        ? (points.last.close - points.first.close) / points.first.close * 100
        : null;
    // Sem pontos suficientes, a cor cai na direção do dia informada pela API.
    final dir = change == null
        ? Formatters.directionLabel(quote.direction)
        : Formatters.trendOf(change, quote.direction);
    final color = p.trend(dir);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              ChangePill(changePercent: change, direction: quote.direction),
              const SizedBox(width: 8),
              Text(
                selectedPeriod == '1D' ? l10n.today : l10n.inPeriod,
                style: TextStyle(color: p.textMuted, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: loading && history == null
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: ShimmerBox(height: 220, radius: 16),
                )
              : !enough
              ? Center(
                  child: Text(
                    history == null ? l10n.chartError : l10n.noData,
                    style: TextStyle(color: p.textMuted),
                  ),
                )
              : _Chart(points: points, color: color, quote: quote),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              for (final per in periods)
                Expanded(
                  child: _PeriodButton(
                    label: periodLabel(l10n, per),
                    selected: per == selectedPeriod,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onPeriodChanged(per);
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PeriodButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PeriodButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Material(
        color: selected ? p.brand.withValues(alpha: 0.14) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: selected ? p.brand : p.textMuted,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Chart extends StatelessWidget {
  final List<HistoryPointModel> points;
  final Color color;
  final AssetQuoteModel quote;

  const _Chart({
    required this.points,
    required this.color,
    required this.quote,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final spots = [
      for (var i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].close),
    ];
    final ys = spots.map((s) => s.y);
    final minY = ys.reduce((a, b) => a < b ? a : b);
    final maxY = ys.reduce((a, b) => a > b ? a : b);
    final pad = (maxY - minY) == 0
        ? (maxY.abs() * 0.01 + 1)
        : (maxY - minY) * 0.12;

    return Padding(
      padding: const EdgeInsets.only(left: 14, right: 4),
      child: LineChart(
        LineChartData(
          minY: minY - pad,
          maxY: maxY + pad,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: ((maxY - minY) == 0 ? 1 : (maxY - minY)) / 3,
            getDrawingHorizontalLine: (_) => FlLine(
              color: p.border.withValues(alpha: 0.6),
              strokeWidth: 1,
              dashArray: [4, 4],
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 64,
                minIncluded: false,
                maxIncluded: false,
                interval: ((maxY - minY) == 0 ? 1 : (maxY - minY)) / 3,
                getTitlesWidget: (v, _) => Padding(
                  padding: const EdgeInsets.only(left: 6),
                  // Sem símbolo: a moeda já está no cabeçalho, e "US$ 358,56"
                  // não cabe no eixo (quebrava em duas linhas).
                  child: Text(
                    Formatters.decimal(v),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.visible,
                    style: TextStyle(
                      color: p.textMuted,
                      fontSize: 10,
                      fontFeatures: AppTheme.tabular,
                    ),
                  ),
                ),
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            handleBuiltInTouches: true,
            getTouchedSpotIndicator: (_, idx) => idx
                .map(
                  (_) => TouchedSpotIndicatorData(
                    FlLine(
                      color: p.textMuted.withValues(alpha: 0.5),
                      strokeWidth: 1,
                    ),
                    FlDotData(
                      getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                        radius: 4,
                        color: color,
                        strokeWidth: 2,
                        strokeColor: p.bg,
                      ),
                    ),
                  ),
                )
                .toList(),
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) =>
                  Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF232A35)
                  : const Color(0xFF1C2330),
              tooltipRoundedRadius: 10,
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipItems: (touched) => touched.map((s) {
                final i = s.x.toInt();
                final when = i < points.length
                    ? Formatters.chartLabel(points[i].date)
                    : '';
                return LineTooltipItem(
                  '${Formatters.currency(s.y, quote.currency)}\n',
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    fontFamily: 'Manrope',
                  ),
                  children: [
                    TextSpan(
                      text: when,
                      style: const TextStyle(
                        color: Color(0xFFB4BDCB),
                        fontWeight: FontWeight.w500,
                        fontSize: 11,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.15,
              preventCurveOverShooting: true,
              color: color,
              barWidth: 2,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    color.withValues(alpha: 0.22),
                    color.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 250),
      ),
    );
  }
}
