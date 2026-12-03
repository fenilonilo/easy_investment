import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/api_endpoints.dart';
import '../../data/datasources/dio_client.dart';
import '../../data/datasources/user_storage_service.dart';
import '../../data/models/user_model.dart';

class ProfileState {
  final bool loading;
  final bool saving;
  final String? error;
  final String? successMessage;
  final UserModel? user;
  final bool loadFailed;

  const ProfileState({
    this.loading = true,
    this.saving = false,
    this.error,
    this.successMessage,
    this.user,
    this.loadFailed = false,
  });

  ProfileState copyWith({
    bool? loading,
    bool? saving,
    String? error,
    String? successMessage,
    UserModel? user,
    bool? loadFailed,
  }) => ProfileState(
    loading: loading ?? this.loading,
    saving: saving ?? this.saving,
    error: error,
    successMessage: successMessage,
    user: user ?? this.user,
    loadFailed: loadFailed ?? this.loadFailed,
  );
}

// Mensagem do back (400 com detail) ou texto por status.
String _apiError(Object e, String fallback) {
  if (e is DioException) {
    final data = e.response?.data;
    final detail = data is Map ? data['detail'] : null;
    switch (e.response?.statusCode) {
      case 400:
        return detail is String ? detail : 'Dados inválidos.';
      case 404:
        return 'Usuário não encontrado.';
      case 422:
        return 'Dados inválidos.';
    }
    if (e.response == null) return 'Sem conexão com o servidor.';
  }
  return fallback;
}

class ProfileNotifier extends StateNotifier<ProfileState> {
  final Ref _ref;

  ProfileNotifier(this._ref) : super(const ProfileState()) {
    _init();
  }

  Future<void> reload() {
    state = state.copyWith(loading: true, loadFailed: false);
    return _init();
  }

  Future<void> _init() async {
    try {
      final user = await _ref.read(userStorageServiceProvider).readUser();
      if (!mounted) return;
      state = state.copyWith(loading: false, user: user);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        loading: false,
        loadFailed: true,
        error: 'Erro ao carregar perfil.',
      );
    }
  }

  /// Retorna true so se o PUT foi enviado e salvo.
  Future<bool> updateProfile({
    required String email,
    required String investorProfile,
  }) async {
    final user = state.user;
    if (user == null) {
      state = state.copyWith(
        error: 'Dados do usuário indisponíveis. Saia e entre novamente.',
      );
      return false;
    }
    state = state.copyWith(saving: true, error: null);
    try {
      final dio = _ref.read(dioClientProvider);
      await dio.put(
        ApiEndpoints.updateUser(user.id),
        data: {
          'id': user.id,
          'name': user.name,
          'email': email,
          'investor_profile': investorProfile,
        },
      );
      final updated = UserModel(
        id: user.id,
        name: user.name,
        email: email,
        birthDate: user.birthDate,
        investorProfile: investorProfile,
        isActive: user.isActive,
      );
      await _ref.read(userStorageServiceProvider).saveUser(updated);
      state = state.copyWith(
        saving: false,
        user: updated,
        successMessage: 'Perfil atualizado!',
      );
      return true;
    } catch (e) {
      state = state.copyWith(
        saving: false,
        error: _apiError(e, 'Erro ao atualizar perfil.'),
      );
      return false;
    }
  }
}

final profileNotifierProvider =
    StateNotifierProvider<ProfileNotifier, ProfileState>(
      (ref) => ProfileNotifier(ref),
    );
