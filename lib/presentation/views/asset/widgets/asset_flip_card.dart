import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/flip_card.dart';
import '../../../../core/widgets/metal.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../../../../data/models/asset_quote_model.dart';
import '../../../../data/models/financials_model.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../viewmodels/asset_detail_viewmodel.dart';

/// Cartão do ativo: inclina seguindo o ponteiro/dedo e vira ao toque.
/// Frente: logo, nome e preço. Verso: indicadores.
class AssetFlipCard extends StatelessWidget {
  final String ticker;
  final AssetQuoteModel quote;
  const AssetFlipCard({super.key, required this.ticker, required this.quote});

  @override
  Widget build(BuildContext context) => FlipCard(
    height: 360,
    semanticLabel: AppLocalizations.of(context)!.tapToFlip,
    front: _Front(quote: quote),
    back: _Back(ticker: ticker, quote: quote),
  );
}

class _Front extends StatelessWidget {
  final AssetQuoteModel quote;
  const _Front({required this.quote});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final m = context.palette.plate;
    final dir = Formatters.trendOf(quote.changePercent, quote.direction);
    final color = dir == 'up'
        ? m.gain
        : dir == 'flat'
        ? m.muted
        : m.loss;
    final diff = quote.previousClose == null
        ? null
        : quote.priceUsd - quote.previousClose!;
    return MetalSurface(
      style: m,
      radius: 28,
      raised: true,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AssetAvatar(
                ticker: quote.ticker,
                iconUrl: quote.iconUrl,
                size: 58,
              ),
              const Spacer(),
              _Chip(
                icon: Icons.flip_rounded,
                label: l10n.tapToFlip,
                color: m.accent,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            quote.ticker,
            style: TextStyle(
              color: m.ink,
              fontSize: 27,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),
          Text(
            quote.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: m.muted,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              Formatters.currency(quote.priceUsd, quote.currency),
              style: TextStyle(
                color: m.ink,
                fontSize: 42,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.6,
                fontFeatures: AppTheme.tabular,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  quote.changePercent == null
                      ? '—'
                      : Formatters.percent(quote.changePercent!),
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                    fontFeatures: AppTheme.tabular,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (diff != null)
                Flexible(
                  child: Text(
                    '${diff >= 0 ? '+' : '−'}${Formatters.currency(diff.abs(), quote.currency)} ${l10n.today}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: m.muted,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                      fontFeatures: AppTheme.tabular,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Back extends ConsumerWidget {
  final String ticker;
  final AssetQuoteModel quote;
  const _Back({required this.ticker, required this.quote});

  static String? rec(AppLocalizations l10n, String? key) => switch (key) {
    'strong_buy' => l10n.recStrongBuy,
    'buy' => l10n.recBuy,
    'hold' => l10n.recHold,
    'sell' => l10n.recSell,
    'strong_sell' => l10n.recStrongSell,
    'underperform' => l10n.recUnderperform,
    'outperform' => l10n.recOutperform,
    null || 'none' || '' => null,
    _ => key,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final m = context.palette.plate;
    final fin = ref.watch(assetFinancialsProvider(ticker));
    final FinancialsModel? f = fin.valueOrNull;
    // Retorno de 12 meses calculado pelo histórico (a API não entrega pronto).
    final year = ref.watch(assetHistoryProvider((ticker, '1Y'))).valueOrNull;
    final ret = year == null || year.length < 2 || year.first.close == 0
        ? null
        : (year.last.close / year.first.close - 1) * 100;
    String money(double? v) =>
        v == null ? '—' : Formatters.currency(v, quote.currency);
    final rating = rec(l10n, f?.recommendation);

    final kpis = <(IconData, String, String, Color?)>[
      (
        Icons.trending_up_rounded,
        l10n.return12m,
        ret == null ? '—' : Formatters.percent(ret),
        ret == null ? null : (ret >= 0 ? m.gain : m.loss),
      ),
      (
        Icons.savings_outlined,
        l10n.dividendYield,
        // A API entrega o yield em pontos percentuais (0.31 = 0,31%).
        f?.dividendYield == null
            ? '—'
            : '${Formatters.decimal(f!.dividendYield!)}%',
        null,
      ),
      (
        Icons.balance_rounded,
        l10n.peRatio,
        f?.peRatio == null ? '—' : Formatters.decimal(f!.peRatio!),
        null,
      ),
      (
        Icons.track_changes_rounded,
        l10n.targetPrice,
        money(f?.targetPrice),
        null,
      ),
      (
        Icons.pie_chart_outline_rounded,
        l10n.marketCap,
        f?.marketCap == null
            ? '—'
            : Formatters.compact(f!.marketCap!, quote.currency),
        null,
      ),
      (
        Icons.history_rounded,
        l10n.previousClose,
        money(quote.previousClose),
        null,
      ),
    ];

    return MetalSurface(
      style: m,
      radius: 28,
      raised: true,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.insights_rounded, size: 18, color: m.accent),
              const SizedBox(width: 8),
              Text(
                l10n.keyStats,
                style: TextStyle(
                  color: m.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              if (fin.isLoading)
                SizedBox.square(
                  dimension: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: m.muted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2.05,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                for (final (icon, label, value, color) in kpis)
                  MetalBox(
                    style: m,
                    padding: const EdgeInsets.fromLTRB(11, 8, 11, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Icon(icon, size: 13, color: m.accent),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: m.muted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            value,
                            style: TextStyle(
                              color: color ?? m.ink,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              fontFeatures: AppTheme.tabular,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  fin.hasError ? l10n.statsUnavailable : l10n.analystRating,
                  style: TextStyle(
                    color: m.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (rating != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: m.accent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    rating,
                    style: TextStyle(
                      color: m.onAccent,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _Chip({required this.icon, required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
