import 'package:easy_finance/l10n/app_localizations.dart';
import 'package:easy_finance/presentation/views/auth/register_view.dart';
import 'package:easy_finance/presentation/viewmodels/auth_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'login_view_test.dart' show FakeAuthNotifier;

void main() {
  testWidgets('data escolhida no calendario aparece no campo', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [authNotifierProvider.overrideWith((ref) => FakeAuthNotifier())],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        home: const RegisterView(),
      ),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.calendar_today_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('17'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final initialYear = DateTime.now().year - 25;
    expect(find.text('17/01/$initialYear'), findsOneWidget);
  });
}
