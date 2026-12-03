import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:easy_finance/data/models/asset_model.dart';
import 'package:easy_finance/data/models/asset_quote_model.dart';
import 'package:easy_finance/data/models/history_point_model.dart';
import 'package:easy_finance/data/models/news_item_model.dart';
import 'package:easy_finance/data/repositories/asset_repository_impl.dart';
import 'package:easy_finance/data/repositories/watchlist_repository_impl.dart';
import 'package:easy_finance/presentation/viewmodels/home_viewmodel.dart';

import '../../helpers/fake_repositories.dart';

const _aapl = AssetModel(ticker: 'AAPL', name: 'Apple', iconUrl: '');
const _msft = AssetModel(ticker: 'MSFT', name: 'Microsoft', iconUrl: '');
const _petr = AssetModel(ticker: 'PETR4.SA', name: 'Petrobras', iconUrl: '');

AssetQuoteModel _q(String t, [double change = 1]) => AssetQuoteModel(
      ticker: t,
      name: t,
      iconUrl: '',
      priceUsd: 10,
      direction: change >= 0 ? 'subindo' : 'caindo',
      changePercent: change,
    );

void main() {
  late MockWatchlistRepository wl;
  late MockAssetRepository assets;

  setUpAll(() {
    registerFallbackValue(<AssetModel>[]);
    registerFallbackValue(<String>[]);
  });

  setUp(() {
    wl = MockWatchlistRepository();
    assets = MockAssetRepository();
    SharedPreferences.setMockInitialValues({});
    when(() => assets.getHistory(any(), any())).thenAnswer((_) async =>
        const [HistoryPointModel(date: '2026-01-01', close: 1)]);
    when(() => assets.getNews(any())).thenAnswer((_) async => []);
  });

  ProviderContainer container() {
    final c = ProviderContainer(overrides: [
      watchlistRepositoryProvider.overrideWithValue(wl),
      assetRepositoryProvider.overrideWithValue(assets),
    ]);
    addTearDown(() async {
      await Future.delayed(const Duration(milliseconds: 50));
      c.dispose();
    });
    return c;
  }

  Future<HomeState> settle(ProviderContainer c) async {
    await c.read(homeNotifierProvider.notifier).load();
    await Future.delayed(const Duration(milliseconds: 20));
    return c.read(homeNotifierProvider);
  }

  test('watchlist vazia: sem cotações e sem loading', () async {
    when(() => wl.getWatchlist()).thenAnswer((_) async => []);
    final s = await settle(container());
    expect(s.quotes, isEmpty);
    expect(s.loading, isFalse);
    verifyNever(() => assets.getQuotes(any()));
  });

  test('cotações vêm num único request em lote, na ordem da watchlist', () async {
    when(() => wl.getWatchlist()).thenAnswer((_) async => [_aapl, _msft]);
    when(() => assets.getQuotes(any()))
        .thenAnswer((_) async => [_q('MSFT'), _q('AAPL')]);
    final s = await settle(container());
    expect(s.quotes.map((q) => q.ticker), ['AAPL', 'MSFT']);
    verify(() => assets.getQuotes(['AAPL', 'MSFT'])).called(greaterThan(0));
    verifyNever(() => assets.getQuote(any()));
  });

  test('ativo ausente do lote vira failedTicker sem derrubar a Home', () async {
    when(() => wl.getWatchlist()).thenAnswer((_) async => [_aapl, _petr]);
    when(() => assets.getQuotes(any())).thenAnswer((_) async => [_q('AAPL')]);
    final s = await settle(container());
    expect(s.quotes.single.ticker, 'AAPL');
    expect(s.failedTickers, ['PETR4.SA']);
    expect(s.error, isNull);
  });

  test('sparklines e notícias preenchem depois das cotações', () async {
    when(() => wl.getWatchlist()).thenAnswer((_) async => [_aapl]);
    when(() => assets.getQuotes(any())).thenAnswer((_) async => [_q('AAPL')]);
    when(() => assets.getNews('AAPL')).thenAnswer((_) async => const [
          NewsItemModel(title: 'a', link: 'http://x', publisher: 'p', providerPublishTime: '2026'),
          NewsItemModel(title: 'a', link: 'http://x', publisher: 'p', providerPublishTime: '2026'),
        ]);
    final s = await settle(container());
    expect(s.history['AAPL'], isNotEmpty);
    verify(() => assets.getHistory('AAPL', sparklinePeriod)).called(greaterThan(0));
    expect(s.news, hasLength(1), reason: 'mesma notícia (link) não repete');
  });

  test('snapshot salvo abre a Home na hora e falha de rede mantém os dados', () async {
    SharedPreferences.setMockInitialValues({
      homeSnapshotKey: jsonEncode([_q('AAPL').toJson()]),
    });
    when(() => wl.getWatchlist()).thenThrow(Exception('offline'));
    final c = container();
    final s = await settle(c);
    expect(s.loading, isFalse);
    expect(s.quotes.single.ticker, 'AAPL');
    expect(s.error, isNotNull, reason: 'banner de offline sobre os dados salvos');
  });

  test('cotações carregadas viram snapshot; clearHomeCache apaga', () async {
    when(() => wl.getWatchlist()).thenAnswer((_) async => [_aapl]);
    when(() => assets.getQuotes(any())).thenAnswer((_) async => [_q('AAPL')]);
    await settle(container());
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(homeSnapshotKey), contains('AAPL'));
    await clearHomeCache();
    expect(prefs.getString(homeSnapshotKey), isNull);
  });

  test('erro total sem snapshot vira estado de erro', () async {
    when(() => wl.getWatchlist()).thenThrow(Exception('boom'));
    final s = await settle(container());
    expect(s.error, isNotNull);
    expect(s.quotes, isEmpty);
  });

  group('watchlist na Home', () {
    setUp(() {
      when(() => wl.getWatchlist()).thenAnswer((_) async => [_aapl, _msft]);
      when(() => assets.getQuotes(any()))
          .thenAnswer((_) async => [_q('AAPL'), _q('MSFT')]);
    });

    test('addAsset grava no servidor e insere a linha', () async {
      final c = container();
      await settle(c);
      when(() => wl.addAssets(any())).thenAnswer((_) async {});
      when(() => assets.getQuote('PETR4.SA')).thenAnswer((_) async => _q('PETR4.SA'));
      final err = await c.read(homeNotifierProvider.notifier).addAsset(_petr);
      expect(err, isNull);
      expect(c.read(homeNotifierProvider).quotes.map((q) => q.ticker),
          ['AAPL', 'MSFT', 'PETR4.SA']);
    });

    test('addAsset com falha devolve mensagem e não altera a lista', () async {
      final c = container();
      await settle(c);
      when(() => wl.addAssets(any())).thenThrow(Exception('500'));
      final err = await c.read(homeNotifierProvider.notifier).addAsset(_petr);
      expect(err, contains('PETR4.SA'));
      expect(c.read(homeNotifierProvider).quotes, hasLength(2));
    });

    test('removeAsset é otimista e desfaz se o servidor recusar', () async {
      final c = container();
      await settle(c);
      when(() => wl.removeAssets(any())).thenThrow(Exception('500'));
      final err = await c.read(homeNotifierProvider.notifier).removeAsset('AAPL');
      expect(err, isNotNull);
      expect(c.read(homeNotifierProvider).quotes.map((q) => q.ticker), ['AAPL', 'MSFT']);
    });

    test('removeAsset + undo (addAsset at:) volta à mesma posição', () async {
      final c = container();
      await settle(c);
      final n = c.read(homeNotifierProvider.notifier);
      when(() => wl.removeAssets(any())).thenAnswer((_) async {});
      when(() => wl.addAssets(any())).thenAnswer((_) async {});
      when(() => assets.getQuote('AAPL')).thenAnswer((_) async => _q('AAPL'));
      await n.removeAsset('AAPL');
      expect(c.read(homeNotifierProvider).quotes.single.ticker, 'MSFT');
      await n.addAsset(_aapl, at: 0);
      expect(c.read(homeNotifierProvider).quotes.map((q) => q.ticker), ['AAPL', 'MSFT']);
    });

    test('reorder(1, 0) move o segundo para o topo e persiste a ordem', () async {
      final c = container();
      await settle(c);
      await c.read(homeNotifierProvider.notifier).reorder(1, 0);
      expect(c.read(homeNotifierProvider).quotes.map((q) => q.ticker), ['MSFT', 'AAPL']);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('watchlist_order'), ['MSFT', 'AAPL']);
    });
  });

  test('gainers/losers contam pela variação', () async {
    when(() => wl.getWatchlist()).thenAnswer((_) async => [_aapl, _msft, _petr]);
    when(() => assets.getQuotes(any())).thenAnswer(
        (_) async => [_q('AAPL', 2), _q('MSFT', -1), _q('PETR4.SA', 0)]);
    final s = await settle(container());
    expect(s.gainers, 1);
    expect(s.losers, 1);
  });
}
