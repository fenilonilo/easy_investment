import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/metal.dart';
import '../../../l10n/app_localizations.dart';

class AppShell extends StatelessWidget {
  final StatefulNavigationShell shell;

  const AppShell({super.key, required this.shell});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      // O conteúdo corre por trás da barra flutuante; as telas recebem a
      // altura dela em MediaQuery.padding.bottom.
      extendBody: true,
      body: shell,
      // Degradê para o fundo atrás da barra: o conteúdo some suave sob ela.
      bottomNavigationBar: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      context.palette.bg.withValues(alpha: 0),
                      context.palette.bg.withValues(alpha: 0.92),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            minimum: const EdgeInsets.only(bottom: 14),
            child: Center(
              heightFactor: 1,
              child: PillNav(
                index: shell.currentIndex,
                onSelect: (i) {
                  HapticFeedback.selectionClick();
                  shell.goBranch(i, initialLocation: i == shell.currentIndex);
                },
                items: [
                  (
                    (Color c) =>
                        Icon(Icons.show_chart_rounded, color: c, size: 22),
                    l10n.market,
                  ),
                  (
                    (Color c) => AssistantIcon(color: c, size: 22),
                    l10n.assistant,
                  ),
                  (
                    (Color c) =>
                        Icon(Icons.person_outline_rounded, color: c, size: 22),
                    l10n.account,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Barra de navegação em cápsula de vidro. A aba ativa vira uma pílula
/// dourada que mostra o nome; as outras ficam só no ícone.
class PillNav extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelect;
  final List<(Widget Function(Color), String)> items;

  const PillNav({
    super.key,
    required this.index,
    required this.onSelect,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    const curve = Cubic(0.3, 1.35, 0.5, 1);
    const dur = Duration(milliseconds: 420);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: p.glass,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: p.glassLine),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < items.length; i++)
                Semantics(
                  button: true,
                  selected: i == index,
                  label: items[i].$2,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelect(i),
                    child: AnimatedContainer(
                      duration: dur,
                      curve: curve,
                      height: 48,
                      padding: EdgeInsets.symmetric(
                        horizontal: i == index ? 18 : 15,
                      ),
                      margin: EdgeInsets.only(left: i == 0 ? 0 : 4),
                      // Sombra e gradiente sempre presentes (só a cor muda):
                      // a curva com ricochete passa de 1 e, ao interpolar de
                      // "sem sombra", o desfoque ficaria negativo.
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: i != index
                              ? const [Color(0x00F5B529), Color(0x00F5B529)]
                              : p.isDark
                              ? const [Color(0xFFFFCB52), Color(0xFFF0A90F)]
                              : const [Color(0xFFD99A0E), Color(0xFFB87C02)],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(
                              alpha: i == index ? 0.45 : 0,
                            ),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                            spreadRadius: -8,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          items[i].$1(i == index ? p.onBrand : p.textMuted),
                          AnimatedSize(
                            duration: dur,
                            curve: Curves.easeOutCubic,
                            child: i == index
                                ? Padding(
                                    padding: const EdgeInsets.only(left: 8),
                                    child: Text(
                                      items[i].$2,
                                      style: TextStyle(
                                        color: p.onBrand,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
