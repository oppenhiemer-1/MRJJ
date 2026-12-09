import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/brand_tokens.dart';
import '../../data/providers.dart';
import '../admin/shell/version_gate.dart';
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

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final version = ref.watch(installedVersionProvider).value;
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
