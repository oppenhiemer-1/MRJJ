import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/external_apps.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/phone.dart';
import '../../core/theme/brand_tokens.dart';
import '../../data/local/local_db.dart';
import 'rep_providers.dart';
import 'rep_routes.dart';
import 'services/device_services.dart';
import 'widgets/rep_photo.dart';
import 'widgets/rep_ui.dart';

/// Stitch screen 9: photo header, chips, contacts with call, last visit, history, Check-in (plan 10.5).
class StoreDetailScreen extends ConsumerStatefulWidget {
  const StoreDetailScreen({super.key, required this.storeId});

  final String storeId;

  @override
  ConsumerState<StoreDetailScreen> createState() => _StoreDetailScreenState();
}

class _StoreDetailScreenState extends ConsumerState<StoreDetailScreen> {
  bool _busy = false;

  Future<void> _checkIn(LocalStore store) async {
    final l = context.l;
    final open = ref.read(openVisitProvider).value;
    if (open != null) {
      if (open.storeId == store.id) {
        context.push(RepRoutes.visit(open.id));
      } else {
        repSnack(context, l.repVisitOpenElsewhere, error: true);
      }
      return;
    }
    setState(() => _busy = true);
    try {
      final fix = await ref.read(locationServiceProvider).current();
      final limit = (await readThresholds(ref.read(localDbProvider))).checkinRadiusM;
      final d = distanceM(fix.lat, fix.lng, store.lat, store.lng);
      if (!mounted) return;
      if (d > limit) {
        repSnack(context, l.repTooFar(context.n(d.round()), context.n(limit.round())), error: true);
        return;
      }
      final id = await ref.read(repRepositoryProvider).checkIn(
            storeId: store.id,
            repId: ref.read(repUserProvider).id,
            lat: fix.lat,
            lng: fix.lng,
            accuracyM: fix.accuracyM,
            distanceM: d,
          );
      ref.read(syncControllerProvider.notifier).afterLocalWrite();
      if (mounted) context.push(RepRoutes.visit(id));
    } on LocationException catch (e) {
      if (mounted) repSnack(context, locationErrorText(context, e), error: true);
    } catch (e) {
      if (mounted) repSnack(context, context.errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final store = ref.watch(storeProvider(widget.storeId)).value;
    final contacts = ref.watch(storeContactsProvider(widget.storeId)).value ?? const [];
    final visits = ref.watch(storeVisitsProvider(widget.storeId)).value ?? const [];
    final photos = ref.watch(storePhotosProvider(widget.storeId)).value ?? const [];
    final lookups = ref.watch(localLookupsProvider).value ?? const [];
    final open = ref.watch(openVisitProvider).value;
    if (store == null) {
      return Scaffold(backgroundColor: BrandTokens.ink, body: SafeArea(child: Padding(padding: const EdgeInsets.all(RepTokens.margin), child: RepTopBar(title: l.repStoreDetail))));
    }
    final cover = photos.where((p) => p.kind == 'storefront').firstOrNull ?? photos.firstOrNull;
    final done = visits.where((v) => v.checkOutAt != null).toList();
    final last = done.firstOrNull;
    final ar = context.isAr;
    final hereOpen = open != null && open.storeId == store.id;

    return Scaffold(
      backgroundColor: BrandTokens.ink,
      body: Stack(children: [
        ListView(padding: const EdgeInsets.only(bottom: 110), children: [
          SizedBox(
            height: 220,
            child: Stack(fit: StackFit.expand, children: [
              Container(
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: BrandTokens.line, width: RepTokens.border))),
                child: RepPhoto(photo: cover),
              ),
              PositionedDirectional(
                top: MediaQuery.paddingOf(context).top + RepTokens.sm,
                start: RepTokens.margin,
                child: RepIconButton(
                  icon: Icons.arrow_back,
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  onPressed: () => context.pop(),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(RepTokens.margin, RepTokens.lg, RepTokens.margin, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: Text(store.name, style: RepText.headlineLg())),
                const SizedBox(width: RepTokens.sm),
                RepPill(label: context.statusLabel(store.status), color: RepPill.forStatus(store.status)),
              ]),
              const SizedBox(height: RepTokens.xs),
              // The store's location: a tap opens Waze (Apple Maps when Waze is not installed).
              Semantics(
                button: true,
                label: l.repOpenLocation,
                excludeSemantics: true,
                child: InkWell(
                  onTap: () => openDirections(store.lat, store.lng),
                  borderRadius: BorderRadius.circular(RepTokens.radiusControl),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: RepTokens.tap),
                    child: Row(children: [
                      const Icon(Icons.location_on, color: BrandTokens.yellow, size: 20),
                      const SizedBox(width: RepTokens.sm),
                      Expanded(
                        child: Text((store.address ?? '').isEmpty ? l.repOpenLocation : store.address!, style: RepText.body(BrandTokens.white)),
                      ),
                      const SizedBox(width: RepTokens.sm),
                      const Icon(Icons.directions, color: BrandTokens.yellow, size: 22),
                    ]),
                  ),
                ),
              ),
              if (store.status == 'rejected') ...[
                const SizedBox(height: RepTokens.md),
                RepCard(
                  color: BrandTokens.ink3,
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.block, color: BrandTokens.danger),
                    const SizedBox(width: RepTokens.md),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(l.rejectNote, style: RepText.title()),
                        const SizedBox(height: RepTokens.xs),
                        Text((store.reviewNote ?? '').trim().isEmpty ? l.repRejectedNoNote : store.reviewNote!, style: RepText.body()),
                      ]),
                    ),
                  ]),
                ),
              ],
              const SizedBox(height: RepTokens.md),
              Wrap(spacing: RepTokens.sm, runSpacing: RepTokens.sm, children: [
                RepPill(label: lookups.label('store_size', store.sizeCode, ar), color: BrandTokens.ink3, textColor: BrandTokens.white),
                RepPill(label: lookups.label('store_category', store.categoryCode, ar), color: BrandTokens.ink3, textColor: BrandTokens.white),
                if (store.isBenchmark) RepPill(label: l.repBenchmark, color: BrandTokens.yellow),
                if (store.hasWarehouse) RepPill(label: l.repHasWarehouse, color: BrandTokens.orange),
              ]),
              const SizedBox(height: RepTokens.section),
              for (final c in contacts) ...[
                RepCard(
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(c.fullName, style: RepText.titleLg()),
                        // LRI/PDI keep "+9647…" left-to-right inside Arabic text.
                        Text('${lookups.label('contact_role', c.roleCode, ar)} • \u2066${displayPhone(c.phone)}\u2069', style: RepText.body()),
                      ]),
                    ),
                    RepIconButton(
                      icon: Icons.call,
                      primary: true,
                      tooltip: l.repCall,
                      onPressed: () => launchUrl(Uri(scheme: 'tel', path: c.phone)),
                    ),
                  ]),
                ),
                const SizedBox(height: RepTokens.sm),
              ],
              if (last != null) ...[
                const SizedBox(height: RepTokens.md),
                RepCard(
                  color: BrandTokens.ink2,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(children: [
                      Expanded(child: Text(l.repLastVisitSummary, style: RepText.headline())),
                      if (last.cooperationLevel != null)
                        RepPill(label: l.repCooperationOf(context.n(last.cooperationLevel!)), color: BrandTokens.yellow),
                    ]),
                    const SizedBox(height: RepTokens.xs),
                    Text(_visitMeta(context, last), style: RepText.body()),
                    if ((last.summary ?? '').isNotEmpty) ...[
                      const SizedBox(height: RepTokens.sm),
                      Text(last.summary!, style: RepText.bodyLg()),
                    ],
                  ]),
                ),
              ],
              if (done.length > 1) ...[
                const SizedBox(height: RepTokens.section),
                RepSectionHeader(title: l.repVisitHistory),
                const SizedBox(height: RepTokens.md),
                for (final v in done.skip(1)) ...[
                  RepCard(
                    padding: const EdgeInsets.all(RepTokens.md),
                    child: Row(children: [
                      const Icon(Icons.history, color: BrandTokens.mute, size: 20),
                      const SizedBox(width: RepTokens.sm),
                      Expanded(child: Text(v.repName ?? l.none, style: RepText.title())),
                      Text(_visitMeta(context, v, withRep: false), style: RepText.body()),
                    ]),
                  ),
                  const SizedBox(height: RepTokens.sm),
                ],
              ],
            ]),
          ),
        ]),
        PositionedDirectional(
          start: RepTokens.margin,
          end: RepTokens.margin,
          bottom: RepTokens.lg + MediaQuery.paddingOf(context).bottom,
          child: RepButton(
            label: hereOpen ? l.repContinueVisit : l.repCheckIn,
            icon: Icons.pin_drop,
            height: 56,
            busy: _busy,
            onPressed: () => _checkIn(store),
          ),
        ),
      ]),
    );
  }

  String _visitMeta(BuildContext context, LocalVisit v, {bool withRep = true}) {
    final parts = [
      if (withRep && v.repName != null) v.repName!,
      context.ago(v.checkInAt.toLocal()),
      if (v.checkOutAt != null) context.duration(v.checkOutAt!.difference(v.checkInAt)),
    ];
    return parts.join(' • ');
  }
}

String locationErrorText(BuildContext context, LocationException e) => switch (e.problem) {
      LocationProblem.servicesOff => context.l.repGpsOff,
      LocationProblem.denied => context.l.repGpsDenied,
      LocationProblem.deniedForever => context.l.repGpsDeniedForever,
    };
