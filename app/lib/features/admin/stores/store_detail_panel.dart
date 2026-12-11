import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/external_apps.dart';
import '../../../core/l10n/l10n_ext.dart';
import '../../../core/phone.dart';
import '../../../core/theme/brand_tokens.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../widgets/brand_button.dart';
import '../../../widgets/brand_card.dart';
import '../../../widgets/brand_modal.dart';
import '../../../widgets/feedback.dart';
import '../../../widgets/states.dart';
import '../../../widgets/status_pill.dart';
import 'store_forms.dart';

final storeDetailProvider = FutureProvider.autoDispose.family<StoreDetail, String>((ref, id) => ref.watch(adminApiProvider).store(id));

final photoBytesProvider = FutureProvider.autoDispose.family<Uint8List, String>((ref, id) => ref.watch(adminApiProvider).photo(id));
final photoThumbProvider = FutureProvider.autoDispose.family<Uint8List, String>((ref, id) => ref.watch(adminApiProvider).photo(id, thumb: true));

/// Figma Stores frame, detail panel (328 wide): name + close, status pill, photos, store
/// information, visit history, and approve / reject at the bottom.
class StoreDetailPanel extends ConsumerWidget {
  const StoreDetailPanel({super.key, required this.storeId, required this.onClose, required this.onChanged});

  final String storeId;
  final VoidCallback onClose;

  /// Called after approve / reject / edit so the grid can refresh.
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(storeDetailProvider(storeId));
    return BrandCard(
      padding: EdgeInsets.zero,
      child: switch (detail) {
        AsyncData(:final value) => _Content(d: value, onClose: onClose, onChanged: () {
            ref.invalidate(storeDetailProvider(storeId));
            onChanged();
          }),
        AsyncError(:final error) => ErrorView(error: error, onRetry: () => ref.invalidate(storeDetailProvider(storeId))),
        _ => const LoadingView(),
      },
    );
  }
}

class _Content extends ConsumerStatefulWidget {
  const _Content({required this.d, required this.onClose, required this.onChanged});

  final StoreDetail d;
  final VoidCallback onClose;
  final VoidCallback onChanged;

  @override
  ConsumerState<_Content> createState() => _ContentState();
}

class _ContentState extends ConsumerState<_Content> {
  bool _busy = false;

  Future<void> _approve() async {
    setState(() => _busy = true);
    try {
      await ref.read(adminApiProvider).approve(widget.d.row.id);
      widget.onChanged();
    } catch (e) {
      if (mounted) toast(context, context.errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reject() async {
    final ok = await BrandModal.show<bool>(context, RejectModal(storeId: widget.d.row.id));
    if (ok == true) widget.onChanged();
  }

  Future<void> _edit() async {
    final ok = await BrandModal.show<bool>(context, StoreEditModal(store: widget.d));
    if (ok == true) widget.onChanged();
  }

  Future<void> _whatsApp(String phone) async {
    if (!await openWhatsApp(phone) && mounted) toast(context, context.l.whatsAppFailed, error: true);
  }

  String _auditLabel(String a) => switch (a) {
        'insert' => context.l.auditInsert,
        'delete' => context.l.auditDelete,
        'approve' => context.l.auditApprove,
        'reject' => context.l.auditReject,
        'merge' => context.l.auditMerge,
        _ => context.l.auditUpdate,
      };

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ar = context.isAr;
    final d = widget.d;
    final r = d.row;
    final lookups = ref.watch(lookupsProvider).value ?? const <LookupOption>[];
    final size = lookups.label('store_size', r.sizeCode, ar);
    final category = lookups.label('store_category', r.categoryCode, ar);
    final lastVisit = d.visits.isEmpty ? null : d.visits.first.checkInAt;

    Widget section(String title, List<Widget> children) => Padding(
          padding: const EdgeInsets.only(top: BrandTokens.s20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: BrandText.sectionTitle()),
            const SizedBox(height: BrandTokens.s8),
            ...children,
          ]),
        );
    Widget line(String t, {Color color = BrandTokens.mute}) =>
        Padding(padding: const EdgeInsets.only(bottom: BrandTokens.s4), child: Text(t, style: BrandText.caption(color)));

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(BrandTokens.cardPadH, BrandTokens.s20, BrandTokens.cardPadH, BrandTokens.s16), children: [
          Row(children: [
            Expanded(child: Text(r.name, style: BrandText.panelTitle(), maxLines: 2, overflow: TextOverflow.ellipsis)),
            BrandIconButton(icon: Icons.edit_outlined, tooltip: l.editStore, onPressed: _edit),
            BrandIconButton(icon: Icons.close, tooltip: l.close, onPressed: widget.onClose),
          ]),
          const SizedBox(height: BrandTokens.s8),
          Row(children: [
            StatusPill(label: context.statusLabel(r.status), color: StatusPill.colorFor(r.status)),
            const SizedBox(width: BrandTokens.s8),
            if (r.isBenchmark) BenchmarkBadge(label: l.benchmark),
            const Spacer(),
            Flexible(child: Text('$size  /  $category', style: BrandText.caption(), overflow: TextOverflow.ellipsis)),
          ]),
          if (r.status == 'rejected' && d.reviewNote != null) ...[
            const SizedBox(height: BrandTokens.s8),
            Text(d.reviewNote!, style: BrandText.caption(BrandTokens.danger)),
          ],
          if (d.reviewedByName != null && d.reviewedAt != null)
            Padding(
              padding: const EdgeInsets.only(top: BrandTokens.s4),
              child: Text(l.reviewedBy(d.reviewedByName!, context.dateTime(d.reviewedAt!)), style: BrandText.micro()),
            ),
          const SizedBox(height: BrandTokens.s16),
          _Photos(photos: d.photos),
          section(l.storeInfo, [
            for (final c in d.contacts) ...[
              line(l.contactLine(lookups.label('contact_role', c.roleCode, ar), c.fullName) + (c.isPrimary ? '  •  ${l.primaryContact}' : '')),
              Row(children: [
                // LRI/PDI keep the number left-to-right inside Arabic text.
                Expanded(child: line(l.phoneLine('\u2066${displayPhone(c.phone)}\u2069'))),
                BrandIconButton(icon: Icons.chat_outlined, size: 28, color: BrandTokens.success, tooltip: l.whatsAppChat, onPressed: () => _whatsApp(c.phone)),
              ]),
            ],
            if (r.address != null) line(l.addressLine(r.address!)),
            line(l.repLine(r.repName, lastVisit == null ? l.neverVisited : l.lastVisitAgo(context.ago(lastVisit)))),
            line(r.territory(ar)),
            if (d.gpsAccuracy != null) line(l.gpsAccuracy(context.n(d.gpsAccuracy!.round()))),
            if (d.adjusted) line(l.locationAdjusted, color: BrandTokens.orange),
            if (d.notes != null && d.notes!.isNotEmpty) line(d.notes!, color: BrandTokens.white),
          ]),
          section(l.visitHistory, [
            if (d.visits.isEmpty) line(l.noVisits),
            for (final v in d.visits.take(10))
              Padding(
                padding: const EdgeInsets.only(bottom: BrandTokens.s10),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  DotLabel(
                    label: l.visitLine(v.repName ?? '', context.duration(v.duration), v.cooperation == null ? l.none : context.n(v.cooperation!)),
                    color: v.autoClosed ? BrandTokens.orange : BrandTokens.white,
                    style: BrandText.cellStrong(),
                  ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 14),
                    child: Text(
                      '${v.checkInAt == null ? '' : context.dateTime(v.checkInAt!)}${v.autoClosed ? '  •  ${l.autoClosed}' : ''}',
                      style: BrandText.micro(),
                    ),
                  ),
                  if (v.summary != null && v.summary!.isNotEmpty)
                    Padding(padding: const EdgeInsetsDirectional.only(start: 14), child: Text(v.summary!, style: BrandText.caption())),
                ]),
              ),
          ]),
          section(l.auditTrail, [
            if (d.audit.isEmpty) line(l.noAudit),
            for (final a in d.audit.take(10))
              line('${_auditLabel(a.action)} • ${a.actorName ?? l.none} • ${a.at == null ? '' : context.dateTime(a.at!)}'
                  '${a.changed.isEmpty ? '' : '\n${a.changed.keys.join('، ')}'}'),
          ]),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(BrandTokens.cardPadH, 0, BrandTokens.cardPadH, BrandTokens.s16),
        child: Row(children: [
          Expanded(
            flex: 3,
            child: BrandButton(label: l.approveStore, onPressed: r.status == 'approved' ? null : _approve, busy: _busy),
          ),
          const SizedBox(width: BrandTokens.s10),
          Expanded(
            flex: 2,
            child: BrandButton(label: l.rejectStore, kind: BrandButtonKind.danger, onPressed: r.status == 'rejected' ? null : _reject),
          ),
        ]),
      ),
    ]);
  }
}

class _Photos extends ConsumerWidget {
  const _Photos({required this.photos});

  final List<PhotoRef> photos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    if (photos.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 112,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: photos.length,
        separatorBuilder: (_, _) => const SizedBox(width: BrandTokens.s8),
        itemBuilder: (context, i) {
          final p = photos[i];
          final kind = switch (p.kind) { 'storefront' => l.photoStorefront, 'interior' => l.photoInterior, _ => l.photoOther };
          Widget frame(Widget child) => ClipRRect(
                borderRadius: BorderRadius.circular(BrandTokens.radiusField),
                child: Container(width: 140, color: BrandTokens.ink3, child: child),
              );
          if (!p.uploaded) {
            return frame(Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.cloud_upload_outlined, color: BrandTokens.mute),
                const SizedBox(height: BrandTokens.s4),
                Text(kind, style: BrandText.captionStrong()),
                Text(l.photoNotUploaded, style: BrandText.micro(), textAlign: TextAlign.center),
              ]),
            ));
          }
          final bytes = ref.watch(photoThumbProvider(p.id));
          return Tooltip(
            message: kind,
            child: frame(switch (bytes) {
              AsyncData(:final value) => InkWell(
                  // The tile shows the thumbnail; the full photo loads when opened (the thumbnail stands in meanwhile).
                  onTap: () => showDialog<void>(
                    context: context,
                    barrierColor: BrandTokens.scrim,
                    builder: (c) => GestureDetector(
                      onTap: () => Navigator.pop(c),
                      child: Consumer(
                        builder: (_, ref, _) => InteractiveViewer(
                          child: Image.memory(ref.watch(photoBytesProvider(p.id)).maybeWhen(data: (b) => b, orElse: () => value), gaplessPlayback: true),
                        ),
                      ),
                    ),
                  ),
                  child: Image.memory(value, fit: BoxFit.cover),
                ),
              AsyncError() => const Icon(Icons.broken_image_outlined, color: BrandTokens.mute),
              _ => const LoadingView(),
            }),
          );
        },
      ),
    );
  }
}
