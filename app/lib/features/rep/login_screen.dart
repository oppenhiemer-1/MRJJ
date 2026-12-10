import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/env.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/brand_tokens.dart';
import '../../data/providers.dart';
import '../admin/shell/version_gate.dart';
import 'privacy_screen.dart';
import 'widgets/rep_ui.dart';

/// Stitch screen 1: logo tile, title, username/password card, offline footer (plan 10.1).
class RepLoginScreen extends ConsumerStatefulWidget {
  const RepLoginScreen({super.key});

  @override
  ConsumerState<RepLoginScreen> createState() => _RepLoginScreenState();
}

class _RepLoginScreenState extends ConsumerState<RepLoginScreen> {
  final _form = GlobalKey<FormState>();
  final _user = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  Object? _error;

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(sessionProvider.notifier).login(_user.text.trim(), _pass.text);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editServer() async {
    final picked = await showDialog<_ServerChoice>(context: context, builder: (_) => _ServerDialog(current: ref.read(serverProvider)));
    if (picked == null) return;
    await ref.read(serverProvider.notifier).set(picked.url);
    if (mounted) setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final version = ref.watch(installedVersionProvider).value;
    final server = Uri.parse(ref.watch(serverProvider)).host;
    return Scaffold(
      backgroundColor: BrandTokens.ink,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) => SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: RepTokens.margin, vertical: RepTokens.xl),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: c.maxHeight - RepTokens.xl * 2),
              child: Form(
                key: _form,
                child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Column(children: [
                    const SizedBox(height: RepTokens.xl),
                    Container(
                      width: 224,
                      height: 96,
                      padding: const EdgeInsets.all(RepTokens.sm),
                      decoration: repBox(),
                      child: Image.asset('assets/brand/logo.png', fit: BoxFit.contain),
                    ),
                    const SizedBox(height: RepTokens.lg),
                    Text(l.repLoginTitle, textAlign: TextAlign.center, style: RepText.headlineLg()),
                    const SizedBox(height: RepTokens.xs),
                    Text(l.repLoginSubtitle, textAlign: TextAlign.center, style: RepText.body()),
                  ]),
                  const SizedBox(height: RepTokens.xl),
                  Container(
                    padding: const EdgeInsets.all(RepTokens.lg),
                    decoration: repBox(),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      RepField(
                        label: l.username,
                        hint: l.repUsernameHint,
                        controller: _user,
                        validator: (v) => (v ?? '').trim().isEmpty ? l.required : null,
                        onSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: RepTokens.lg),
                      RepField(
                        label: l.password,
                        hint: l.repPasswordHint,
                        controller: _pass,
                        obscure: _obscure,
                        validator: (v) => (v ?? '').isEmpty ? l.required : null,
                        onSubmitted: (_) => _submit(),
                        suffix: IconButton(
                          tooltip: l.repShowPassword,
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: BrandTokens.mute),
                        ),
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: RepTokens.md),
                        Text(context.errorText(_error!), style: RepText.label(BrandTokens.danger)),
                      ],
                      const SizedBox(height: RepTokens.lg),
                      RepButton(label: l.signIn, icon: Icons.login, busy: _busy, onPressed: _submit),
                    ]),
                  ),
                  const SizedBox(height: RepTokens.xl),
                  Column(children: [
                    TextButton(
                      onPressed: () => ref.read(localeProvider.notifier).set(Locale(context.isAr ? 'en' : 'ar')),
                      child: Text(l.language, style: RepText.label(BrandTokens.yellow)),
                    ),
                    TextButton.icon(
                      onPressed: _editServer,
                      icon: const Icon(Icons.dns_outlined, size: 18, color: BrandTokens.mute),
                      // LRI/PDI keep the host name left-to-right inside Arabic text.
                      label: Text(l.repServerLabel('\u2066$server\u2069'), style: RepText.labelSm(BrandTokens.mute)),
                    ),
                    const PrivacyLink(),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Container(width: 10, height: 10, decoration: const BoxDecoration(shape: BoxShape.circle, color: BrandTokens.success)),
                      const SizedBox(width: RepTokens.sm),
                      Text(l.repOfflineFooter(version ?? ''), style: RepText.body()),
                    ]),
                  ]),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Result of the server dialog: a new address, or null to go back to the build's default.
class _ServerChoice {
  const _ServerChoice(this.url);
  final String? url;
}

class _ServerDialog extends StatefulWidget {
  const _ServerDialog({required this.current});

  final String current;

  @override
  State<_ServerDialog> createState() => _ServerDialogState();
}

class _ServerDialogState extends State<_ServerDialog> {
  late final _url = TextEditingController(text: widget.current);
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  void _save() {
    if (_form.currentState!.validate()) Navigator.pop(context, _ServerChoice(Env.normalizeServer(_url.text)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Dialog(
      backgroundColor: BrandTokens.ink2,
      insetPadding: const EdgeInsets.all(RepTokens.margin),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(RepTokens.radiusCard), side: const BorderSide(color: BrandTokens.line, width: 2)),
      child: Padding(
        padding: const EdgeInsets.all(RepTokens.lg),
        child: Form(
          key: _form,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l.repServerTitle, style: RepText.headline()),
            const SizedBox(height: RepTokens.sm),
            Text(l.repServerBody, style: RepText.body()),
            const SizedBox(height: RepTokens.md),
            Directionality(
              textDirection: TextDirection.ltr,
              child: RepField(
                label: l.repServerTitle,
                hint: 'https://',
                controller: _url,
                keyboardType: TextInputType.url,
                validator: (v) => Env.normalizeServer(v ?? '') == null ? l.repServerInvalid : null,
                onSubmitted: (_) => _save(),
              ),
            ),
            const SizedBox(height: RepTokens.lg),
            RepButton(label: l.save, icon: Icons.check, onPressed: _save),
            const SizedBox(height: RepTokens.sm),
            Row(children: [
              Expanded(child: TextButton(onPressed: () => Navigator.pop(context, const _ServerChoice(null)), child: Text(l.repServerReset, style: RepText.label(BrandTokens.yellow)))),
              Expanded(child: TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel, style: RepText.label(BrandTokens.mute)))),
            ]),
          ]),
        ),
      ),
    );
  }
}
