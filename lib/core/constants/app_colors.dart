import 'package:flutter/material.dart';

/// Cores fixas da marca e semânticas de mercado.
/// Cores de superfície/texto variam por tema: use `context.palette`.
class AppColors {
  /// Ouro da marca (tema escuro). No claro o tom escurece: `palette.brand`.
  static const Color primary = Color(0xFFF5B529);
  static const Color primaryDark = Color(0xFFC98A04);
  static const Color gain = Color(0xFF1FD196);
  static const Color loss = Color(0xFFFF4D63);
  static const Color warning = Color(0xFFF5A524);
}

/// Acabamento metálico (cartões de ativo e placas de destaque).
@immutable
class MetalStyle {
  /// Gradiente vertical do corpo (topo → base).
  final List<Color> body;

  /// Reflexo suave no canto superior.
  final Color glow;
  final Color ink;
  final Color muted;

  /// Faixa de luz diagonal (alpha do branco).
  final double band;

  /// Opacidade do grão escovado.
  final double grain;

  /// Borda polida (gradiente em volta).
  final List<Color> rim;

  /// Espessura da placa (borda inferior "3D") e sombra no chão.
  final Color edge;
  final Color shadow;

  /// Caixinhas internas (estatísticas, botões).
  final Color box;
  final Color boxLine;
  final Color accent;
  final Color onAccent;
  final Color gain;
  final Color loss;

  const MetalStyle({
    required this.body,
    required this.glow,
    required this.ink,
    required this.muted,
    required this.band,
    required this.grain,
    required this.rim,
    required this.edge,
    required this.shadow,
    required this.box,
    required this.boxLine,
    required this.accent,
    required this.onAccent,
    required this.gain,
    required this.loss,
  });
}

/// Tokens que mudam entre claro/escuro. Acesso: `context.palette`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final bool isDark;
  final Color bg;
  final Color surface;
  final Color card;
  final Color surface2;
  final Color border;
  final Color text;
  final Color text2;
  final Color textMuted;
  final Color brand;
  final Color onBrand;
  final Color gain;
  final Color loss;
  final Color glass;
  final Color glassLine;

  /// Cartões de ativo (grafite no escuro, prata no claro).
  final MetalStyle asset;

  /// Placas de destaque: resumo, cartão do ativo, cartão de membro
  /// (grafite no escuro, champanhe no claro).
  final MetalStyle plate;

  /// Borda dourada da placa de resumo.
  final List<Color> goldRim;

  const AppPalette({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.card,
    required this.surface2,
    required this.border,
    required this.text,
    required this.text2,
    required this.textMuted,
    required this.brand,
    required this.onBrand,
    required this.gain,
    required this.loss,
    required this.glass,
    required this.glassLine,
    required this.asset,
    required this.plate,
    required this.goldRim,
  });

  static const dark = AppPalette(
    isDark: true,
    bg: Color(0xFF12161D),
    surface: Color(0xFF1A1F28),
    card: Color(0xFF1A1F28),
    surface2: Color(0xFF222935),
    border: Color(0xFF2C3441),
    text: Color(0xFFF2F4F7),
    text2: Color(0xFFC3C9D3),
    textMuted: Color(0xFF8C95A3),
    brand: AppColors.primary,
    onBrand: Color(0xFF1A1406),
    gain: AppColors.gain,
    loss: AppColors.loss,
    glass: Color(0xBD1E242F),
    glassLine: Color(0x14FFFFFF),
    asset: MetalStyle(
      body: [Color(0xFF31353E), Color(0xFF1F2229), Color(0xFF15171C)],
      glow: Color(0xFF4C5360),
      ink: Color(0xFFF2F4F7),
      muted: Color(0xFFA3AAB6),
      band: 0.12,
      grain: 0.10,
      rim: [
        Color(0x8CFFFFFF),
        Color(0x0FFFFFFF),
        Color(0x2EFFFFFF),
        Color(0x0DFFFFFF),
      ],
      edge: Color(0xFF0A0C10),
      shadow: Color(0xF2000000),
      box: Color(0x12FFFFFF),
      boxLine: Color(0x0FFFFFFF),
      accent: AppColors.primary,
      onAccent: Color(0xFF1A1406),
      gain: AppColors.gain,
      loss: AppColors.loss,
    ),
    plate: MetalStyle(
      body: [Color(0xFF344056), Color(0xFF222935), Color(0xFF1A1F28)],
      glow: Color(0xFF3E4A62),
      ink: Color(0xFFF2F4F7),
      muted: Color(0xFFAEB6C3),
      band: 0.07,
      grain: 0.08,
      rim: [
        Color(0x33FFFFFF),
        Color(0x0AFFFFFF),
        Color(0x1AFFFFFF),
        Color(0x0AFFFFFF),
      ],
      edge: Color(0xFF0E1116),
      shadow: Color(0xB3000000),
      box: Color(0x12FFFFFF),
      boxLine: Color(0x0FFFFFFF),
      accent: AppColors.primary,
      onAccent: Color(0xFF1A1406),
      gain: Color(0xFF35E0A6),
      loss: Color(0xFFFF6A7D),
    ),
    goldRim: [
      Color(0xFFFFE7A3),
      Color(0xFFF5B529),
      Color(0x26F5B529),
      Color(0xFFC98A04),
      Color(0xFFFFE08A),
    ],
  );

  static const light = AppPalette(
    isDark: false,
    bg: Color(0xFFF2F3F6),
    surface: Color(0xFFFFFFFF),
    card: Color(0xFFFFFFFF),
    surface2: Color(0xFFF2F3F6),
    border: Color(0xFFE3E6EB),
    text: Color(0xFF12151B),
    text2: Color(0xFF3A414D),
    textMuted: Color(0xFF6B7381),
    brand: Color(0xFFC98A04),
    onBrand: Color(0xFF1A1406),
    gain: Color(0xFF059669),
    loss: Color(0xFFE11D48),
    glass: Color(0xC7FFFFFF),
    glassLine: Color(0x1412151B),
    asset: MetalStyle(
      body: [Color(0xFFEEF0F3), Color(0xFFD8DBE1), Color(0xFFC5C9D0)],
      glow: Color(0xFFFFFFFF),
      ink: Color(0xFF15171C),
      muted: Color(0xFF59606C),
      band: 0.6,
      grain: 0.10,
      rim: [
        Color(0xFFFFFFFF),
        Color(0x40FFFFFF),
        Color(0x24141820),
        Color(0xB3FFFFFF),
      ],
      edge: Color(0xFF9EA4AE),
      shadow: Color(0x8C141923),
      box: Color(0x8CFFFFFF),
      boxLine: Color(0x1F141820),
      accent: Color(0xFFC98A04),
      onAccent: Color(0xFFFFFFFF),
      gain: Color(0xFF059669),
      loss: Color(0xFFE11D48),
    ),
    plate: MetalStyle(
      body: [Color(0xFFF6E3B4), Color(0xFFEACB86), Color(0xFFDDB766)],
      glow: Color(0xFFFFF6DC),
      ink: Color(0xFF2A1E06),
      muted: Color(0xFF6E5626),
      band: 0.35,
      grain: 0.10,
      rim: [
        Color(0xB3FFFFFF),
        Color(0x1AFFFFFF),
        Color(0x247A4F00),
        Color(0x80FFFFFF),
      ],
      edge: Color(0xFFB58D3E),
      shadow: Color(0x598A5A00),
      box: Color(0x61FFFFFF),
      boxLine: Color(0x247A4F00),
      accent: Color(0xFF7A4F00),
      onAccent: Color(0xFFFFF6DC),
      gain: Color(0xFF03704F),
      loss: Color(0xFFB4122F),
    ),
    goldRim: [
      Color(0xFFB97A00),
      Color(0xFF8A5A00),
      Color(0x408A5A00),
      Color(0xFFB97A00),
      Color(0xFFE2AE3A),
    ],
  );

  /// Cor de alta/queda/neutro a partir do label de [Formatters.directionLabel].
  Color trend(String dir) => dir == 'up'
      ? gain
      : dir == 'flat'
      ? textMuted
      : loss;

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) =>
      t < 0.5 ? this : (other ?? this);
}

extension PaletteX on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.dark;
}
