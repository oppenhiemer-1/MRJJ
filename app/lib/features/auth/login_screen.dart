import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/brand_tokens.dart';
import '../../data/providers.dart';
import '../../widgets/brand_button.dart';
import '../../widgets/brand_card.dart';
import '../../widgets/brand_inputs.dart';
import '../admin/shell/version_gate.dart';

/// Plan 4.4 / 10.1: logo centred on ink; username + password. No Figma frame — built from the
/// modal/field components.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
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
    final check = ref.watch(versionCheckProvider).value;
    return Scaffold(
      backgroundColor: BrandTokens.ink,
      body: Stack(children: [
        if (check?.status == VersionStatus.blocked)
          UpdateRequired(check: check!)
        else
          Center(
            child: SingleChildScrollView(
              child: SizedBox(
                width: 420,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Image.asset('assets/brand/logo.png', width: 280),
                  const SizedBox(height: BrandTokens.s8),
                  Text(l.loginSubtitle, style: BrandText.body(BrandTokens.mute)),
                  const SizedBox(height: BrandTokens.s28),
                  BrandCard(
                    padding: const EdgeInsets.symmetric(horizontal: BrandTokens.s28, vertical: BrandTokens.s24),
                    border: Border.all(color: BrandTokens.ink3),
                    child: Form(
                      key: _form,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text(l.loginTitle, style: BrandText.modalTitle().copyWith(letterSpacing: context.isAr ? 0 : 1.2)),
                        const SizedBox(height: BrandTokens.s16),
                        LabeledField(
                          label: l.username,
                          child: BrandTextField(
                            controller: _user,
                            autofocus: true,
                            validator: (v) => (v ?? '').trim().isEmpty ? l.required : null,
                            onSubmitted: (_) => _submit(),
                          ),
                        ),
                        const SizedBox(height: BrandTokens.s16),
                        LabeledField(
                          label: l.password,
                          child: BrandTextField(
                            controller: _pass,
                            obscure: _obscure,
                            validator: (v) => (v ?? '').isEmpty ? l.required : null,
                            onSubmitted: (_) => _submit(),
                            suffix: IconButton(
                              onPressed: () => setState(() => _obscure = !_obscure),
                              icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 18, color: BrandTokens.mute),
                            ),
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: BrandTokens.s12),
                          Text(context.errorText(_error!), style: BrandText.cell(BrandTokens.danger)),
                        ],
                        const SizedBox(height: BrandTokens.s24),
                        BrandButton(label: l.signIn, onPressed: _submit, busy: _busy),
                      ]),
                    ),
                  ),
                  const SizedBox(height: BrandTokens.s16),
                  TextButton(
                    onPressed: () => ref.read(localeProvider.notifier).set(Locale(context.isAr ? 'en' : 'ar')),
                    child: Text(l.language, style: BrandText.bodyStrong(BrandTokens.yellow)),
                  ),
                ]),
              ),
            ),
          ),
      ]),
    );
  }
}
