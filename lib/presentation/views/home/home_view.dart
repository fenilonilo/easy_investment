import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/metal.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../data/models/asset_model.dart';
import '../../../data/models/asset_quote_model.dart';
import '../../../l10n/app_localizations.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';
import 'widgets/asset_card_widget.dart';
import 'widgets/asset_carousel.dart';
import 'widgets/news_tile.dart';

void openAsset(BuildContext context, AssetQuoteModel q) =>
    context.push('/asset/${Uri.encodeComponent(q.ticker)}', extra: q);

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeNotifierProvider);
    final notifier = ref.read(homeNotifierProvider.notifier);
    final l10n = AppLocalizations.of(context)!;

    Widget? body;
    if (state.loading) {
      body = const AssetCardShimmer();
    } else if (state.error != null &&
        state.quotes.isEmpty &&
        state.failedTickers.isEmpty) {
      body = ErrorView(
        message: state.error!,
        detail: l10n.showingSaved.split('—').first.trim(),
        onRetry: () => notifier.load(),
      );
    } else if (state.quotes.isEmpty && state.failedTickers.isEmpty) {
      body = EmptyState(
        icon: Icons.stacked_line_chart_rounded,
        title: l10n.emptyWatchlist,
        subtitle: l10n.noAssetsSubtitle,
        buttonLabel: l10n.addFirstAsset,
        onButtonTap: () => context.push('/search'),
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => notifier.load(refresh: true),
          // Em monitor largo o conteúdo fica numa coluna central de até
          // 1100 px; a rolagem continua valendo na largura toda.
          child: LayoutBuilder(
            builder: (context, c) => CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.symmetric(
                    horizontal: math.max(0, (c.maxWidth - 1100) / 2),
                  ),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      const SliverToBoxAdapter(child: _Greeting()),
                      if (body == null)
                        ..._contentSlivers(context, state, notifier),
                    ],
                  ),
                ),
                if (body != null)
                  SliverFillRemaining(hasScrollBody: false, child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Greeting extends ConsumerWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final name = ref.watch(profileNotifierProvider.select((s) => s.user?.name));
    final photo = ref.watch(profileNotifierProvider.select((s) => s.avatar));
    final first = (name ?? '').trim().split(' ').first;
    final hour = DateTime.now().hour;
    final hello = hour < 12
        ? l10n.goodMorning
        : hour < 18
        ? l10n.goodAfternoon
        : l10n.goodEvening;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final date = DateFormat.MMMMEEEEd(locale).format(DateTime.now());

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        children: [
          InitialsAvatar(name: name ?? '', size: 42, photo: photo),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${date[0].toUpperCase()}${date.substring(1)}',
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  first.isEmpty ? hello : '$hello, $first',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          RoundIconButton(
            icon: Icons.add_rounded,
            tooltip: l10n.addAsset,
            accent: true,
            onTap: () {
              HapticFeedback.lightImpact();
              context.push('/search');
            },
          ),
        ],
      ),
    );
  }
}

/// Conteúdo com dados, como slivers no mesmo scroll do cabeçalho.
List<Widget> _contentSlivers(
  BuildContext context,
  HomeState state,
  HomeNotifier notifier,
) {
  final l10n = AppLocalizations.of(context)!;
  final p = context.palette;
  return [
    if (state.error != null)
      SliverToBoxAdapter(
        child: _Banner(
          text: l10n.showingSaved,
          onRetry: () => notifier.load(refresh: true),
        ),
      ),
    if (state.quotes.isNotEmpty)
      SliverToBoxAdapter(child: _SummaryPlate(state: state)),
    if (state.quotes.isNotEmpty)
      SliverToBoxAdapter(
        child: AssetCarousel(
          quotes: state.quotes,
          history: state.history,
          refreshing: state.refreshing,
          onOpen: (q) => openAsset(context, q),
          onSeeAll: () => _showAll(context),
        ),
      ),
    SliverList.list(
      children: [
        for (final t in state.failedTickers)
          FailedAssetRow(
            key: ValueKey('failed-$t'),
            ticker: t,
            message: l10n.quoteError,
            retryLabel: l10n.retry,
            onRetry: () => notifier.load(refresh: true),
          ),
      ],
    ),
    SliverToBoxAdapter(child: SectionHeader(title: l10n.news)),
    ..._newsSlivers(context, state),
    SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.paddingOf(context).bottom + 24,
        ),
        child: Text(
          [
            if (state.updatedAt != null)
              l10n.updatedAt(DateFormat.Hm().format(state.updatedAt!)),
            l10n.dataDelayed,
          ].join(' · '),
          textAlign: TextAlign.center,
          style: TextStyle(color: p.textMuted, fontSize: 12),
        ),
      ),
    ),
  ];
}

/// Lista completa da watchlist: segurar reordena, deslizar remove.
void _showAll(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    useSafeArea: true,
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (ctx, scroll) => Consumer(
        builder: (ctx, ref, _) {
          final state = ref.watch(homeNotifierProvider);
          final notifier = ref.read(homeNotifierProvider.notifier);
          final p = ctx.palette;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                child: Text(
                  l10n.watchlist,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  l10n.reorderHint,
                  style: TextStyle(color: p.textMuted, fontSize: 12.5),
                ),
              ),
              Expanded(
                child: ReorderableListView.builder(
                  scrollController: scroll,
                  buildDefaultDragHandles: false,
                  padding: const EdgeInsets.only(bottom: 24),
                  itemCount: state.quotes.length,
                  onReorderStart: (_) => HapticFeedback.mediumImpact(),
                  onReorder: notifier.reorder,
                  proxyDecorator: (child, _, __) => Material(
                    color: p.card,
                    elevation: 6,
                    shadowColor: Colors.black45,
                    borderRadius: BorderRadius.circular(14),
                    child: child,
                  ),
                  itemBuilder: (_, i) {
                    final q = state.quotes[i];
                    return _DismissibleRow(
                      key: ValueKey(q.ticker),
                      quote: q,
                      index: i,
                      child: AssetCardWidget(
                        quote: q,
                        sparkline: state.history[q.ticker],
                        dragIndex: i,
                        onTap: () {
                          Navigator.pop(ctx);
                          openAsset(context, q);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

List<Widget> _newsSlivers(BuildContext context, HomeState state) {
  final l10n = AppLocalizations.of(context)!;
  final p = context.palette;
  if (state.newsLoading && state.news.isEmpty) {
    return [
      const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              ShimmerBox(height: 72, radius: 16),
              SizedBox(height: 10),
              ShimmerBox(height: 72, radius: 16),
            ],
          ),
        ),
      ),
    ];
  }
  if (state.news.isEmpty) {
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: Row(
            children: [
              Icon(
                state.newsError
                    ? Icons.cloud_off_rounded
                    : Icons.article_outlined,
                size: 18,
                color: p.textMuted,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  state.newsError ? l10n.newsUnavailable : l10n.noNews,
                  style: TextStyle(color: p.textMuted, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }
  final items = state.news.take(6).toList();
  return [
    SliverList.builder(
      itemCount: items.length,
      itemBuilder: (_, i) =>
          NewsTile(news: items[i], showDivider: i < items.length - 1),
    ),
  ];
}

class _DismissibleRow extends ConsumerWidget {
  final AssetQuoteModel quote;
  final int index;
  final Widget child;

  const _DismissibleRow({
    super.key,
    required this.quote,
    required this.index,
    required this.child,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Dismissible(
      key: ValueKey('dismiss-${quote.ticker}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: AppColors.loss.withValues(alpha: 0.9),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) async {
        HapticFeedback.mediumImpact();
        final notifier = ref.read(homeNotifierProvider.notifier);
        final messenger = ScaffoldMessenger.of(context);
        final err = await notifier.removeAsset(quote.ticker);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(err ?? l10n.removedFromWatchlist(quote.ticker)),
              action: err != null
                  ? null
                  : SnackBarAction(
                      label: l10n.undo,
                      onPressed: () => notifier.addAsset(
                        AssetModel(
                          ticker: quote.ticker,
                          name: quote.name,
                          iconUrl: quote.iconUrl,
                        ),
                        at: index,
                      ),
                    ),
            ),
          );
      },
      child: child,
    );
  }
}

/// Placa de resumo da watchlist (metal com borda dourada).
class _SummaryPlate extends StatelessWidget {
  final HomeState state;
  const _SummaryPlate({required this.state});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final m = p.plate;
    final withChange =
        state.quotes.where((q) => q.changePercent != null).toList()
          ..sort((a, b) => b.changePercent!.compareTo(a.changePercent!));
    final up = state.gainers, down = state.losers;
    final avg = withChange.isEmpty
        ? null
        : withChange.map((q) => q.changePercent!).reduce((a, b) => a + b) /
              withChange.length;
    final falling = down >= up;
    final pillColor = falling ? m.loss : m.gain;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: MetalSurface(
        style: m,
        rim: p.goldRim,
        rimWidth: 1.5,
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.schedule_rounded, size: 15, color: m.accent),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${l10n.watchlistToday} · ${l10n.assetsCount(state.quotes.length)}',
                    style: TextStyle(
                      color: m.muted,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      avg == null ? '—' : Formatters.percent(avg),
                      style: TextStyle(
                        color: m.ink,
                        fontSize: 40,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.6,
                        fontFeatures: AppTheme.tabular,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                if (up + down > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: pillColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      falling ? l10n.losersCount(down) : l10n.gainersCount(up),
                      style: TextStyle(
                        color: pillColor,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
            if (withChange.length >= 2) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _Mover(
                      label: l10n.topGainer,
                      quote: withChange.first,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _Mover(label: l10n.topLoser, quote: withChange.last),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Mover extends StatelessWidget {
  final String label;
  final AssetQuoteModel quote;
  const _Mover({required this.label, required this.quote});

  @override
  Widget build(BuildContext context) {
    final m = context.palette.plate;
    return GestureDetector(
      onTap: () => openAsset(context, quote),
      child: MetalBox(
        style: m,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: m.muted,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              '${quote.ticker} ${Formatters.percent(quote.changePercent ?? 0)}',
              style: TextStyle(
                color: m.ink,
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
                fontFeatures: AppTheme.tabular,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  final String text;
  final VoidCallback onRetry;
  const _Banner({required this.text, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            size: 18,
            color: AppColors.warning,
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
          TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        ],
      ),
    );
  }
}
