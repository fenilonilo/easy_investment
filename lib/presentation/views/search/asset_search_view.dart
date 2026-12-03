import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../data/models/asset_model.dart';
import '../../../l10n/app_localizations.dart';
import '../../viewmodels/asset_search_viewmodel.dart';
import '../../viewmodels/home_viewmodel.dart';

const _popular = [
  'PETR4',
  'VALE3',
  'ITUB4',
  'AAPL',
  'NVDA',
  'MSFT',
  'BTC-USD',
  'IVVB11',
];

class AssetSearchView extends ConsumerStatefulWidget {
  const AssetSearchView({super.key});

  @override
  ConsumerState<AssetSearchView> createState() => _AssetSearchViewState();
}

class _AssetSearchViewState extends ConsumerState<AssetSearchView> {
  final _ctrl = TextEditingController();
  final _adding = <String>{};

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _setQuery(String q) {
    _ctrl.value = TextEditingValue(
      text: q,
      selection: TextSelection.collapsed(offset: q.length),
    );
    ref.read(assetSearchProvider.notifier).search(q);
    setState(() {});
  }

  Future<void> _add(AssetModel asset) async {
    HapticFeedback.lightImpact();
    final l10n = AppLocalizations.of(context)!;
    setState(() => _adding.add(asset.ticker));
    final err = await ref.read(homeNotifierProvider.notifier).addAsset(asset);
    if (!mounted) return;
    setState(() => _adding.remove(asset.ticker));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(err ?? l10n.addedToWatchlist(asset.ticker))),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final state = ref.watch(assetSearchProvider);
    final owned = ref.watch(
      homeNotifierProvider.select((s) => s.quotes.map((q) => q.ticker).toSet()),
    );

    return Scaffold(
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  RoundIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onTap: () =>
                        context.canPop() ? context.pop() : context.go('/home'),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      l10n.searchTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.text,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: TextField(
              controller: _ctrl,
              autofocus: true,
              textInputAction: TextInputAction.search,
              textCapitalization: TextCapitalization.characters,
              onChanged: (v) {
                ref.read(assetSearchProvider.notifier).search(v);
                setState(() {});
              },
              decoration: InputDecoration(
                hintText: l10n.searchAssetsHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _ctrl.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => _setQuery(''),
                      ),
              ),
            ),
          ),
          Expanded(child: _body(context, l10n, p, state, owned)),
        ],
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    AppPalette p,
    AssetSearchState state,
    Set<String> owned,
  ) {
    if (state.query.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        children: [
          Text(
            l10n.popular,
            style: TextStyle(
              color: p.textMuted,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in _popular)
                ActionChip(
                  avatar: AssetAvatar(ticker: t, size: 22),
                  label: Text(
                    t,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  backgroundColor: p.surface,
                  side: BorderSide(color: p.border),
                  shape: const StadiumBorder(),
                  onPressed: () => _setQuery(t),
                ),
            ],
          ),
          const SizedBox(height: 40),
          Icon(Icons.travel_explore_rounded, size: 40, color: p.textMuted),
          const SizedBox(height: 12),
          Text(
            l10n.searchEmptyTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            l10n.searchEmptySubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: p.textMuted),
          ),
        ],
      );
    }
    if (state.searching && state.results.isEmpty) {
      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          for (var i = 0; i < 6; i++) ...[
            const ShimmerBox(height: 56, radius: 12),
            const SizedBox(height: 8),
          ],
        ],
      );
    }
    if (state.error != null) {
      return Center(
        child: Text(state.error!, style: TextStyle(color: p.textMuted)),
      );
    }
    if (state.results.isEmpty) {
      return Center(
        child: Text(l10n.noAssetsFound, style: TextStyle(color: p.textMuted)),
      );
    }

    return ListView.builder(
      itemCount: state.results.length,
      padding: const EdgeInsets.only(bottom: 24),
      itemBuilder: (_, i) {
        final a = state.results[i];
        final have = owned.contains(a.ticker);
        final adding = _adding.contains(a.ticker);
        final meta = [
          if (a.type != null) Formatters.assetType(a.type!),
          a.exchange,
        ].whereType<String>().where((s) => s.isNotEmpty);
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 2,
          ),
          leading: AssetAvatar(ticker: a.ticker, iconUrl: a.iconUrl, size: 40),
          title: Text(
            a.ticker,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            [a.name, ...meta].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => context.push('/asset/${Uri.encodeComponent(a.ticker)}'),
          trailing: have
              ? Tooltip(
                  message: l10n.inWatchlist,
                  child: Icon(Icons.check_circle_rounded, color: p.gain),
                )
              : adding
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : IconButton(
                  tooltip: l10n.addToWatchlist,
                  icon: Icon(
                    Icons.add_circle_rounded,
                    color: p.brand,
                    size: 28,
                  ),
                  onPressed: () => _add(a),
                ),
        );
      },
    );
  }
}
