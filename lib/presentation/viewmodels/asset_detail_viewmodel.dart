import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/api_constants.dart';
import '../../data/models/asset_quote_model.dart';
import '../../data/models/dividend_model.dart';
import '../../data/models/financials_model.dart';
import '../../data/models/history_point_model.dart';
import '../../data/models/news_item_model.dart';
import '../../data/repositories/asset_repository_impl.dart';

// Cada bloco da tela de detalhe carrega e falha sozinho (FutureProvider por
// ticker), então um indicador indisponível não derruba o gráfico.

final assetQuoteProvider = FutureProvider.autoDispose
    .family<AssetQuoteModel, String>(
      (ref, t) => ref.read(assetRepositoryProvider).getQuote(t),
    );

final assetPeriodProvider = StateProvider.autoDispose.family<String, String>(
  (ref, t) => '1M',
);

final assetHistoryProvider = FutureProvider.autoDispose
    .family<List<HistoryPointModel>, (String, String)>((ref, key) {
      // Períodos já vistos ficam 5 min em memória: alternar entre eles é instantâneo.
      final link = ref.keepAlive();
      final timer = Timer(const Duration(minutes: 5), link.close);
      ref.onDispose(timer.cancel);
      final (ticker, period) = key;
      return ref
          .read(assetRepositoryProvider)
          .getHistory(ticker, PeriodMap.uiToApi[period] ?? '1mo');
    });

final assetFinancialsProvider = FutureProvider.autoDispose
    .family<FinancialsModel, String>(
      (ref, t) => ref.read(assetRepositoryProvider).getFinancials(t),
    );

final assetDividendsProvider = FutureProvider.autoDispose
    .family<List<DividendModel>, String>((ref, t) async {
      final list = await ref.read(assetRepositoryProvider).getDividends(t);
      return list.reversed.toList(); // mais recente primeiro
    });

final assetNewsProvider = FutureProvider.autoDispose
    .family<List<NewsItemModel>, String>(
      (ref, t) => ref.read(assetRepositoryProvider).getNews(t),
    );
