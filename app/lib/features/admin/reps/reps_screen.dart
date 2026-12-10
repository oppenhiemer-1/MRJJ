import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n_ext.dart';
import '../../../core/router.dart';
import '../../../core/theme/brand_tokens.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../widgets/brand_button.dart';
import '../../../widgets/brand_card.dart';
import '../../../widgets/brand_chips.dart';
import '../../../widgets/brand_inputs.dart';
import '../../../widgets/brand_modal.dart';
import '../../../widgets/brand_table.dart';
import '../../../widgets/feedback.dart';
import '../../../widgets/states.dart';
import '../../../widgets/status_pill.dart';
import 'user_form.dart';

/// Shared row actions for a user (edit, unbind device, deactivate / activate).
Future<bool> runUserAction(BuildContext context, WidgetRef ref, AppUser u, String action) async {
  final l = context.l;
  final api = ref.read(adminApiProvider);
  switch (action) {
    case 'edit':
      return await BrandModal.show<bool>(context, UserFormModal(user: u)) == true;
    case 'unbind':
      if (!await confirmDialog(context, l.unbindConfirm, action: l.unbindDevice)) return false;
      await api.unbindDevice(u.id);
      if (context.mounted) toast(context, l.deviceUnbound);
      return true;
    case 'deactivate':
      if (!await confirmDialog(context, l.deactivateConfirm, action: l.deactivate, danger: true)) return false;
      await api.deactivate(u.id);
      return true;
    case 'activate':
      await api.activate(u.id);
      return true;
  }
  return false;
}

List<PopupMenuEntry<String>> userActionItems(BuildContext context, AppUser u) {
  final l = context.l;
  return [
    PopupMenuItem(value: 'edit', child: Text(l.edit, style: BrandText.body())),
    if (u.boundDeviceId != null) PopupMenuItem(value: 'unbind', child: Text(l.unbindDevice, style: BrandText.body())),
    if (u.isActive)
      PopupMenuItem(value: 'deactivate', child: Text(l.deactivate, style: BrandText.body(BrandTokens.danger)))
    else
      PopupMenuItem(value: 'activate', child: Text(l.activate, style: BrandText.body(BrandTokens.success))),
  ];
}

/// Reps management (plan 10.4; no Figma frame — built from the Stores registry components).
class RepsScreen extends ConsumerStatefulWidget {
  const RepsScreen({super.key, this.initialQuery});

  final String? initialQuery;

  @override
  ConsumerState<RepsScreen> createState() => _RepsScreenState();
}

class _RepsScreenState extends ConsumerState<RepsScreen> {
  late String _q = widget.initialQuery ?? '';
  String? _role = 'rep';
  bool? _active;
  final _rows = <AppUser>[];
  String? _cursor;
  bool _loading = false;
  Object? _error;
  int _gen = 0;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _reload() async {
    final g = ++_gen;
    setState(() {
      _rows.clear();
      _cursor = null;
      _error = null;
    });
    await _load(g, first: true);
  }

  Future<void> _load(int g, {bool first = false}) async {
    if (!first && (_loading || _cursor == null)) return;
    setState(() => _loading = true);
    try {
      final p = await ref.read(adminApiProvider).users(cursor: _cursor, role: _role, q: _q, active: _active, limit: 100);
      if (!mounted || g != _gen) return;
      setState(() {
        _rows.addAll(p.items);
        _cursor = p.nextCursor;
      });
    } catch (e) {
      if (mounted && g == _gen) setState(() => _error = e);
    } finally {
      if (mounted && g == _gen) setState(() => _loading = false);
    }
  }

  Future<void> _action(AppUser u, String a) async {
    try {
      if (await runUserAction(context, ref, u, a)) {
        ref.invalidate(repsProvider);
        await _reload();
      }
    } catch (e) {
      if (mounted) toast(context, context.errorText(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ar = context.isAr;
    final territories = {for (final t in ref.watch(territoriesProvider).value ?? const <Territory>[]) t.id: t.name(ar)};
    final isAdmin = ref.watch(sessionProvider).value?.role == Role.admin;
    return Padding(
      padding: const EdgeInsets.fromLTRB(BrandTokens.pagePadH, BrandTokens.pagePadTop, BrandTokens.pagePadH, BrandTokens.pagePadBottom),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PageHeading(
          title: l.navReps,
          subtitle: l.repsSubtitle(context.n(_rows.length)),
          actions: [
            if (isAdmin)
              BrandButton(
                label: l.addUser,
                onPressed: () async {
                  if (await BrandModal.show<bool>(context, const UserFormModal()) == true) _reload();
                },
              ),
          ],
        ),
        const SizedBox(height: BrandTokens.sectionGap),
        Row(children: [
          SizedBox(
            width: 300,
            child: SearchInput(
              hint: l.repSearchHint,
              initial: _q,
              onChanged: (v) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 400), () {
                  _q = v.trim();
                  _reload();
                });
              },
            ),
          ),
          const SizedBox(width: BrandTokens.s12),
          FilterDropdownChip<String>(
            label: l.allRoles,
            allLabel: l.allRoles,
            value: _role,
            options: [for (final r in Role.values) (r.name, context.roleLabel(r.name))],
            onSelected: (v) {
              _role = v;
              _reload();
            },
          ),
          const SizedBox(width: BrandTokens.s10),
          FilterDropdownChip<bool>(
            label: l.allAccounts,
            allLabel: l.allAccounts,
            value: _active,
            options: [(true, l.active), (false, l.inactive)],
            onSelected: (v) {
              _active = v;
              _reload();
            },
          ),
        ]),
        const SizedBox(height: BrandTokens.sectionGap),
        Expanded(
          child: BrandCard(
            padding: const EdgeInsets.all(BrandTokens.s12),
            child: _error != null && _rows.isEmpty
                ? ErrorView(error: _error!, onRetry: _reload)
                : BrandTable<AppUser>(
                    rows: _rows,
                    rowKey: (u) => u.id,
                    hasMore: _cursor != null,
                    loadingMore: _loading,
                    onLoadMore: () => _load(_gen),
                    empty: EmptyView(text: l.noResults),
                    onRowTap: (u) {
                      if (u.role == Role.rep) {
                        context.go(Routes.rep(u.id));
                      } else if (isAdmin) {
                        _action(u, 'edit');
                      }
                    },
                    columns: [
                      BrandColumn(
                        label: l.colName,
                        flex: 3,
                        cell: (u) => Row(children: [
                          if (u.role == Role.rep) ...[
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(shape: BoxShape.circle, color: u.onShift ? BrandTokens.success : BrandTokens.ink3),
                            ),
                            const SizedBox(width: BrandTokens.s8),
                          ],
                          Flexible(child: cellText(u.fullName, strong: true)),
                        ]),
                      ),
                      BrandColumn(label: l.colUsername, flex: 2, cell: (u) => cellText(u.username, color: BrandTokens.mute)),
                      BrandColumn(label: l.colRole, flex: 2, cell: (u) => cellText(context.roleLabel(u.role.name))),
                      BrandColumn(
                        label: l.colTerritories,
                        flex: 3,
                        cell: (u) => cellText(u.territoryIds.map((id) => territories[id] ?? '').where((s) => s.isNotEmpty).join('، ')),
                      ),
                      BrandColumn(
                        label: l.colToday,
                        flex: 2,
                        cell: (u) => cellText(u.role == Role.rep ? l.todayCounts(context.n(u.visitsToday), context.n(u.storesToday)) : l.none),
                      ),
                      BrandColumn(label: l.colLastSeen, flex: 2, cell: (u) => cellText(context.ago(u.lastSeenAt), color: BrandTokens.mute)),
                      BrandColumn(
                        label: l.colDevice,
                        width: 100,
                        cell: (u) => cellText(u.boundDeviceId == null ? l.deviceFree : l.deviceBound,
                            color: u.boundDeviceId == null ? BrandTokens.mute : BrandTokens.white),
                      ),
                      BrandColumn(
                        label: l.statusActive,
                        width: 110,
                        cell: (u) => StatusPill(
                          label: u.isActive ? l.active : l.inactive,
                          color: u.isActive ? BrandTokens.success : BrandTokens.danger,
                          width: 90,
                        ),
                      ),
                      // Editing users is admin-only on the server; supervisors get no menu rather than refusals.
                      if (isAdmin)
                        BrandColumn(
                          label: '',
                          width: 44,
                          cell: (u) => PopupMenuButton<String>(
                            tooltip: '',
                            icon: const Icon(Icons.more_vert, color: BrandTokens.mute, size: 20),
                            itemBuilder: (_) => userActionItems(context, u),
                            onSelected: (a) => _action(u, a),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
      ]),
    );
  }
}
