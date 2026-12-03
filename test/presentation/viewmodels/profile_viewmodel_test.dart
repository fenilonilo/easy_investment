import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:easy_finance/data/datasources/user_storage_service.dart';
import 'package:easy_finance/data/models/asset_model.dart';
import 'package:easy_finance/data/repositories/asset_repository_impl.dart';
import 'package:easy_finance/presentation/viewmodels/asset_search_viewmodel.dart';
import 'package:easy_finance/presentation/viewmodels/profile_viewmodel.dart';

import '../../helpers/fake_repositories.dart';
import '../../helpers/t2_profile_fakes.dart';

void main() {
  group('ProfileNotifier', () {
    test('carrega o usuário salvo sem tocar na watchlist', () async {
      final c = ProviderContainer(overrides: [
        userStorageServiceProvider
            .overrideWithValue(T2InMemoryUserStorage(stored: t2User)),
      ]);
      addTearDown(c.dispose);
      c.read(profileNotifierProvider);
      await Future.delayed(Duration.zero);
      final s = c.read(profileNotifierProvider);
      expect(s.loading, isFalse);
      expect(s.user?.email, t2User.email);
    });

    test('sem usuário salvo: carrega com user nulo, sem erro', () async {
      final c = ProviderContainer(overrides: [
        userStorageServiceProvider.overrideWithValue(T2InMemoryUserStorage()),
      ]);
      addTearDown(c.dispose);
      c.read(profileNotifierProvider);
      await Future.delayed(Duration.zero);
      expect(c.read(profileNotifierProvider).user, isNull);
      expect(c.read(profileNotifierProvider).loadFailed, isFalse);
    });
  });

  group('AssetSearchNotifier', () {
    late MockAssetRepository assets;
    late ProviderContainer c;

    setUp(() {
      assets = MockAssetRepository();
      c = ProviderContainer(overrides: [
        assetRepositoryProvider.overrideWithValue(assets),
      ]);
      addTearDown(c.dispose);
      c.listen(assetSearchProvider, (_, __) {});
    });

    test('consulta vazia limpa resultados sem chamar a API', () {
      c.read(assetSearchProvider.notifier).search('   ');
      expect(c.read(assetSearchProvider).results, isEmpty);
      expect(c.read(assetSearchProvider).searching, isFalse);
      verifyNever(() => assets.search(any()));
    });

    test('debounce: só a última consulta vai para a API', () async {
      when(() => assets.search('AAPL')).thenAnswer((_) async =>
          const [AssetModel(ticker: 'AAPL', name: 'Apple', iconUrl: '')]);
      final n = c.read(assetSearchProvider.notifier);
      n.search('A');
      n.search('AA');
      n.search('AAPL');
      expect(c.read(assetSearchProvider).searching, isTrue);
      await Future.delayed(const Duration(milliseconds: 450));
      verifyNever(() => assets.search('A'));
      expect(c.read(assetSearchProvider).results.single.ticker, 'AAPL');
      expect(c.read(assetSearchProvider).searching, isFalse);
    });

    test('B26: erro de busca é exposto (não engolido)', () async {
      when(() => assets.search(any())).thenThrow(Exception('500'));
      c.read(assetSearchProvider.notifier).search('X');
      await Future.delayed(const Duration(milliseconds: 450));
      expect(c.read(assetSearchProvider).error, isNotNull);
      expect(c.read(assetSearchProvider).results, isEmpty);
    });
  });
}
