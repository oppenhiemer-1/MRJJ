import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/phone.dart';
import '../../core/theme/brand_tokens.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import '../rep/store_map_screen.dart' show directionsUri;
import '../rep/widgets/rep_ui.dart';
import 'manager_providers.dart';
import 'widgets/manager_ui.dart';

/// Read-only store detail for managers (plan 11): the rep's store screen without editing or
/// check-in, plus territory, responsible rep and the review note.
class ManagerStoreDetailScreen extends ConsumerWidget {
  const ManagerStoreDetailScreen({super.key, required this.storeId});

  final String storeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final detail = ref.watch(managerStoreProvider(storeId));
    if (!detail.hasValue) {
      return Scaffold(
        backgroundColor: BrandTokens.ink,
        body: SafeArea(
          child: Column(children: [
            Padding(padding: const EdgeInsets.all(RepTokens.margin), child: RepTopBar(title: l.repStoreDetail)),
            Expanded(child: managerAsync(detail, data: (_) => const SizedBox.shrink(), onRetry: () => ref.invalidate(managerStoreProvider(storeId)))),
          ]),
        ),
      );
    }
    return _Body(d: detail.requireValue, onRefresh: () => ref.refresh(managerStoreProvider(storeId).future));
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.d, required this.onRefresh});

  final StoreDetail d;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final ar = context.isAr;
    final s = d.row;
    final lookups = ref.watch(lookupsProvider).value ?? const <LookupOption>[];
    final cover = d.photos.where((p) => p.kind == 'storefront' && p.uploaded).firstOrNull ?? d.photos.where((p) => p.uploaded).firstOrNull;
    final visits = d.visits.where((v) => v.checkInAt != null && v.checkOutAt != null).toList()..sort((a, b) => b.checkInAt!.compareTo(a.checkInAt!));
    final last = visits.firstOrNull;
    const gap = SizedBox(height: RepTokens.sm);

    return Scaffold(
      backgroundColor: BrandTokens.ink,
      body: Stack(children: [
        RefreshIndicator(
          color: BrandTokens.yellow,
          backgroundColor: BrandTokens.ink2,
          onRefresh: onRefresh,
          child: ListView(padding: const EdgeInsets.only(bottom: 110), children: [
            SizedBox(
              height: 220,
              child: Stack(fit: StackFit.expand, children: [
                Container(
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: BrandTokens.line, width: RepTokens.border))),
                  child: _Cover(photo: cover),
                ),
                PositionedDirectional(
                  top: MediaQuery.paddingOf(context).top + RepTokens.sm,
                  start: RepTokens.margin,
                  child: RepIconButton(icon: Icons.arrow_back, tooltip: MaterialLocalizations.of(context).backButtonTooltip, onPressed: () => context.pop()),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(RepTokens.margin, RepTokens.lg, RepTokens.margin, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: Text(s.name, style: RepText.headlineLg())),
                  const SizedBox(width: RepTokens.sm),
                  RepPill(label: context.statusLabel(s.status), color: RepPill.forStatus(s.status)),
                ]),
                if ((s.address ?? '').isNotEmpty) ...[const SizedBox(height: RepTokens.xs), Text(s.address!, style: RepText.body())],
                const SizedBox(height: RepTokens.md),
                Wrap(spacing: RepTokens.sm, runSpacing: RepTokens.sm, children: [
                  RepPill(label: lookups.label('store_size', s.sizeCode, ar), color: BrandTokens.ink3, textColor: BrandTokens.white),
                  RepPill(label: lookups.label('store_category', s.categoryCode, ar), color: BrandTokens.ink3, textColor: BrandTokens.white),
                  if (s.isBenchmark) RepPill(label: l.repBenchmark, color: BrandTokens.yellow),
                  if (s.hasWarehouse) RepPill(label: l.repHasWarehouse, color: BrandTokens.orange),
                  if (s.rating != null) RepPill(label: l.mgrRating(context.n(s.rating!)), color: BrandTokens.ink3, textColor: BrandTokens.white),
                ]),
                const SizedBox(height: RepTokens.section),
                RepCard(
                  child: Column(children: [
                    _InfoRow(icon: Icons.place_outlined, label: l.colTerritory, value: s.territory(ar)),
                    gap,
                    _InfoRow(icon: Icons.person_outline, label: l.fieldRep, value: s.repName.isEmpty ? l.none : s.repName),
                    if (s.createdAt != null) ...[gap, _InfoRow(icon: Icons.event_outlined, label: l.colCreated, value: context.date(s.createdAt!))],
                  ]),
                ),
                if (s.status == 'rejected' && (d.reviewNote ?? '').isNotEmpty) ...[
                  const SizedBox(height: RepTokens.md),
                  RepCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text(l.rejectNote, style: RepText.label(BrandTokens.danger)),
                      const SizedBox(height: RepTokens.xs),
                      Text(d.reviewNote!, style: RepText.bodyLg()),
                      if (d.reviewedByName != null && d.reviewedAt != null) ...[
                        const SizedBox(height: RepTokens.xs),
                        Text(l.reviewedBy(d.reviewedByName!, context.date(d.reviewedAt!)), style: RepText.body()),
                      ],
                    ]),
                  ),
                ],
                if ((d.notes ?? '').isNotEmpty) ...[
                  const SizedBox(height: RepTokens.md),
                  RepCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text(l.fieldNotes, style: RepText.label(BrandTokens.mute)),
                      const SizedBox(height: RepTokens.xs),
                      Text(d.notes!, style: RepText.bodyLg()),
                    ]),
                  ),
                ],
                if (d.contacts.isNotEmpty) ...[
                  const SizedBox(height: RepTokens.section),
                  RepSectionHeader(title: l.contacts),
                  const SizedBox(height: RepTokens.md),
                  for (final c in d.contacts) ...[
                    RepCard(
                      child: Row(children: [
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(c.fullName, style: RepText.titleLg()),
                            // Keeps "+9647…" left-to-right inside Arabic text.
                            Text('${lookups.label('contact_role', c.roleCode, ar)} • ${_ltr(displayPhone(c.phone))}', style: RepText.body()),
                          ]),
                        ),
                        RepIconButton(icon: Icons.call, primary: true, tooltip: l.repCall, onPressed: () => launchUrl(Uri(scheme: 'tel', path: c.phone))),
                      ]),
                    ),
                    gap,
                  ],
                ],
                const SizedBox(height: RepTokens.section),
                if (last == null)
                  RepEmpty(text: l.noVisits, icon: Icons.history)
                else ...[
                  RepCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Row(children: [
                        Expanded(child: Text(l.repLastVisitSummary, style: RepText.headline())),
                        if (last.cooperation != null) RepPill(label: l.repCooperationOf(context.n(last.cooperation!)), color: BrandTokens.yellow),
                      ]),
                      const SizedBox(height: RepTokens.xs),
                      Text(_visitMeta(context, last), style: RepText.body()),
                      if ((last.summary ?? '').isNotEmpty) ...[const SizedBox(height: RepTokens.sm), Text(last.summary!, style: RepText.bodyLg())],
                    ]),
                  ),
                  if (visits.length > 1) ...[
                    const SizedBox(height: RepTokens.section),
                    RepSectionHeader(title: l.repVisitHistory),
                    const SizedBox(height: RepTokens.md),
                    for (final v in visits.skip(1)) ...[
                      RepCard(
                        padding: const EdgeInsets.all(RepTokens.md),
                        child: Row(children: [
                          const Icon(Icons.history, color: BrandTokens.mute, size: 20),
                          const SizedBox(width: RepTokens.sm),
                          Expanded(child: Text(v.repName ?? l.none, maxLines: 1, overflow: TextOverflow.ellipsis, style: RepText.title())),
                          Text(_visitMeta(context, v, withRep: false), style: RepText.body()),
                        ]),
                      ),
                      gap,
                    ],
                  ],
                ],
              ]),
            ),
          ]),
        ),
        PositionedDirectional(
          start: RepTokens.margin,
          end: RepTokens.margin,
          bottom: RepTokens.lg + MediaQuery.paddingOf(context).bottom,
          child: RepButton(
            label: l.repDirections,
            icon: Icons.directions,
            height: 56,
            onPressed: () => launchUrl(directionsUri(s.lat, s.lng), mode: LaunchMode.externalApplication),
          ),
        ),
      ]),
    );
  }

  String _visitMeta(BuildContext context, VisitRow v, {bool withRep = true}) => [
        if (withRep && v.repName != null) v.repName!,
        if (v.checkInAt != null) context.ago(v.checkInAt),
        if (v.duration != null) context.duration(v.duration),
        if (v.autoClosed) context.l.autoClosed,
      ].join(' • ');
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, size: 20, color: BrandTokens.mute),
        const SizedBox(width: RepTokens.sm),
        Text(label, style: RepText.body()),
        const SizedBox(width: RepTokens.sm),
        Expanded(child: Text(value, textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis, style: RepText.title())),
      ]);
}

/// Storefront photo from the server, or the store placeholder.
class _Cover extends ConsumerWidget {
  const _Cover({required this.photo});

  final PhotoRef? photo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const placeholder = ColoredBox(color: BrandTokens.ink3, child: Center(child: Icon(Icons.storefront, size: 48, color: BrandTokens.dim)));
    final p = photo;
    if (p == null) return placeholder;
    return ref.watch(managerPhotoProvider(p.id)).maybeWhen(data: (b) => Image.memory(b, fit: BoxFit.cover), orElse: () => placeholder);
  }
}

/// Wraps [s] in left-to-right isolate marks (U+2066 … U+2069).
String _ltr(String s) => '${String.fromCharCode(0x2066)}$s${String.fromCharCode(0x2069)}';
