import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/datasources/secure_storage_service.dart';
import '../../data/models/asset_quote_model.dart';
import '../../presentation/views/account/account_view.dart';
import '../../presentation/views/asset/asset_detail_view.dart';
import '../../presentation/views/auth/login_view.dart';
import '../../presentation/views/auth/register_view.dart';
import '../../presentation/views/chat/chat_view.dart';
import '../../presentation/views/home/home_view.dart';
import '../../presentation/views/search/asset_search_view.dart';
import '../../presentation/views/shared/app_shell.dart';
import '../../presentation/views/splash/splash_view.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) async {
      final storage = ref.read(secureStorageServiceProvider);
      final hasToken = await storage.hasToken();
      final loc = state.uri.path;
      const publicRoutes = ['/', '/login', '/register'];
      if (!hasToken && !publicRoutes.contains(loc)) return '/login';
      if (hasToken && (loc == '/login' || loc == '/register')) return '/home';
      // Abas antigas (Perfil/Config) viraram a aba Conta.
      if (loc == '/profile' || loc == '/config') return '/account';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashView()),
      GoRoute(path: '/login', builder: (_, __) => const LoginView()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterView()),
      GoRoute(path: '/search', builder: (_, __) => const AssetSearchView()),
      GoRoute(
        path: '/asset/:ticker',
        builder: (_, s) => AssetDetailView(
          ticker: s.pathParameters['ticker']!,
          initial: s.extra is AssetQuoteModel
              ? s.extra as AssetQuoteModel
              : null,
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (_, __) => const HomeView()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/chat', builder: (_, __) => const ChatView()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/account',
                builder: (_, __) => const AccountView(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(),
      body: Center(child: Text('Página não encontrada: ${state.uri.path}')),
    ),
  );
});
