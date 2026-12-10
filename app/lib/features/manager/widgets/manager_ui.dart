import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors.dart';
import '../../../core/l10n/l10n_ext.dart';
import '../../../core/theme/brand_tokens.dart';
import '../../rep/widgets/rep_ui.dart';

/// Shown where manager data could not be loaded. The manager view is online-only (plan 11), so
/// no connection gets its own clear message rather than a generic error.
class ManagerOffline extends StatelessWidget {
  const ManagerOffline({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final offline = ApiException.from(error).isNetwork;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: RepTokens.margin, vertical: RepTokens.xl),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(offline ? Icons.cloud_off_rounded : Icons.error_outline, size: 48, color: offline ? BrandTokens.orange : BrandTokens.danger),
        const SizedBox(height: RepTokens.md),
        Text(offline ? l.mgrOfflineTitle : l.mgrLoadFailed, textAlign: TextAlign.center, style: RepText.headline()),
        const SizedBox(height: RepTokens.xs),
        Text(offline ? l.mgrOfflineBody : context.errorText(error), textAlign: TextAlign.center, style: RepText.body()),
        const SizedBox(height: RepTokens.lg),
        RepButton(label: l.retry, icon: Icons.refresh, expand: false, onPressed: onRetry),
      ]),
    );
  }
}

/// Thin strip above data that is still on screen while the latest refresh failed.
class ManagerStaleBanner extends StatelessWidget {
  const ManagerStaleBanner({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    final offline = ApiException.from(error).isNetwork;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: RepTokens.md, vertical: RepTokens.sm),
      decoration: repBox(color: offline ? BrandTokens.orange : BrandTokens.danger, radius: RepTokens.radiusControl),
      child: Row(children: [
        Icon(offline ? Icons.cloud_off_rounded : Icons.error_outline, size: 18, color: BrandTokens.line),
        const SizedBox(width: RepTokens.sm),
        Expanded(child: Text(offline ? context.l.mgrStaleBanner : context.errorText(error), style: RepText.labelSm(BrandTokens.line))),
      ]),
    );
  }
}

/// Data when there is some (even if the latest refresh failed), else the offline/error state with
/// retry, else a spinner.
Widget managerAsync<T>(AsyncValue<T> v, {required Widget Function(T value) data, required VoidCallback onRetry}) {
  if (v.hasValue) return data(v.requireValue);
  if (v.hasError) return Center(child: ManagerOffline(error: v.error!, onRetry: onRetry));
  return const ManagerLoading();
}

class ManagerLoading extends StatelessWidget {
  const ManagerLoading({super.key});

  @override
  Widget build(BuildContext context) => const Center(
        child: Padding(padding: EdgeInsets.all(RepTokens.xl), child: CircularProgressIndicator(color: BrandTokens.yellow)),
      );
}

/// Headline number card: label, big yellow value, optional note coloured by [noteColor].
class ManagerKpiCard extends StatelessWidget {
  const ManagerKpiCard({super.key, required this.label, required this.value, this.note, this.noteColor = BrandTokens.mute, this.onTap});

  final String label;
  final String value;
  final String? note;
  final Color noteColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => RepCard(
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: RepText.label(BrandTokens.mute)),
          const SizedBox(height: RepTokens.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(value, style: RepText.display()),
          ),
          if (note != null) ...[
            const SizedBox(height: RepTokens.xs),
            Text(note!, maxLines: 2, overflow: TextOverflow.ellipsis, style: RepText.labelSm(noteColor)),
          ],
        ]),
      );
}

/// Status of a live rep: signal lost (red), on shift (green) or off shift (grey).
(String, Color) repStatus(BuildContext context, {required bool signalLost, required bool onShift}) => signalLost
    ? (context.l.signalLost, BrandTokens.danger)
    : onShift
        ? (context.l.onShift, BrandTokens.success)
        : (context.l.offShift, BrandTokens.ink3);

/// Search box styled like the rep Stores screen.
class ManagerSearchField extends StatelessWidget {
  const ManagerSearchField({super.key, required this.controller, required this.hint, required this.onChanged});

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder b(Color c) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(RepTokens.radiusControl), borderSide: BorderSide(color: c, width: RepTokens.border));
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      textInputAction: TextInputAction.search,
      style: RepText.bodyLg(),
      cursorColor: BrandTokens.yellow,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: RepText.bodyLg(BrandTokens.dim),
        prefixIcon: const Icon(Icons.search, color: BrandTokens.mute),
        filled: true,
        fillColor: BrandTokens.ink3,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 13),
        enabledBorder: b(BrandTokens.line),
        focusedBorder: b(BrandTokens.yellow),
      ),
    );
  }
}
