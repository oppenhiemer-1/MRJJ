import 'dart:async';
import 'dart:io';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/env.dart';
import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/brand_tokens.dart';
import '../../data/local/local_db.dart';
import '../../widgets/map_pins.dart';
import 'rep_providers.dart';
import 'rep_routes.dart';
import 'services/device_services.dart';
import 'widgets/rep_ui.dart';

final _hereProvider = FutureProvider.autoDispose<Fix?>((ref) async {
  try {
    return await ref.watch(locationServiceProvider).current();
  } on Object {
    return null;
  }
});

/// Stitch screen 4: full map of the rep's stores, own position, selected-store sheet (plan 10.3).
class StoreMapScreen extends ConsumerStatefulWidget {
  const StoreMapScreen({super.key});

  @override
  ConsumerState<StoreMapScreen> createState() => _StoreMapScreenState();
}

class _StoreMapScreenState extends ConsumerState<StoreMapScreen> {
  final _map = MapController();
  LocalStore? _selected;
  (double, double)? _centre; // pins are the stores nearest this point
  List<LocalStore> _pins = const [];
  Timer? _settle;
  bool _moved = false;

  static const _fallback = LatLng(33.3152, 44.3661);

  // ~100 m grid, so small pans don't re-query.
  static (double, double) _key(LatLng p) => ((p.latitude * 1000).round() / 1000, (p.longitude * 1000).round() / 1000);

  @override
  void dispose() {
    _settle?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final here = ref.watch(_hereProvider).value;
    final first = ref.watch(storeListProvider).value?.firstOrNull?.store;
    final lookups = ref.watch(localLookupsProvider).value ?? const [];
    final center = here != null ? LatLng(here.lat, here.lng) : (first != null ? LatLng(first.lat, first.lng) : _fallback);
    _centre ??= _key(center);
    _pins = ref.watch(mapStoresProvider(_centre!)).value ?? _pins;
    // The GPS fix often lands after the map is up: go there unless the rep already moved the map.
    ref.listen(_hereProvider, (_, next) {
      final f = next.value;
      if (f != null && !_moved) _map.move(LatLng(f.lat, f.lng), 14);
    });
    final sel = _selected;

    return Scaffold(
      backgroundColor: BrandTokens.ink,
      body: Stack(children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCenter: center,
            initialZoom: 14,
            minZoom: 5,
            maxZoom: 19,
            interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
            onTap: (_, _) => setState(() => _selected = null),
            onPositionChanged: (camera, hasGesture) {
              if (hasGesture) _moved = true;
              _settle?.cancel();
              _settle = Timer(const Duration(milliseconds: 300), () {
                final k = _key(camera.center);
                if (mounted && k != _centre) setState(() => _centre = k);
              });
            },
          ),
          children: [
            TileLayer(urlTemplate: Env.tileUrl, userAgentPackageName: Env.userAgentPackage, tileBuilder: darkModeTileBuilder),
            MarkerLayer(markers: [
              for (final s in _pins)
                Marker(
                  point: LatLng(s.lat, s.lng),
                  width: StorePin.size.width,
                  height: StorePin.size.height,
                  alignment: Alignment.topCenter,
                  child: GestureDetector(
                    onTap: () => setState(() => _selected = s),
                    child: StorePin(sizeCode: s.sizeCode, benchmark: s.isBenchmark, selected: sel?.id == s.id),
                  ),
                ),
              if (here != null)
                Marker(
                  point: LatLng(here.lat, here.lng),
                  width: 22,
                  height: 22,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: BrandTokens.orange,
                      border: Border.all(color: BrandTokens.white, width: 3),
                      boxShadow: const [BoxShadow(color: BrandTokens.line, blurRadius: 0, spreadRadius: 1)],
                    ),
                  ),
                ),
            ]),
          ],
        ),
        PositionedDirectional(
          top: MediaQuery.paddingOf(context).top + RepTokens.sm,
          start: RepTokens.margin,
          end: RepTokens.margin,
          child: Container(
            padding: const EdgeInsets.all(RepTokens.sm),
            decoration: repBox(radius: RepTokens.radiusCard),
            child: Row(children: [
              RepIconButton(
                icon: Icons.arrow_back,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => context.pop(),
              ),
              const SizedBox(width: RepTokens.md),
              Expanded(child: Text(l.repStoreMap, style: RepText.headline())),
              if (here != null)
                RepIconButton(icon: Icons.my_location, tooltip: l.recenter, iconColor: BrandTokens.yellow, onPressed: () => _map.move(LatLng(here.lat, here.lng), 16)),
            ]),
          ),
        ),
        if (sel != null)
          PositionedDirectional(
            start: RepTokens.margin,
            end: RepTokens.margin,
            bottom: RepTokens.lg + MediaQuery.paddingOf(context).bottom,
            child: Container(
              padding: const EdgeInsets.all(RepTokens.lg),
              decoration: repBox(shadow: true),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: Text(sel.name, style: RepText.titleLg())),
                  RepPill(label: context.statusLabel(sel.status), color: RepPill.forStatus(sel.status)),
                ]),
                const SizedBox(height: RepTokens.xs),
                Text(
                  [
                    if ((sel.address ?? '').isNotEmpty) sel.address!,
                    if (here != null) l.repDistanceAway(context.n(distanceM(here.lat, here.lng, sel.lat, sel.lng).round())),
                    lookups.label('store_size', sel.sizeCode, context.isAr),
                  ].join(' • '),
                  style: RepText.body(),
                ),
                const SizedBox(height: RepTokens.md),
                Row(children: [
                  Expanded(child: RepButton(label: l.repOpenStore, onPressed: () => context.push(RepRoutes.store(sel.id)))),
                  const SizedBox(width: RepTokens.sm),
                  RepButton(
                    label: l.repDirections,
                    icon: Icons.directions,
                    expand: false,
                    kind: RepButtonKind.dark,
                    onPressed: () => launchUrl(directionsUri(sel.lat, sel.lng), mode: LaunchMode.externalApplication),
                  ),
                ]),
              ]),
            ),
          ),
      ]),
    );
  }
}

/// Driving directions in the phone's own maps app: Apple Maps on iPhone, Google Maps elsewhere.
Uri directionsUri(double lat, double lng) => Platform.isIOS
    ? Uri.parse('https://maps.apple.com/?daddr=$lat,$lng')
    : Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng');
