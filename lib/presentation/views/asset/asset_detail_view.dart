import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/metal.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../data/models/asset_model.dart';
import '../../../data/models/asset_quote_model.dart';
import '../../../l10n/app_localizations.dart';
import '../../viewmodels/asset_detail_viewmodel.dart';
import '../../viewmodels/chat_viewmodel.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../home/widgets/historical_chart_card.dart';
import '../home/widgets/news_tile.dart';
import 'widgets/asset_flip_card.dart';

const detailPeriods = ['1D', '1W', '1M', '1Y', 'ALL'];

class AssetDetailView extends ConsumerWidget {
  final String ticker;

  /// Cotação já exibida na Home: a tela abre preenchida, sem esperar a rede.
  final AssetQuoteModel? initial;

  const AssetDetailView({super.key, required this.ticker, this.initial});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final quoteAsync = ref.watch(assetQuoteProvider(ticker));
    final quote = quoteAsync.valueOrNull ?? initial;
    final inWatchlist = ref.watch(
      homeNotifierProvider.select(
        (s) => s.quotes.any((q) => q.ticker == ticker),
      ),
    );

    if (quote == null) {
      return Scaffold(
        appBar: AppBar(title: Text(ticker)),
        body: quoteAsync.hasError
            ? ErrorView(
                message: l10n.quoteError,
                onRetry: () => ref.invalidate(assetQuoteProvider(ticker)),
              )
            : const Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    ShimmerBox(height: 90, radius: 16),
                    SizedBox(height: 16),
                    ShimmerBox(height: 240, radius: 16),
                  ],
                ),
              ),
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(assetQuoteProvider(ticker));
            ref.invalidate(assetFinancialsProvider(ticker));
            ref.invalidate(assetNewsProvider(ticker));
            await ref
                .read(assetQuoteProvider(ticker).future)
                .catchError((_) => quote);
          },
          child: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: Row(
                  children: [
                    RoundIconButton(
                      icon: Icons.chevron_left_rounded,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      onTap: () => context.canPop()
                          ? context.pop()
                          : context.go('/home'),
                    ),
                    const Spacer(),
                    RoundIconButton(
                      tooltip: inWatchlist
                          ? l10n.removeFromWatchlist
                          : l10n.addToWatchlist,
                      onTap: () =>
                          _toggleWatchlist(context, ref, quote, inWatchlist),
                      child: Icon(
                        inWatchlist
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        color: inWatchlist ? p.brand : p.text2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              AssetFlipCard(ticker: ticker, quote: quote),
              const SizedBox(height: 22),
              _ChartSection(quote: quote),
              SectionHeader(title: l10n.dividends),
              _Dividends(ticker: ticker, currency: quote.currency),
              SectionHeader(title: l10n.news),
              _News(ticker: ticker),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Text(
                  l10n.dataDelayed,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.textMuted, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: p.bg,
          border: Border(top: BorderSide(color: p.border)),
        ),
        child: SafeArea(
          minimum: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            icon: AssistantIcon(size: 20, color: p.onBrand),
            label: Text(l10n.askAi),
            onPressed: () {
              HapticFeedback.lightImpact();
              ref.read(pendingChatPromptProvider.notifier).state = l10n
                  .askAboutTicker(quote.ticker);
              context.go('/chat');
            },
          ),
        ),
      ),
    );
  }

  Future<void> _toggleWatchlist(
    BuildContext context,
    WidgetRef ref,
    AssetQuoteModel quote,
    bool inWatchlist,
  ) async {
    HapticFeedback.lightImpact();
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(homeNotifierProvider.notifier);
    final err = inWatchlist
        ? await notifier.removeAsset(quote.ticker)
        : await notifier.addAsset(
            AssetModel(
              ticker: quote.ticker,
              name: quote.name,
              iconUrl: quote.iconUrl,
            ),
          );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            err ??
                (inWatchlist
                    ? l10n.removedFromWatchlist(quote.ticker)
                    : l10n.addedToWatchlist(quote.ticker)),
          ),
        ),
      );
  }
}

class _ChartSection extends ConsumerWidget {
  final AssetQuoteModel quote;
  const _ChartSection({required this.quote});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(assetPeriodProvider(quote.ticker));
    final hist = ref.watch(assetHistoryProvider((quote.ticker, period)));
    return HistoricalChartCard(
      quote: quote,
      history: hist.hasError ? null : hist.valueOrNull,
      loading: hist.isLoading,
      selectedPeriod: period,
      periods: detailPeriods,
      onPeriodChanged: (p) =>
          ref.read(assetPeriodProvider(quote.ticker).notifier).state = p,
    );
  }
}

class _Dividends extends ConsumerWidget {
  final String ticker;
  final String currency;
  const _Dividends({required this.ticker, required this.currency});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final divs = ref.watch(assetDividendsProvider(ticker));
    return divs.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: ShimmerBox(height: 120, radius: 16),
      ),
      error: (_, __) => _muted(context, l10n.statsUnavailable),
      data: (list) => list.isEmpty
          ? _muted(context, l10n.noDividends)
          : AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < list.length && i < 5; i++)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      decoration: BoxDecoration(
                        border: i < 4 && i < list.length - 1
                            ? Border(bottom: BorderSide(color: p.border))
                            : null,
                      ),
                      child: Row(
                        children: [
                          Expanded(child: Text(Formatters.date(list[i].date))),
                          Text(
                            Formatters.currency(list[i].amount, currency),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontFeatures: AppTheme.tabular,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _News extends ConsumerWidget {
  final String ticker;
  const _News({required this.ticker});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final news = ref.watch(assetNewsProvider(ticker));
    return news.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: ShimmerBox(height: 90, radius: 12),
      ),
      error: (_, __) => _muted(context, l10n.newsUnavailable),
      data: (list) => list.isEmpty
          ? _muted(context, l10n.noNews)
          : Column(
              children: [
                for (var i = 0; i < list.length; i++)
                  NewsTile(news: list[i], showDivider: i < list.length - 1),
              ],
            ),
    );
  }
}

Widget _muted(BuildContext context, String text) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
  child: Text(
    text,
    style: TextStyle(color: context.palette.textMuted, fontSize: 14),
  ),
);
