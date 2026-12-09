/// Iraqi mobile numbers (plan 13): accept 07XXXXXXXXX or +9647XXXXXXXXX, spaces and dashes ignored,
/// Arabic-Indic digits allowed. Returns the +9647XXXXXXXXX form, or null when invalid.
/// Mirrors server/src/lib/phone.ts.
String? normalizePhone(String raw) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  final s = raw.split('').map((c) {
    final i = arabic.indexOf(c);
    return i >= 0 ? '$i' : c;
  }).join().replaceAll(RegExp(r'[\s\-]'), '');
  final local = RegExp(r'^07(\d{9})$').firstMatch(s);
  if (local != null) return '+9647${local.group(1)}';
  final intl = RegExp(r'^\+9647(\d{9})$').firstMatch(s);
  if (intl != null) return '+9647${intl.group(1)}';
  return null;
}

/// Shows +9647XXXXXXXXX the way people write it locally: 07XX XXX XXXX.
String displayPhone(String phone) {
  final m = RegExp(r'^\+9647(\d{2})(\d{3})(\d{4})$').firstMatch(phone);
  return m == null ? phone : '07${m.group(1)} ${m.group(2)} ${m.group(3)}';
}
