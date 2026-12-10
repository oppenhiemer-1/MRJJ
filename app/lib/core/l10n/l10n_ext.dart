import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../errors.dart';
import 'app_localizations.dart';

export 'app_localizations.dart';

extension L10nX on BuildContext {
  L10n get l => L10n.of(this);
  bool get isAr => Localizations.localeOf(this).languageCode == 'ar';
  String get _loc => Localizations.localeOf(this).toLanguageTag();

  /// Numbers: Arabic-Indic digits in Arabic (as in the Figma frames), Latin in English.
  String n(num v, {int decimals = 0}) {
    final f = NumberFormat.decimalPatternDigits(locale: isAr ? 'ar_EG' : 'en', decimalDigits: decimals);
    return f.format(v);
  }

  String pct(num v) => n(v, decimals: v % 1 == 0 ? 0 : 1);

  String date(DateTime d) => DateFormat.yMMMd(isAr ? 'ar_EG' : 'en').format(d.toLocal());
  String dateShort(DateTime d) => DateFormat('d MMM', isAr ? 'ar_EG' : 'en').format(d.toLocal());
  String time(DateTime d) => DateFormat.jm(isAr ? 'ar_EG' : 'en').format(d.toLocal());
  String dateTime(DateTime d) => '${date(d)} • ${time(d)}';
  String weekday(DateTime d) => DateFormat.EEEE(isAr ? 'ar' : 'en').format(d);
  String weekdayShort(DateTime d) => DateFormat.E(isAr ? 'ar' : 'en').format(d);
  String get localeTag => _loc;

  String ago(DateTime? t) {
    if (t == null) return l.none;
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return l.agoNow;
    if (d.inHours < 1) return l.agoMinutes(n(d.inMinutes));
    if (d.inDays < 1) return l.agoHours(n(d.inHours));
    return l.agoDays(n(d.inDays));
  }

  String duration(Duration? d) {
    if (d == null) return l.none;
    final m = d.inMinutes;
    return m < 60 ? l.durationMin(n(m)) : l.durationHM(n(m ~/ 60), n(m % 60));
  }

  String errorText(Object error) {
    final e = ApiException.from(error);
    return switch (e.code) {
      'network' => l.errNetwork,
      'unauthorized' when e.message.contains('Wrong') => l.errWrongCredentials,
      'unauthorized' => l.errUnauthorized,
      'account_disabled' => l.errAccountDisabled,
      'forbidden' when e.message.contains('device') => l.errDeviceBound,
      'forbidden' => l.errForbidden,
      'rep_not_allowed' => l.errRepNotAllowed,
      'staff_not_allowed' => l.errStaffNotAllowed,
      'not_found' => l.errNotFound,
      _ => l.errGeneric(e.message),
    };
  }

  String statusLabel(String s) => switch (s) {
        'pending' => l.statusPending,
        'approved' => l.statusApproved,
        'rejected' => l.statusRejected,
        'open' => l.statusOpen,
        'done' => l.statusDone,
        'cancelled' => l.statusCancelled,
        _ => s,
      };

  String priorityLabel(String p) => switch (p) { 'low' => l.priorityLow, 'high' => l.priorityHigh, _ => l.priorityNormal };

  String taskTypeLabel(String t) => switch (t) {
        'cover_territory' => l.typeCoverTerritory,
        'update_store' => l.typeUpdateStore,
        _ => l.typeVisitStore,
      };

  String metricLabel(String m) => m == 'visits' ? l.metricVisits : l.metricNewStores;
  String periodLabel(String p) => switch (p) { 'daily' => l.periodDaily, 'weekly' => l.periodWeekly, _ => l.periodMonthly };
  String roleLabel(String r) => switch (r) { 'admin' => l.roleAdmin, 'supervisor' => l.roleSupervisor, _ => l.roleRep };
}
