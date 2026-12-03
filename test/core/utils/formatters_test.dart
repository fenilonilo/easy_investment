import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:easy_finance/core/utils/formatters.dart';

void main() {
  group('B23: Formatters.currency usa a moeda nativa do ativo', () {
    tearDown(() => Intl.defaultLocale = null);
    String norm(String s) => s.replaceAll(RegExp(r'\s'), ' ');

    test('pt_BR: BRL, USD e outras no separador do app', () {
      Intl.defaultLocale = 'pt_BR';
      expect(norm(Formatters.currency(49.12, 'BRL')), r'R$ 49,12');
      expect(norm(Formatters.currency(345.54, 'USD')), r'US$ 345,54');
      expect(norm(Formatters.currency(2486, 'ARS')), 'ARS 2.486,00');
    });

    test('en_US: USD sem prefixo US, outras com código', () {
      Intl.defaultLocale = 'en_US';
      expect(Formatters.currency(333.02, 'USD'), r'$333.02');
      expect(Formatters.currency(1000.99), r'$1,000.99');
      expect(Formatters.currency(0), r'$0.00');
      expect(norm(Formatters.currency(2486, 'ARS')), 'ARS 2,486.00');
      expect(Formatters.currency(49.12, 'BRL'), r'R$49.12');
    });
  });


  group('Formatters.date', () {
    setUpAll(() => initializeDateFormatting('pt_BR'));
    tearDown(() => Intl.defaultLocale = null);

    test('pt_BR: dd/MM/yyyy', () {
      Intl.defaultLocale = 'pt_BR';
      expect(Formatters.date('2024-01-15'), '15/01/2024');
    });

    test('en_US: MM/dd/yyyy (segue o idioma do app)', () {
      Intl.defaultLocale = 'en_US';
      expect(Formatters.date('2024-01-15'), '01/15/2024');
    });

    test('retorna string original para data inválida', () {
      expect(Formatters.date('data-invalida'), 'data-invalida');
    });
  });

  group('Formatters.relativeTime', () {
    test('retorna string vazia para data inválida', () {
      expect(Formatters.relativeTime('nao-e-uma-data'), '');
    });
  });

  group('Formatters.directionLabel', () {
    test('retorna up para subindo em minúsculo', () {
      expect(Formatters.directionLabel('subindo'), 'up');
    });

    test('retorna up para SUBINDO em maiúsculo', () {
      expect(Formatters.directionLabel('SUBINDO'), 'up');
    });

    test('retorna down para qualquer outro valor', () {
      expect(Formatters.directionLabel('descendo'), 'down');
    });

    test('retorna down para string vazia', () {
      expect(Formatters.directionLabel(''), 'down');
    });

    test('retorna down para valor aleatório', () {
      expect(Formatters.directionLabel('lateral'), 'down');
    });
  });

  group('compact com moeda e assetType', () {
    tearDown(() => Intl.defaultLocale = null);
    test('pt_BR', () {
      Intl.defaultLocale = 'pt_BR';
      expect(
        Formatters.compact(5.02e12, 'USD').replaceAll(RegExp(r'\s'), ' '),
        r'US$ 5,02 tri',
      );
      expect(Formatters.compact(1.2e9, 'BRL'), startsWith('R\$'));
      expect(Formatters.compact(5.02e12, 'USD'), contains('tri'));
      expect(Formatters.assetType('Equity'), 'Ação');
      expect(Formatters.assetType('ETF'), 'ETF');
    });
    test('en_US mantém o tipo original', () {
      Intl.defaultLocale = 'en_US';
      expect(Formatters.assetType('Equity'), 'Equity');
    });
  });

  test('decimal agrupa milhar no idioma do app (eixo do gráfico)', () {
    Intl.defaultLocale = 'pt_BR';
    addTearDown(() => Intl.defaultLocale = null);
    expect(Formatters.decimal(2604), '2.604,00');
    expect(Formatters.decimal(38.484), '38,48');
  });
}
