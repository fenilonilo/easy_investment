import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:markdown/markdown.dart' as md;
import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/metal.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../l10n/app_localizations.dart';
import '../../viewmodels/chat_viewmodel.dart';
import 'widgets/session_history_sheet.dart';
import 'widgets/typing_indicator.dart';

class ChatView extends ConsumerStatefulWidget {
  const ChatView({super.key});

  @override
  ConsumerState<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends ConsumerState<ChatView> {
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      // Pergunta vinda de outra tela tem prioridade sobre reabrir a última conversa.
      if (_consumePendingPrompt()) return;
      await ref.read(chatNotifierProvider.notifier).restaurarUltima();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Envia, numa conversa nova, a pergunta deixada por outra tela.
  bool _consumePendingPrompt() {
    final prompt = ref.read(pendingChatPromptProvider);
    if (prompt == null || !mounted) return false;
    ref.read(pendingChatPromptProvider.notifier).state = null;
    final chat = ref.read(chatNotifierProvider.notifier);
    if (ref.read(chatNotifierProvider).typing) chat.cancelar();
    chat.clear();
    chat.send(prompt);
    return true;
  }

  void _send([String? preset]) {
    final text = (preset ?? _ctrl.text).trim();
    if (text.isEmpty) return;
    if (ref.read(chatNotifierProvider).typing) return;
    HapticFeedback.lightImpact();
    _ctrl.clear();
    setState(() {});
    ref.read(chatNotifierProvider.notifier).send(text);
    Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);
  }

  void _scrollToBottom() {
    if (_scroll.hasClients) {
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _abrirHistorico() async {
    HapticFeedback.lightImpact();
    final sessionId = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      builder: (_) => const SessionHistorySheet(),
    );
    if (sessionId == null || !mounted) return;
    await ref.read(chatNotifierProvider.notifier).abrirConversa(sessionId);
    if (!mounted) return;
    Future.delayed(const Duration(milliseconds: 150), _scrollToBottom);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(chatNotifierProvider);
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final streaming = state.streamingText.isNotEmpty;
    // clear() zera a lista; o estado inicial traz só a saudação. Ambos = conversa nova.
    final fresh =
        !state.typing &&
        (state.messages.isEmpty ||
            (state.messages.length == 1 &&
                !state.messages.first.isUser &&
                state.messages.first.text == kChatGreeting));

    ref.listen<ChatState>(chatNotifierProvider, (_, __) {
      Future.delayed(const Duration(milliseconds: 150), _scrollToBottom);
    });
    // Aba já viva: a pergunta pode chegar depois do initState.
    ref.listen<String?>(pendingChatPromptProvider, (_, next) {
      if (next != null) _consumePendingPrompt();
    });

    return Scaffold(
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 16, 12),
              child: Row(
                children: [
                  const _AssistantAvatar(size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.assetAdvisor,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.text,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: state.typing
                                    ? AppColors.warning
                                    : p.gain,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                state.typing
                                    ? (state.toolLabel ?? l10n.thinking)
                                    : l10n.liveMarketData,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: p.textMuted,
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  RoundIconButton(
                    icon: Icons.history_rounded,
                    tooltip: l10n.previousChats,
                    onTap: _abrirHistorico,
                  ),
                  const SizedBox(width: 8),
                  RoundIconButton(
                    icon: Icons.add_rounded,
                    accent: true,
                    tooltip: l10n.newChat,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      ref.read(chatNotifierProvider.notifier).clear();
                    },
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, color: p.border),
          Expanded(
            child: fresh
                ? _EmptyChat(onPick: _send)
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    itemCount: state.messages.length + (state.typing ? 1 : 0),
                    itemBuilder: (_, i) {
                      if (state.typing && i == state.messages.length) {
                        // Enquanto não chega token, indicador; depois, a resposta
                        // parcial vai crescendo na própria bolha.
                        if (!streaming) {
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: state.toolLabel == null
                                  ? const TypingIndicator()
                                  : _ToolChip(label: state.toolLabel!),
                            ),
                          );
                        }
                        return _MessageBubble(
                          message: ChatMessage(
                            text: state.streamingText,
                            isUser: false,
                            timestamp: DateTime.now(),
                          ),
                        );
                      }
                      final msg = state.messages[i];
                      final shown = !msg.isUser && msg.text == kChatGreeting
                          ? ChatMessage(
                              text: l10n.chatGreeting,
                              isUser: false,
                              timestamp: msg.timestamp,
                            )
                          : msg;
                      return _MessageBubble(message: shown);
                    },
                  ),
          ),
          if (state.error != null)
            _ErrorBanner(
              message: state.error!,
              onRetry: state.podeTentarDeNovo && !state.typing
                  ? ref.read(chatNotifierProvider.notifier).tentarDeNovo
                  : null,
              onDismiss: () =>
                  ref.read(chatNotifierProvider.notifier).limparErro(),
            ),
          _InputBar(
            controller: _ctrl,
            typing: state.typing,
            onChanged: () => setState(() {}),
            onSend: _send,
            onStop: ref.read(chatNotifierProvider.notifier).cancelar,
          ),
        ],
      ),
    );
  }
}

class _AssistantAvatar extends StatelessWidget {
  final double size;
  const _AssistantAvatar({this.size = 28});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const LinearGradient(
        colors: [Color(0xFFFFE08A), AppColors.primary, AppColors.primaryDark],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.35),
          blurRadius: size * 0.4,
          offset: Offset(0, size * 0.1),
        ),
      ],
    ),
    child: AssistantIcon(size: size * 0.56, color: const Color(0xFF1A1406)),
  );
}

class _EmptyChat extends StatelessWidget {
  final void Function(String) onPick;
  const _EmptyChat({required this.onPick});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final suggestions = [
      (Icons.insights_rounded, l10n.chatSuggestion1),
      (Icons.school_outlined, l10n.chatSuggestion2),
      (Icons.payments_outlined, l10n.chatSuggestion3),
      (Icons.article_outlined, l10n.chatSuggestion4),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
      children: [
        const Center(child: _AssistantAvatar(size: 56)),
        const SizedBox(height: 16),
        Text(
          l10n.chatEmptyTitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          l10n.chatEmptySubtitle,
          textAlign: TextAlign.center,
          style: TextStyle(color: p.textMuted, height: 1.4),
        ),
        const SizedBox(height: 28),
        for (final (icon, text) in suggestions)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: p.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: p.border),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => onPick(text),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: p.brand.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(icon, size: 18, color: p.brand),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          text,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: p.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool typing;
  final VoidCallback onChanged;
  final void Function([String?]) onSend;
  final VoidCallback onStop;

  const _InputBar({
    required this.controller,
    required this.typing,
    required this.onChanged,
    required this.onSend,
    required this.onStop,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final len = controller.text.length;
    final canSend = typing || controller.text.trim().isNotEmpty;
    return Container(
      decoration: BoxDecoration(color: p.bg),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    onSubmitted: (_) => onSend(),
                    onChanged: (_) => onChanged(),
                    textInputAction: TextInputAction.send,
                    maxLines: 5,
                    minLines: 1,
                    maxLength: kChatMaxMessageLength,
                    decoration: InputDecoration(
                      hintText: l10n.askAboutAsset,
                      // maxLength trunca em silêncio: avisa perto/no limite.
                      counterText: len >= 3800
                          ? '$len/$kChatMaxMessageLength'
                          : '',
                      counterStyle: TextStyle(
                        fontSize: 11,
                        color: len >= kChatMaxMessageLength
                            ? AppColors.loss
                            : p.textMuted,
                      ),
                      helperText: len >= kChatMaxMessageLength
                          ? l10n.charLimitReached(kChatMaxMessageLength)
                          : null,
                      helperStyle: const TextStyle(
                        fontSize: 11,
                        color: AppColors.loss,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      filled: true,
                      fillColor: p.surface,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide(color: p.border),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide(color: p.border),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide(color: p.brand, width: 1.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Material(
                    color: canSend ? p.brand : p.surface2,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: typing ? onStop : () => onSend(),
                      child: SizedBox(
                        width: 44,
                        height: 44,
                        child: Icon(
                          typing ? Icons.stop_rounded : Icons.send_rounded,
                          color: canSend ? p.onBrand : p.textMuted,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l10n.chatDisclaimer,
              style: TextStyle(color: p.textMuted, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolChip extends StatelessWidget {
  final String label;

  const _ToolChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: p.brand.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(strokeWidth: 2, color: p.brand),
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: p.brand,
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onDismiss;
  final VoidCallback? onRetry;

  const _ErrorBanner({
    required this.message,
    required this.onDismiss,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.loss.withValues(alpha: 0.12),
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: AppColors.loss,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 13, color: AppColors.loss),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: Text(
                AppLocalizations.of(context)!.retryAgain,
                style: const TextStyle(fontSize: 13, color: AppColors.loss),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.close_rounded, size: 18),
            color: AppColors.loss,
            onPressed: onDismiss,
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final theme = Theme.of(context);
    final p = context.palette;
    final isDark = theme.brightness == Brightness.dark;
    final codeBg = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);
    final body = theme.textTheme.bodyMedium?.copyWith(
      height: 1.5,
      fontSize: 15,
    );

    final bubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isUser ? p.brand : p.card,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(isUser ? 18 : 6),
          bottomRight: Radius.circular(isUser ? 6 : 18),
        ),
        border: isUser ? null : Border.all(color: p.border),
      ),
      child: isUser
          ? Text(
              message.text,
              style: TextStyle(
                color: p.onBrand,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            )
          : MarkdownBody(
              data: latexLegivel(message.text),
              selectable: true,
              // gitHubWeb habilita tabelas — o agente responde com elas.
              extensionSet: md.ExtensionSet.gitHubWeb,
              styleSheet: MarkdownStyleSheet(
                p: body,
                listBullet: body,
                // Só o peso: o tamanho vem do contexto (15 no texto, 12 na tabela).
                strong: const TextStyle(fontWeight: FontWeight.w700),
                h1: theme.textTheme.titleMedium,
                h2: theme.textTheme.titleMedium,
                h3: theme.textTheme.titleSmall,
                tableHead: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: p.text,
                ),
                tableBody: theme.textTheme.bodySmall?.copyWith(
                  color: p.text,
                  fontSize: 12,
                ),
                tableBorder: TableBorder.all(color: p.border),
                // Colunas no tamanho do conteúdo (tickers e preços não quebram);
                // só textos longos quebram em 100 px. Sobrando, rola na horizontal.
                tableColumnWidth: const MinColumnWidth(
                  IntrinsicColumnWidth(),
                  FixedColumnWidth(100),
                ),
                tableScrollbarThumbVisibility: false,
                tableHeadAlign: TextAlign.left,
                tableCellsPadding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 6,
                ),
                // Contraste explícito: os defaults somem no tema escuro.
                blockquote: body?.copyWith(
                  color: p.text.withValues(alpha: 0.85),
                ),
                blockquoteDecoration: BoxDecoration(
                  color: p.brand.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(4),
                  border: Border(left: BorderSide(color: p.brand, width: 3)),
                ),
                horizontalRuleDecoration: BoxDecoration(
                  border: Border(top: BorderSide(color: p.border, width: 1)),
                ),
                code: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                  backgroundColor: codeBg,
                ),
                codeblockPadding: const EdgeInsets.all(10),
                codeblockDecoration: BoxDecoration(
                  color: codeBg,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
            child: isUser
                ? ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.sizeOf(context).width * 0.78,
                    ),
                    child: bubble,
                  )
                // Resposta do assistente ocupa a largura: tabelas cabem.
                : SizedBox(width: double.infinity, child: bubble),
          ),
        ],
      ),
    );
  }
}

/// O agente às vezes responde com LaTeX (`$$\frac{a}{b}$$`), que o markdown
/// não renderiza. Converte o básico para texto legível.
String latexLegivel(String texto) {
  String limpa(String m) {
    var t = m;
    // \frac{a}{b} -> (a)/(b); repete p/ aninhados simples.
    final frac = RegExp(r'\\frac\{([^{}]*)\}\{([^{}]*)\}');
    for (var i = 0; i < 3; i++) {
      t = t.replaceAllMapped(frac, (x) => '(${x[1]})/(${x[2]})');
    }
    t = t.replaceAllMapped(
      RegExp(r'\\(?:text|mathrm|mathbf|operatorname)\{([^{}]*)\}'),
      (x) => x[1]!,
    );
    const troca = {
      r'\times': '×',
      r'\cdot': '·',
      r'\approx': '≈',
      r'\leq': '≤',
      r'\geq': '≥',
      r'\%': '%',
      r'\$': r'$',
      r'\,': ' ',
      r'\left': '',
      r'\right': '',
    };
    troca.forEach((k, v) => t = t.replaceAll(k, v));
    return t.trim();
  }

  return texto
      .replaceAllMapped(RegExp(r'\$\$([\s\S]+?)\$\$'), (m) => limpa(m[1]!))
      .replaceAllMapped(
        RegExp(r'\\\(([\s\S]+?)\\\)|\\\[([\s\S]+?)\\\]'),
        (m) => limpa(m[1] ?? m[2]!),
      );
}
