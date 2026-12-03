import 'package:easy_finance/core/theme/locale_service.dart';
import 'package:easy_finance/core/widgets/flip_card.dart';
import 'package:easy_finance/data/datasources/user_storage_service.dart';
import 'package:easy_finance/l10n/app_localizations.dart';
import 'package:easy_finance/presentation/views/account/account_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/t2_profile_fakes.dart';

void main() {
  testWidgets('trocar idioma na Conta traduz a tela PT <-> EN', (t) async {
    t.view.physicalSize = const Size(1200, 4000);
    addTearDown(t.view.resetPhysicalSize);
    await t.pumpWidget(ProviderScope(
      overrides: [
        userStorageServiceProvider
            .overrideWithValue(T2InMemoryUserStorage(stored: t2User)),
      ],
      child: Consumer(
        builder: (_, ref, __) => MaterialApp(
          locale: ref.watch(localeProvider),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const AccountView(),
        ),
      ),
    ));
    await t.pumpAndSettle();
    expect(find.text('Conta'), findsOneWidget);
    // Configurações ficam no verso do cartão de membro.
    await t.tap(find.text('Configurações'));
    await t.pumpAndSettle();
    expect(find.text('Escuro'), findsOneWidget);

    await t.tap(find.text('English'));
    await t.pumpAndSettle();
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('Escuro'), findsNothing);

    await t.tap(find.text('Português'));
    await t.pumpAndSettle();
    expect(find.text('Conta'), findsOneWidget);

    // Toque no canto do cartão: volta para a frente; de novo: vira.
    final card = find
        .descendant(of: find.byType(FlipCard), matching: find.byType(SizedBox))
        .first;
    await t.tapAt(t.getRect(card).bottomRight - const Offset(4, 4));
    await t.pumpAndSettle();
    expect(find.text('Configurações'), findsOneWidget);
    expect(find.text('Escuro'), findsNothing);
    await t.tapAt(t.getRect(card).topLeft + const Offset(4, 4));
    await t.pumpAndSettle();
    expect(find.text('Escuro'), findsOneWidget);
  });
}
