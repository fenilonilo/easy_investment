import 'dart:typed_data';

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

  /// Bytes da foto de perfil (null = sem foto, mostra iniciais).
  final Uint8List? avatar;
  final bool avatarBusy;

  const ProfileState({
    this.loading = true,
    this.saving = false,
    this.error,
    this.successMessage,
    this.user,
    this.loadFailed = false,
    this.avatar,
    this.avatarBusy = false,
  });

  ProfileState copyWith({
    bool? loading,
    bool? saving,
    String? error,
    String? successMessage,
    UserModel? user,
    bool? loadFailed,
    Uint8List? avatar,
    bool clearAvatar = false,
    bool? avatarBusy,
  }) => ProfileState(
    loading: loading ?? this.loading,
    saving: saving ?? this.saving,
    error: error,
    successMessage: successMessage,
    user: user ?? this.user,
    loadFailed: loadFailed ?? this.loadFailed,
    avatar: clearAvatar ? null : (avatar ?? this.avatar),
    avatarBusy: avatarBusy ?? this.avatarBusy,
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
      case 413:
      case 415:
        return detail is String ? detail : 'Imagem inválida.';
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
      if (user != null) _loadAvatar();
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
      final updated = user.copyWith(
        email: email,
        investorProfile: investorProfile,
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

  Future<void> _loadAvatar() async {
    try {
      final res = await _ref
          .read(dioClientProvider)
          .get<List<int>>(
            ApiEndpoints.avatar,
            options: Options(responseType: ResponseType.bytes),
          );
      if (!mounted || res.data == null) return;
      state = state.copyWith(avatar: Uint8List.fromList(res.data!));
    } catch (_) {
      // Sem foto (404) ou rede fora: fica com as iniciais.
    }
  }

  /// Envia ou troca a foto. [bytes] já reduzidos pelo picker (≤ 2 MB no back).
  Future<bool> uploadAvatar(Uint8List bytes, String filename) async {
    state = state.copyWith(avatarBusy: true, error: null);
    try {
      await _ref
          .read(dioClientProvider)
          .put(
            ApiEndpoints.avatar,
            data: FormData.fromMap({
              'file': MultipartFile.fromBytes(bytes, filename: filename),
            }),
          );
      if (!mounted) return false;
      state = state.copyWith(
        avatar: bytes,
        avatarBusy: false,
        successMessage: 'Foto atualizada!',
      );
      return true;
    } catch (e) {
      if (mounted) {
        state = state.copyWith(
          avatarBusy: false,
          error: _apiError(e, 'Erro ao enviar a foto.'),
        );
      }
      return false;
    }
  }

  Future<bool> removeAvatar() async {
    state = state.copyWith(avatarBusy: true, error: null);
    try {
      await _ref.read(dioClientProvider).delete(ApiEndpoints.avatar);
      if (!mounted) return false;
      state = state.copyWith(
        clearAvatar: true,
        avatarBusy: false,
        successMessage: 'Foto removida.',
      );
      return true;
    } catch (e) {
      if (mounted) {
        state = state.copyWith(
          avatarBusy: false,
          error: _apiError(e, 'Erro ao remover a foto.'),
        );
      }
      return false;
    }
  }
}

final profileNotifierProvider =
    StateNotifierProvider<ProfileNotifier, ProfileState>(
      (ref) => ProfileNotifier(ref),
    );
