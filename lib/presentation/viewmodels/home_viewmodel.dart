import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/models/asset_model.dart';
import '../../data/models/asset_quote_model.dart';
import '../../data/models/history_point_model.dart';
import '../../data/models/news_item_model.dart';
import '../../data/repositories/asset_repository_impl.dart';
import '../../data/repositories/watchlist_repository_impl.dart';

const _orderKey = 'watchlist_order';

/// Última Home exibida: a abertura do app mostra isso na hora e atualiza por trás.
const homeSnapshotKey = 'home_snapshot_v1';

/// Período das sparklines da lista: intraday, coerente com a variação do dia.
const sparklinePeriod = '1d';

class HomeState {
  final bool loading;
  final bool refreshing;
  final String? error;
  final List<AssetQuoteModel> quotes;

  /// Tickers cuja cotação falhou (linha de erro, sem derrubar a Home).
  final List<String> failedTickers;

  /// Sparkline por ticker. Ausente = ainda carregando ou falhou.
  final Map<String, List<HistoryPointModel>> history;
  final List<NewsItemModel> news;
  final bool newsLoading;
  final bool newsError;

  /// Momento da última atualização bem-sucedida (null = só snapshot local).
  final DateTime? updatedAt;

  const HomeState({
    this.loading = true,
    this.refreshing = false,
    this.error,
    this.quotes = const [],
    this.failedTickers = const [],
    this.history = const {},
    this.news = const [],
    this.newsLoading = false,
    this.newsError = false,
    this.updatedAt,
  });

  HomeState copyWith({
    bool? loading,
    bool? refreshing,
    String? error,
    List<AssetQuoteModel>? quotes,
    List<String>? failedTickers,
    Map<String, List<HistoryPointModel>>? history,
    List<NewsItemModel>? news,
    bool? newsLoading,
    bool? newsError,
    DateTime? updatedAt,
  }) => HomeState(
    loading: loading ?? this.loading,
    refreshing: refreshing ?? this.refreshing,
    error: error,
    quotes: quotes ?? this.quotes,
    failedTickers: failedTickers ?? this.failedTickers,
    history: history ?? this.history,
    news: news ?? this.news,
    newsLoading: newsLoading ?? this.newsLoading,
    newsError: newsError ?? this.newsError,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  int get gainers => quotes.where((q) => (q.changePercent ?? 0) > 0).length;
  int get losers => quotes.where((q) => (q.changePercent ?? 0) < 0).length;
}

class HomeNotifier extends StateNotifier<HomeState> {
  final Ref _ref;
  HomeNotifier(this._ref) : super(const HomeState()) {
    load();
  }

  Future<void> load({bool refresh = false}) async {
    if (refresh) {
      state = state.copyWith(refreshing: true, error: null);
    } else {
      final cached = await _readSnapshot();
      if (!mounted) return;
      state = cached.isEmpty
          ? const HomeState(loading: true)
          : HomeState(loading: false, refreshing: true, quotes: cached);
    }
    try {
      final watchlist = await _ref
          .read(watchlistRepositoryProvider)
          .getWatchlist();
      final ordered = await _applyOrder(watchlist);
      // A Home pode ter sido descartada no meio (logout, nova sessão).
      if (!mounted) return;

      if (ordered.isEmpty) {
        state = state.copyWith(
          loading: false,
          refreshing: false,
          quotes: [],
          failedTickers: [],
          history: {},
          news: [],
          updatedAt: DateTime.now(),
        );
        _saveSnapshot(const []);
        return;
      }

      final tickers = ordered.map((a) => a.ticker).toList();
      // Um request para todas as cotações; histórico e notícias seguem em
      // paralelo e preenchem a tela conforme chegam.
      final fetched = await _ref
          .read(assetRepositoryProvider)
          .getQuotes(tickers);
      if (!mounted) return;

      final byTicker = {for (final q in fetched) q.ticker: q};
      final quotes = [
        for (final t in tickers)
          if (byTicker[t] != null) byTicker[t]!,
      ];
      final failed = [
        for (final t in tickers)
          if (byTicker[t] == null) t,
      ];

      state = state.copyWith(
        loading: false,
        refreshing: false,
        quotes: quotes,
        failedTickers: failed,
        error: quotes.isEmpty ? 'Erro ao carregar dados.' : null,
        updatedAt: quotes.isEmpty ? null : DateTime.now(),
      );
      if (quotes.isNotEmpty) _saveSnapshot(quotes);

      _loadSparklines(quotes.map((q) => q.ticker).toList());
      _loadNews(tickers);
    } catch (e) {
      if (!mounted) return;
      // Refresh falho (ex.: back offline) mantém os dados já exibidos;
      // a view mostra o erro como banner.
      state = state.copyWith(
        loading: false,
        refreshing: false,
        error: 'Erro ao carregar dados.',
      );
    }
  }

  Future<void> _loadSparklines(List<String> tickers) async {
    final repo = _ref.read(assetRepositoryProvider);
    await Future.wait(
      tickers.map((t) async {
        try {
          final points = await repo.getHistory(t, sparklinePeriod);
          if (!mounted) return;
          state = state.copyWith(
            history: {...state.history, t: points},
            error: state.error,
          );
        } catch (_) {
          // Sem sparkline: a linha continua com preço e variação.
        }
      }),
    );
  }

  Future<void> _loadNews(List<String> tickers) async {
    state = state.copyWith(
      newsLoading: true,
      newsError: false,
      error: state.error,
    );
    final repo = _ref.read(assetRepositoryProvider);
    var failures = 0;
    final all = await Future.wait(
      tickers.map(
        (t) => Future.sync(() => repo.getNews(t)).catchError((_) {
          failures++;
          return <NewsItemModel>[];
        }),
      ),
    );
    if (!mounted) return;
    // Mesma notícia aparece em vários tickers: dedup pelo link.
    final seen = <String>{};
    final flat =
        all
            .expand((n) => n)
            .where((n) => seen.add(n.link.isEmpty ? n.title : n.link))
            .toList()
          ..sort(
            (a, b) => b.providerPublishTime.compareTo(a.providerPublishTime),
          );
    state = state.copyWith(
      news: flat,
      newsLoading: false,
      newsError: failures == tickers.length && flat.isEmpty,
      error: state.error,
    );
  }

  /// Adiciona à watchlist no servidor e insere a linha sem recarregar tudo.
  /// Retorna mensagem de erro ou null.
  Future<String?> addAsset(AssetModel asset, {int? at}) async {
    if (state.quotes.any((q) => q.ticker == asset.ticker)) return null;
    try {
      await _ref.read(watchlistRepositoryProvider).addAssets([asset]);
      final repo = _ref.read(assetRepositoryProvider);
      final quote = await repo.getQuote(asset.ticker);
      if (!mounted) return null;
      final list = [...state.quotes];
      list.insert((at ?? list.length).clamp(0, list.length), quote);
      state = state.copyWith(
        quotes: list,
        failedTickers: state.failedTickers
            .where((t) => t != quote.ticker)
            .toList(),
        error: null,
      );
      await _saveOrder(list.map((q) => q.ticker).toList());
      _saveSnapshot(list);
      _loadSparklines([quote.ticker]);
      return null;
    } catch (_) {
      return 'Não foi possível adicionar ${asset.ticker}.';
    }
  }

  /// Remoção otimista: some da tela na hora; volta se o servidor recusar.
  /// Retorna mensagem de erro ou null.
  Future<String?> removeAsset(String ticker) async {
    final before = state.quotes;
    final list = before.where((q) => q.ticker != ticker).toList();
    state = state.copyWith(
      quotes: list,
      failedTickers: state.failedTickers.where((t) => t != ticker).toList(),
      error: state.error,
    );
    try {
      await _ref.read(watchlistRepositoryProvider).removeAssets([ticker]);
      _saveSnapshot(list);
      return null;
    } catch (_) {
      if (mounted) state = state.copyWith(quotes: before, error: state.error);
      return 'Não foi possível remover $ticker.';
    }
  }

  Future<void> reorder(int oldIndex, int newIndex) async {
    final list = List<AssetQuoteModel>.from(state.quotes);
    if (newIndex > oldIndex) newIndex--;
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    state = state.copyWith(quotes: list, error: state.error);
    await _saveOrder(list.map((q) => q.ticker).toList());
    _saveSnapshot(list);
  }

  Future<void> _saveOrder(List<String> tickers) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_orderKey, tickers);
  }

  Future<List<AssetModel>> _applyOrder(List<AssetModel> assets) async {
    final prefs = await SharedPreferences.getInstance();
    final order = prefs.getStringList(_orderKey);
    if (order == null || order.isEmpty) return assets;
    final map = {for (final a in assets) a.ticker: a};
    final ordered = order.where(map.containsKey).map((t) => map[t]!).toList();
    final remaining = assets.where((a) => !order.contains(a.ticker)).toList();
    return [...ordered, ...remaining];
  }

  Future<List<AssetQuoteModel>> _readSnapshot() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(homeSnapshotKey);
      if (raw == null) return const [];
      return (jsonDecode(raw) as List)
          .map((e) => AssetQuoteModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const []; // snapshot corrompido/formato antigo: ignora
    }
  }

  Future<void> _saveSnapshot(List<AssetQuoteModel> quotes) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      homeSnapshotKey,
      jsonEncode(quotes.map((q) => q.toJson()).toList()),
    );
  }
}

/// Apaga o snapshot local (cotações da conta) — logout/troca de conta.
/// A ordem salva fica: só reordena tickers que estejam na watchlist de quem entrar.
Future<void> clearHomeCache() async {
  // Nunca bloqueia logout/login: cache indisponível não é motivo para falhar.
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(homeSnapshotKey);
  } catch (_) {}
}

final homeNotifierProvider = StateNotifierProvider<HomeNotifier, HomeState>(
  (ref) => HomeNotifier(ref),
);
