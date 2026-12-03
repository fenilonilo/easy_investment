import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/locale_service.dart';
import '../../../core/theme/theme_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/flip_card.dart';
import '../../../core/widgets/metal.dart';
import '../../../core/widgets/shimmer_loading.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../data/models/user_model.dart';
import '../../../l10n/app_localizations.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/profile_viewmodel.dart';

const appVersion = '1.1.0';
const _cardH = 440.0;
const _cardMaxW = 420.0;

class AccountView extends ConsumerWidget {
  const AccountView({super.key});

  static String? profileLabel(AppLocalizations l10n, String? v) => switch (v) {
    'CONSERVATIVE' => l10n.conservative,
    'MODERATE' => l10n.moderate,
    'AGGRESSIVE' => l10n.aggressive,
    _ => null,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(profileNotifierProvider);
    final p = context.palette;

    ref.listen<ProfileState>(profileNotifierProvider, (_, s) {
      final msg = s.successMessage ?? s.error;
      if (msg == null) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
    });

    final user = state.user;
    // Mesma grade do cartão (FlipCard: largura - 40, até _cardMaxW) e da Home.
    Widget column(Widget child) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _cardMaxW),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.only(
            top: 12,
            bottom: MediaQuery.paddingOf(context).bottom + 24,
          ),
          children: [
            column(
              Text(
                l10n.account,
                style: TextStyle(
                  color: p.text,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (state.loading)
              column(const ShimmerBox(height: _cardH, radius: 28))
            else if (user == null)
              column(
                Text(
                  'Dados do usuário indisponíveis. Saia e entre novamente.',
                  style: TextStyle(color: p.textMuted, fontSize: 13),
                ),
              )
            else
              FlipCard(
                height: _cardH,
                maxWidth: _cardMaxW,
                semanticLabel: l10n.tapForSettings,
                front: _MemberFront(user: user),
                back: _MemberBack(
                  user: user,
                  saving: state.saving,
                  onEditEmail: () => _editEmail(context, ref, user),
                ),
              ),
            const SizedBox(height: 18),
            column(
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: p.loss,
                  backgroundColor: p.surface,
                  side: BorderSide(color: p.border),
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: Text(l10n.logoutAccount),
                onPressed: () => _confirmLogout(context, ref),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              '${l10n.appTitle} ${l10n.version.toLowerCase()} $appVersion',
              textAlign: TextAlign.center,
              style: TextStyle(color: p.textMuted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    HapticFeedback.mediumImpact();
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.logout),
        content: Text(l10n.logoutConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.loss),
            child: Text(l10n.logout),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await ref.read(authNotifierProvider.notifier).logout();
      if (context.mounted) context.go('/login');
    }
  }

  Future<void> _editEmail(
    BuildContext context,
    WidgetRef ref,
    UserModel user,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final ctrl = TextEditingController(text: user.email);
    final formKey = GlobalKey<FormState>();
    final email = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.editEmail),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: ctrl,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            validator: (v) => Validators.email(v, l10n),
            decoration: InputDecoration(
              labelText: l10n.email,
              prefixIcon: const Icon(Icons.alternate_email_rounded),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(ctx, ctrl.text.trim());
              }
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (email == null || email == user.email) return;
    await ref
        .read(profileNotifierProvider.notifier)
        .updateProfile(email: email, investorProfile: user.investorProfile);
  }
}

/// Frente do cartão de membro: foto, nome, nascimento e perfil.
class _MemberFront extends StatelessWidget {
  final UserModel user;
  const _MemberFront({required this.user});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final m = context.palette.plate;
    final flip = FlipCard.of(context);
    return GestureDetector(
      onTap: flip?.toggle,
      child: MetalSurface(
        style: m,
        radius: 28,
        raised: true,
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  l10n.appTitle,
                  style: TextStyle(
                    color: m.accent,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Spacer(),
                const _EmvChip(),
              ],
            ),
            const SizedBox(height: 22),
            _Photo(name: user.name),
            const SizedBox(height: 16),
            Text(
              user.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: m.ink,
                fontSize: 23,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              user.email,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: m.muted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _Fact(
                    icon: Icons.cake_outlined,
                    label: l10n.bornLabel,
                    value: Formatters.date(user.birthDate),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Fact(
                    icon: Icons.shield_outlined,
                    label: l10n.investorMember,
                    value:
                        AccountView.profileLabel(l10n, user.investorProfile) ??
                        '—',
                  ),
                ),
              ],
            ),
            const Spacer(),
            OutlinedButton.icon(
              onPressed: flip?.toggle,
              style: OutlinedButton.styleFrom(
                foregroundColor: m.accent,
                side: BorderSide(color: m.accent.withValues(alpha: 0.4)),
                shape: const StadiumBorder(),
                visualDensity: VisualDensity.compact,
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
              ),
              icon: const Icon(Icons.flip_rounded, size: 16),
              label: Text(l10n.settingsHint),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmvChip extends StatelessWidget {
  const _EmvChip();

  @override
  Widget build(BuildContext context) => Container(
    width: 38,
    height: 28,
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(7),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFE08A), AppColors.primaryDark],
      ),
      border: Border.all(color: Colors.black.withValues(alpha: 0.15)),
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: const Color(0x591A1406)),
      ),
    ),
  );
}

/// Foto (ou iniciais) num disco grafite com anel de ouro. Toque: trocar/remover.
class _Photo extends ConsumerWidget {
  final String name;
  const _Photo({required this.name});

  Future<void> _pick(WidgetRef ref, ImageSource source) async {
    // 512 px / q85: foto de cartão fica bem abaixo do limite de 2 MB do back.
    final file = await ImagePicker().pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (file == null) return;
    await ref
        .read(profileNotifierProvider.notifier)
        .uploadAvatar(await file.readAsBytes(), file.name);
  }

  void _menu(BuildContext context, WidgetRef ref, bool hasPhoto) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet<void>(
      context: context,
      // Acima da barra de navegação flutuante do shell.
      useRootNavigator: true,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                l10n.photoChange,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.photoGallery),
              onTap: () {
                Navigator.pop(sheet);
                _pick(ref, ImageSource.gallery);
              },
            ),
            if (!kIsWeb)
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: Text(l10n.photoCamera),
                onTap: () {
                  Navigator.pop(sheet);
                  _pick(ref, ImageSource.camera);
                },
              ),
            if (hasPhoto)
              ListTile(
                leading: const Icon(
                  Icons.delete_outline,
                  color: AppColors.loss,
                ),
                title: Text(
                  l10n.photoRemove,
                  style: const TextStyle(color: AppColors.loss),
                ),
                onTap: () {
                  Navigator.pop(sheet);
                  ref.read(profileNotifierProvider.notifier).removeAvatar();
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photo = ref.watch(profileNotifierProvider.select((s) => s.avatar));
    final busy = ref.watch(profileNotifierProvider.select((s) => s.avatarBusy));
    return GestureDetector(
      onTap: busy ? null : () => _menu(context, ref, photo != null),
      child: Stack(
        children: [
          Container(
            width: 108,
            height: 108,
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(
                startAngle: 3.5,
                endAngle: 3.5 + 6.2832,
                colors: [
                  AppColors.primary,
                  Color(0xFFFFE7A3),
                  AppColors.primaryDark,
                  AppColors.primary,
                ],
                tileMode: TileMode.repeated,
              ),
            ),
            child: Container(
              alignment: Alignment.center,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF1E242F), width: 3),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF3A4558), Color(0xFF1E242F)],
                ),
              ),
              child: busy
                  ? const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : photo != null
                  ? Image.memory(
                      photo,
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                    )
                  : Text(
                      InitialsAvatar.initialsOf(name),
                      style: const TextStyle(
                        color: Color(0xFFF2F4F7),
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
          ),
          // Selo de câmera: indica que a foto é editável.
          Positioned(
            right: 2,
            bottom: 2,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary,
                border: Border.all(color: const Color(0xFF1E242F), width: 2),
              ),
              child: const Icon(
                Icons.photo_camera_rounded,
                size: 16,
                color: Color(0xFF1A1406),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _Fact({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final m = context.palette.plate;
    return MetalBox(
      style: m,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: m.accent),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: m.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: m.ink,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              fontFeatures: AppTheme.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

/// Verso: configurações da conta.
class _MemberBack extends ConsumerWidget {
  final UserModel user;
  final bool saving;
  final VoidCallback onEditEmail;
  const _MemberBack({
    required this.user,
    required this.saving,
    required this.onEditEmail,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final p = context.palette;
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    final lang = ref.watch(localeProvider).languageCode;
    Widget label(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(2, 12, 2, 6),
      child: Text(
        t,
        style: TextStyle(
          color: p.textMuted,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: p.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.4 : 0.1),
            blurRadius: 32,
            offset: const Offset(0, 18),
            spreadRadius: -14,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.settings,
                  style: TextStyle(
                    color: p.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (saving)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: SizedBox.square(
                    dimension: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: p.textMuted,
                    ),
                  ),
                ),
              RoundIconButton(
                icon: Icons.flip_rounded,
                size: 36,
                tooltip: l10n.backToCard,
                onTap: FlipCard.of(context)?.toggle,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Material(
            color: p.surface2,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: saving ? null : onEditEmail,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: p.brand.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(
                        Icons.alternate_email_rounded,
                        size: 16,
                        color: p.brand,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.email,
                            style: TextStyle(
                              color: p.textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            user.email,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: p.text,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.edit_outlined, size: 18, color: p.textMuted),
                  ],
                ),
              ),
            ),
          ),
          label(l10n.investorProfile),
          _Seg<String>(
            value: user.investorProfile,
            enabled: !saving,
            items: [
              ('CONSERVATIVE', l10n.conservative),
              ('MODERATE', l10n.moderate),
              ('AGGRESSIVE', l10n.aggressive),
            ],
            onChanged: (v) => ref
                .read(profileNotifierProvider.notifier)
                .updateProfile(email: user.email, investorProfile: v),
          ),
          label(l10n.theme),
          _Seg<bool>(
            value: isDark,
            items: [(true, l10n.themeDark), (false, l10n.themeLight)],
            onChanged: (_) => ref.read(themeProvider.notifier).toggle(),
          ),
          label(l10n.language),
          _Seg<String>(
            value: lang,
            items: const [('pt', 'Português'), ('en', 'English')],
            onChanged: (v) =>
                ref.read(localeProvider.notifier).setLocale(Locale(v)),
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_outline_rounded, size: 14, color: p.textMuted),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.privacyDesc,
                  style: TextStyle(
                    color: p.textMuted,
                    fontSize: 11.5,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Seletor segmentado compacto; o item ativo vira uma pílula na cor da marca.
class _Seg<T> extends StatelessWidget {
  final List<(T, String)> items;
  final T value;
  final ValueChanged<T> onChanged;
  final bool enabled;
  const _Seg({
    required this.items,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.surface2,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final (v, text) in items)
            Expanded(
              child: Semantics(
                button: true,
                selected: v == value,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: !enabled || v == value
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          onChanged(v);
                        },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: v == value ? p.brand : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      text,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: v == value ? p.onBrand : p.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
