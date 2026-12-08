import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/l10n_ext.dart';
import '../core/theme/brand_tokens.dart';

const _xlsxMime = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

/// Asks where to save, downloads the workbook, writes it, and reports the outcome in a snackbar.
/// Returns the saved path, or null when the user cancelled.
Future<String?> saveXlsx(BuildContext context, String suggestedName, Future<Uint8List> Function() fetch) async {
  final messenger = ScaffoldMessenger.of(context);
  final l = context.l;
  final errorText = context.errorText;
  final loc = await getSaveLocation(
    suggestedName: suggestedName,
    acceptedTypeGroups: const [XTypeGroup(label: 'Excel', extensions: ['xlsx'])],
  );
  if (loc == null) return null;
  final path = loc.path.toLowerCase().endsWith('.xlsx') ? loc.path : '${loc.path}.xlsx';
  try {
    final bytes = await fetch();
    await XFile.fromData(bytes, mimeType: _xlsxMime, name: suggestedName).saveTo(path);
    messenger.showSnackBar(SnackBar(content: Text(l.exported(path), style: BrandText.body())));
    return path;
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(errorText(e), style: BrandText.body(BrandTokens.danger))));
    return null;
  }
}

/// Shows an error or confirmation message in the page snackbar.
void toast(BuildContext context, String text, {bool error = false}) => ScaffoldMessenger.of(context)
    .showSnackBar(SnackBar(content: Text(text, style: BrandText.body(error ? BrandTokens.danger : BrandTokens.white))));

/// Confirm dialog in the brand modal style; resolves true on confirm.
Future<bool> confirmDialog(BuildContext context, String text, {String? action, bool danger = false}) async {
  final l = context.l;
  final ok = await showDialog<bool>(
    context: context,
    barrierColor: BrandTokens.scrim,
    builder: (c) => AlertDialog(
      backgroundColor: BrandTokens.ink2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(BrandTokens.radiusCard), side: const BorderSide(color: BrandTokens.ink3)),
      content: Text(text, style: BrandText.body()),
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel, style: BrandText.bodyStrong(BrandTokens.mute))),
        TextButton(
          onPressed: () => Navigator.pop(c, true),
          child: Text(action ?? l.confirm, style: BrandText.bodyStrong(danger ? BrandTokens.danger : BrandTokens.yellow)),
        ),
      ],
    ),
  );
  return ok == true;
}
