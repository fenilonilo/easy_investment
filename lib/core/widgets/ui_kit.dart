import 'package:flutter/foundation.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../../data/models/history_point_model.dart';

/// Marca do app (usada no splash, login e cabeçalhos).
class BrandMark extends StatelessWidget {
  final double size;
  const BrandMark({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: size * 0.4,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      // Gerado por tool/gen_icons.py (mesma arte do ícone do app).
      child: Image.asset('assets/images/logo.png', width: size, height: size),
    );
  }
}

/// Logo do ativo com fallback para iniciais numa cor estável por ticker.
class AssetAvatar extends StatelessWidget {
  final String ticker;
  final String iconUrl;
  final double size;

  const AssetAvatar({
    super.key,
    required this.ticker,
    this.iconUrl = '',
    this.size = 40,
  });

  static const _tints = [
    Color(0xFF4C7DFF),
    Color(0xFF8B5CF6),
    Color(0xFF06B6D4),
    Color(0xFF6366F1),
    Color(0xFF0EA5E9),
    Color(0xFF64748B),
    Color(0xFFA855F7),
  ];
  // Sem vermelho/laranja/verde: não podem ser confundidos com alta/queda.

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final tint =
        _tints[ticker.codeUnits.fold<int>(0, (a, b) => a + b) % _tints.length];
    final letters = ticker.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    final initials = letters.isEmpty
        ? '?'
        : letters.substring(0, letters.length >= 2 ? 2 : 1).toUpperCase();
    final fallback = Container(
      color: tint.withValues(alpha: 0.16),
      width: size,
      height: size,
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: tint,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.34,
          letterSpacing: -0.3,
        ),
      ),
    );
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.45 : 0.14),
            blurRadius: size * 0.3,
            offset: Offset(0, size * 0.12),
            spreadRadius: -size * 0.1,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      // Logo oficial em alta (por ticker) → favicon do site (vem da API) → iniciais.
      child: _logo(logoUrl(ticker), _logo(iconUrl, fallback)),
    );
  }

  /// Logo oficial em alta resolução. Ações da B3 usam o sufixo `.SA` do Yahoo.
  static String logoUrl(String ticker) {
    final t = ticker.toUpperCase();
    // Sufixo de bolsa (ex.: BBAS3.BA) cai; ações da B3 sempre usam `.SA`.
    final base = t.replaceFirst(RegExp(r'\.[A-Z]+$'), '');
    final b3 = RegExp(r'^[A-Z]{4}\d{1,2}[A-Z]?$').hasMatch(base);
    return 'https://financialmodelingprep.com/image-stock/${b3 ? '$base.SA' : t}.png';
  }

  Widget _logo(String url, Widget fallback) {
    if (url.isEmpty) return fallback;
    // Respiro pequeno: logos em forma de palavra (ex.: Ambev) ficam legíveis.
    final pad = EdgeInsets.all(size * 0.08);
    // Web: <img> direto (os CDNs de logo não mandam CORS; o fetch do CanvasKit falharia).
    // O recuo vale só para a imagem carregada; o fallback ocupa a caixa toda.
    return kIsWeb
        ? Image.network(
            url,
            fit: BoxFit.contain,
            webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
            frameBuilder: (_, child, __, ___) =>
                Padding(padding: pad, child: child),
            errorBuilder: (_, __, ___) => fallback,
          )
        : CachedNetworkImage(
            imageUrl: url,
            imageBuilder: (_, provider) => Padding(
              padding: pad,
              child: Image(image: provider, fit: BoxFit.contain),
            ),
            placeholder: (_, __) => const SizedBox.shrink(),
            errorWidget: (_, __, ___) => fallback,
          );
  }
}

/// Variação percentual com seta e fundo suave na cor da tendência.
class ChangePill extends StatelessWidget {
  final double? changePercent;
  final String direction;
  final bool filled;

  const ChangePill({
    super.key,
    required this.changePercent,
    required this.direction,
    this.filled = true,
  });

  @override
  Widget build(BuildContext context) {
    final dir = Formatters.trendOf(changePercent, direction);
    final color = context.palette.trend(dir);
    final icon = dir == 'up'
        ? Icons.arrow_drop_up_rounded
        : dir == 'flat'
        ? Icons.remove_rounded
        : Icons.arrow_drop_down_rounded;
    final label = changePercent == null
        ? '—'
        : Formatters.percent(changePercent!);
    return Container(
      padding: EdgeInsets.fromLTRB(filled ? 4 : 0, 3, filled ? 8 : 0, 3),
      decoration: filled
          ? BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            )
          : null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: dir == 'flat' ? 14 : 20),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
              fontFeatures: AppTheme.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

/// Mini-gráfico sem eixos (lista da Home).
class Sparkline extends StatelessWidget {
  final List<HistoryPointModel> points;
  final Color color;
  final double width;
  final double height;

  const Sparkline({
    super.key,
    required this.points,
    required this.color,
    this.width = 64,
    this.height = 28,
  });

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) return SizedBox(width: width, height: height);
    final spots = [
      for (var i = 0; i < points.length; i++)
        FlSpot(i.toDouble(), points[i].close),
    ];
    return SizedBox(
      width: width,
      height: height,
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineTouchData: const LineTouchData(enabled: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.2,
              color: color,
              barWidth: 1.6,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    color.withValues(alpha: 0.18),
                    color.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ],
        ),
        duration: Duration.zero,
      ),
    );
  }
}

/// Título de seção com ação opcional à direita.
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(20, 24, 12, 8),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -0.2,
              ),
            ),
          ),
          ?trailing,
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}

/// Superfície padrão (cartão com borda fina, sem sombra).
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.symmetric(horizontal: 16),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius = BorderRadius.circular(16);
    return Padding(
      padding: margin,
      child: Material(
        color: p.card,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: p.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

/// Avatar com as iniciais do nome sobre ouro.
class InitialsAvatar extends StatelessWidget {
  final String name;
  final double size;

  /// Foto de perfil; null mostra as iniciais.
  final Uint8List? photo;

  const InitialsAvatar({
    super.key,
    required this.name,
    this.size = 40,
    this.photo,
  });

  static String initialsOf(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    return (parts.first[0] + (parts.length > 1 ? parts.last[0] : ''))
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) => photo != null
      ? ClipOval(
          child: Image.memory(
            photo!,
            width: size,
            height: size,
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
        )
      : Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFD978), AppColors.primaryDark],
            ),
          ),
          child: Text(
            initialsOf(name),
            style: TextStyle(
              color: const Color(0xFF1A1406),
              fontWeight: FontWeight.w800,
              fontSize: size * 0.34,
            ),
          ),
        );
}

/// Botão redondo com borda fina (cabeçalhos).
class RoundIconButton extends StatelessWidget {
  final IconData? icon;
  final Widget? child;
  final String? tooltip;
  final VoidCallback? onTap;
  final bool accent;
  final double size;

  const RoundIconButton({
    super.key,
    this.icon,
    this.child,
    this.tooltip,
    this.onTap,
    this.accent = false,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final btn = Material(
      color: p.surface,
      shape: CircleBorder(side: BorderSide(color: p.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child:
                child ??
                Icon(icon, size: 22, color: accent ? p.brand : p.text2),
          ),
        ),
      ),
    );
    return tooltip == null ? btn : Tooltip(message: tooltip!, child: btn);
  }
}
