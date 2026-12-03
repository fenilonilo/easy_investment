import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/locale_service.dart';
import 'core/theme/theme_service.dart';
import 'data/datasources/dio_client.dart';

class FinanceProApp extends ConsumerWidget {
  const FinanceProApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final locale = ref.watch(localeProvider);
    final router = ref.watch(appRouterProvider);
    // Formatters (%, datas, números compactos) seguem o idioma escolhido no app.
    Intl.defaultLocale = locale.languageCode == 'pt' ? 'pt_BR' : 'en_US';

    return MaterialApp.router(
      title: 'Finance Pro',
      debugShowCheckedModeBanner: false,
      // Scrollbar de desktop no web encosta nos cards; app é mobile-first.
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        scrollbars: false,
      ),
      themeMode: themeMode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      scaffoldMessengerKey: rootMessengerKey,
      routerConfig: router,
    );
  }
}
