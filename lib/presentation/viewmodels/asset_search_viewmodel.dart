import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/asset_model.dart';
import '../../data/repositories/asset_repository_impl.dart';

class AssetSearchState {
  final String query;
  final List<AssetModel> results;
  final bool searching;
  final String? error;

  const AssetSearchState({
    this.query = '',
    this.results = const [],
    this.searching = false,
    this.error,
  });
}

/// Busca com debounce; resposta atrasada de uma consulta antiga é descartada.
class AssetSearchNotifier extends StateNotifier<AssetSearchState> {
  final Ref _ref;
  Timer? _debounce;

  AssetSearchNotifier(this._ref) : super(const AssetSearchState());

  void search(String raw) {
    final query = raw.trim();
    _debounce?.cancel();
    if (query.isEmpty) {
      state = const AssetSearchState();
      return;
    }
    state = AssetSearchState(
      query: query,
      results: state.results,
      searching: true,
    );
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      try {
        final results = await _ref.read(assetRepositoryProvider).search(query);
        if (!mounted || state.query != query) return;
        state = AssetSearchState(query: query, results: results);
      } catch (_) {
        if (!mounted || state.query != query) return;
        state = AssetSearchState(
          query: query,
          error: 'Erro ao buscar ativos. Tente novamente.',
        );
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

final assetSearchProvider =
    StateNotifierProvider.autoDispose<AssetSearchNotifier, AssetSearchState>(
      (ref) => AssetSearchNotifier(ref),
    );
