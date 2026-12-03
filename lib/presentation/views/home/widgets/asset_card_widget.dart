import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/ui_kit.dart';
import '../../../../data/models/asset_quote_model.dart';
import '../../../../data/models/history_point_model.dart';

/// Linha da watchlist: logo, ticker/nome, sparkline do dia, preço e variação.
class AssetCardWidget extends StatelessWidget {
  final AssetQuoteModel quote;
  final List<HistoryPointModel>? sparkline;
  final VoidCallback? onTap;

  /// Índice na lista reordenável; quando informado, segurar a linha inicia o drag.
  final int? dragIndex;

  const AssetCardWidget({
    super.key,
    required this.quote,
    this.sparkline,
    this.onTap,
    this.dragIndex,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final theme = Theme.of(context);
    final dir = Formatters.trendOf(quote.changePercent, quote.direction);
    final color = p.trend(dir);

    Widget row = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              AssetAvatar(
                ticker: quote.ticker,
                iconUrl: quote.iconUrl,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quote.ticker,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      quote.name,
                      style: TextStyle(color: p.textMuted, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Sparkline(points: sparkline ?? const [], color: color),
              const SizedBox(width: 12),
              // Largura fixa: as sparklines ficam alinhadas entre as linhas.
              SizedBox(
                width: 112,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        Formatters.currency(quote.priceUsd, quote.currency),
                        maxLines: 1,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          fontFeatures: AppTheme.tabular,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    ChangePill(
                      changePercent: quote.changePercent,
                      direction: quote.direction,
                      filled: false,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (dragIndex != null) {
      row = ReorderableDelayedDragStartListener(index: dragIndex!, child: row);
    }
    return row;
  }
}

/// Linha para ativo cuja cotação falhou: mantém o lugar e oferece nova tentativa.
class FailedAssetRow extends StatelessWidget {
  final String ticker;
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  const FailedAssetRow({
    super.key,
    required this.ticker,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
      child: Row(
        children: [
          AssetAvatar(ticker: ticker, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ticker,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 14,
                      color: AppColors.warning,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        message,
                        style: TextStyle(color: p.textMuted, fontSize: 13),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(retryLabel)),
        ],
      ),
    );
  }
}
