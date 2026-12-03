import 'package:intl/intl.dart';

class Formatters {
  static bool get _en => Intl.getCurrentLocale().startsWith('en');

  /// [code] e a moeda nativa do ativo (ISO 4217); o preco nao e convertido.
  /// USD -> "$1,234.50", BRL -> "R$ 1.234,50"; demais -> "ARS 2,530.00",
  /// porque "$" sozinho e ambiguo (peso argentino, dolar canadense...).
  /// Símbolo da moeda no idioma do app: em pt "US$" (o "$" sozinho é ambíguo
  /// ao lado do real), em en "$"; moedas sem símbolo conhecido usam o código.
  static String _symbol(String code) => switch (code) {
    'BRL' => r'R$',
    'USD' => _en ? r'$' : r'US$',
    'EUR' => '€',
    _ => code,
  };

  /// Preço no idioma do app (mesmo separador de percent/compact):
  /// pt "US$ 345,54" / "R$ 41,14" / "ARS 2.486,00"; en "$345.54" / "ARS 2,486.00".
  static String currency(double value, [String code = 'USD']) {
    final sym = _symbol(code);
    // en_US não separa símbolo do número; código de letras precisa de espaço.
    final spaced = _en && sym.length == 3 && sym != r'US$' ? '$sym ' : sym;
    return NumberFormat.currency(
      locale: Intl.getCurrentLocale(),
      symbol: spaced,
      decimalDigits: 2,
    ).format(value);
  }

  /// "+1,23%" / "-0,40%" / "0,00%" no idioma atual.
  static String percent(double value) {
    final f = NumberFormat('0.00', Intl.getCurrentLocale());
    final sign = value > 0
        ? '+'
        : value < 0
        ? '−'
        : '';
    return '$sign${f.format(value.abs())}%';
  }

  /// 3.100.000.000.000 -> "3,1 tri" (pt) / "3.1T" (en).
  /// "5,02 tri" — com [code], mesmo símbolo de [currency]: "US$ 5,02 tri".
  static String compact(num value, [String? code]) {
    final loc = Intl.getCurrentLocale();
    if (code == null) return NumberFormat.compact(locale: loc).format(value);
    return NumberFormat.compactCurrency(
      locale: loc,
      symbol: _symbol(code),
    ).format(value);
  }

  /// Tipo do Yahoo ("Equity", "ETF"...) no idioma do app.
  static String assetType(String type) {
    if (_en) return type;
    return const {
          'Equity': 'Ação',
          'Fund': 'Fundo',
          'Index': 'Índice',
          'Cryptocurrency': 'Cripto',
          'Currency': 'Moeda',
          'Futures': 'Futuro',
          'Option': 'Opção',
        }[type] ??
        type;
  }

  static String decimal(num value, [int digits = 2]) => NumberFormat(
    '#,##0.${'0' * digits}',
    Intl.getCurrentLocale(),
  ).format(value);

  static String date(String isoDate) {
    try {
      final dt = DateTime.parse(isoDate);
      return DateFormat(_en ? 'MM/dd/yyyy' : 'dd/MM/yyyy').format(dt);
    } catch (_) {
      return isoDate;
    }
  }

  /// Rótulo de eixo/tooltip: hora para intraday, dia/mês para o resto.
  static String chartLabel(String isoDate) {
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      if (isoDate.contains('T')) return DateFormat('dd/MM HH:mm').format(dt);
      return DateFormat(
        _en ? 'MMM d, y' : 'd MMM y',
        Intl.getCurrentLocale(),
      ).format(dt);
    } catch (_) {
      return isoDate;
    }
  }

  static String relativeTime(String isoDate) {
    try {
      final dt = DateTime.parse(isoDate);
      final diff = DateTime.now().difference(dt);
      final ago = _en ? 'ago' : 'atrás';
      if (diff.inMinutes < 1) return _en ? 'now' : 'agora';
      if (diff.inMinutes < 60) return '${diff.inMinutes} min $ago';
      if (diff.inHours < 24) return '${diff.inHours} h $ago';
      if (diff.inDays < 7) return '${diff.inDays} d $ago';
      return date(isoDate);
    } catch (_) {
      return '';
    }
  }

  /// 'up' | 'flat' | 'down'. Desconhecido cai em 'down' (comportamento legado).
  static String directionLabel(String direction) {
    switch (direction.toLowerCase()) {
      case 'subindo':
        return 'up';
      case 'estável':
      case 'estavel':
        return 'flat';
      default:
        return 'down';
    }
  }

  /// Direção pela variação numérica quando existir; senão pelo texto da API.
  static String trendOf(double? changePercent, String direction) {
    if (changePercent == null) return directionLabel(direction);
    if (changePercent > 0) return 'up';
    if (changePercent < 0) return 'down';
    return 'flat';
  }
}
