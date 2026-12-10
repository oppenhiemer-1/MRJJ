import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/l10n_ext.dart';
import '../../core/theme/brand_tokens.dart';
import '../../data/local/local_db.dart';
import '../../data/local/rep_repository.dart';
import 'rep_providers.dart';
import 'services/device_services.dart';
import 'store_detail_screen.dart' show locationErrorText;
import 'widgets/rep_photo.dart';
import 'widgets/rep_ui.dart';

/// Stitch screen 10: running timer, cooperation 1-5, report, photos, Check-out (plan 10.6).
class VisitScreen extends ConsumerStatefulWidget {
  const VisitScreen({super.key, required this.visitId});

  final String visitId;

  @override
  ConsumerState<VisitScreen> createState() => _VisitScreenState();
}

class _VisitScreenState extends ConsumerState<VisitScreen> {
  final _summary = TextEditingController();
  late final RepRepository _repo = ref.read(repRepositoryProvider);
  late final Timer _tick;
  Timer? _save;
  int? _coop;
  bool _busy = false;
  bool _photoBusy = false;
  bool _restored = false;
  bool _checkedOut = false;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    _summary.addListener(_scheduleSave);
    unawaited(_restore());
  }

  @override
  void dispose() {
    _tick.cancel();
    _save?.cancel();
    _saveNow();
    _summary.dispose();
    super.dispose();
  }

  /// Brings back the report and score typed before the rep left this screen.
  Future<void> _restore() async {
    final draft = await _repo.visitDraft(widget.visitId);
    if (!mounted) return;
    if (draft != null) {
      setState(() {
        _coop ??= draft.cooperation;
        if (_summary.text.isEmpty) _summary.text = draft.summary;
      });
    }
    _restored = true;
  }

  void _scheduleSave() {
    if (!_restored || _checkedOut) return;
    _save?.cancel();
    _save = Timer(const Duration(milliseconds: 500), _saveNow);
  }

  void _saveNow() {
    if (!_restored || _checkedOut) return;
    unawaited(_repo.saveVisitDraft(widget.visitId, VisitDraft(cooperation: _coop, summary: _summary.text)));
  }

  Future<void> _addPhoto(LocalVisit v) async {
    setState(() => _photoBusy = true);
    try {
      Fix? fix;
      try {
        fix = await ref.read(locationServiceProvider).current();
      } on Object {
        fix = null; // a photo without a position is still useful; the time stamp is kept
      }
      final p = await ref.read(photoServiceProvider).capture('other', fix);
      if (p == null) return;
      await ref.read(repRepositoryProvider).addVisitPhoto(v.id, v.storeId, p);
      ref.read(syncControllerProvider.notifier).afterLocalWrite();
    } catch (e) {
      if (mounted) repSnack(context, context.errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _photoBusy = false);
    }
  }

  Future<void> _checkOut(LocalVisit v) async {
    final l = context.l;
    if (_coop == null) {
      repSnack(context, l.repPickCooperation, error: true);
      return;
    }
    // Read everything before the GPS wait (up to 20 s): if the rep leaves the screen meanwhile,
    // `ref` and the text field are gone and the check-out used to be dropped without a word.
    final location = ref.read(locationServiceProvider);
    final repo = ref.read(repRepositoryProvider);
    final sync = ref.read(syncControllerProvider.notifier);
    final coop = _coop;
    final summary = _summary.text.trim();
    setState(() => _busy = true);
    try {
      Fix? fix;
      try {
        fix = await location.current();
      } on LocationException catch (e) {
        if (mounted) repSnack(context, locationErrorText(context, e), error: true);
      }
      await repo.checkOut(
        visitId: v.id,
        lat: fix?.lat,
        lng: fix?.lng,
        cooperation: coop,
        summary: summary.isEmpty ? null : summary,
      );
      _checkedOut = true; // check-out cleared the draft; don't write it back on dispose
      _save?.cancel();
      sync.afterLocalWrite();
      if (mounted) {
        repSnack(context, l.repVisitSaved);
        context.pop();
      }
    } catch (e) {
      if (mounted) repSnack(context, context.errorText(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final v = ref.watch(visitProvider(widget.visitId)).value;
    if (v == null) return const Scaffold(backgroundColor: BrandTokens.ink);
    final store = ref.watch(storeProvider(v.storeId)).value;
    final photos = (ref.watch(storePhotosProvider(v.storeId)).value ?? const []).where((p) => p.visitId == v.id).toList();
    final closed = v.checkOutAt != null;
    final elapsed = (v.checkOutAt ?? DateTime.now().toUtc()).difference(v.checkInAt);
    String two(int n) => n.toString().padLeft(2, '0');
    final clock = '${two(elapsed.inHours)}:${two(elapsed.inMinutes % 60)}:${two(elapsed.inSeconds % 60)}';

    return Scaffold(
      backgroundColor: BrandTokens.ink,
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(RepTokens.margin, RepTokens.lg, RepTokens.margin, RepTokens.xl),
              children: [
                Row(children: [
                  RepIconButton(
                    icon: Icons.arrow_back,
                    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                    onPressed: () => context.pop(),
                  ),
                  const SizedBox(width: RepTokens.md),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: closed ? BrandTokens.dim : BrandTokens.success)),
                        const SizedBox(width: RepTokens.xs),
                        Text(closed ? l.repVisitClosed : l.repVisitActive, style: RepText.labelSm(closed ? BrandTokens.mute : BrandTokens.success)),
                      ]),
                      Text(store?.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: RepText.headline()),
                    ]),
                  ),
                  if (v.checkInDistanceM != null) RepPill(label: l.repMeters(context.n(v.checkInDistanceM!.round())), color: BrandTokens.ink3, textColor: BrandTokens.white),
                ]),
                const SizedBox(height: RepTokens.section),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: RepTokens.xl),
                  decoration: repBox(color: BrandTokens.yellow, shadow: true),
                  child: Column(children: [
                    Text(l.repVisitDuration, style: RepText.label(BrandTokens.line)),
                    const SizedBox(height: RepTokens.xs),
                    Text(clock, textDirection: TextDirection.ltr, style: RepText.display(BrandTokens.line).copyWith(fontSize: 44, height: 1.1)),
                  ]),
                ),
                const SizedBox(height: RepTokens.section),
                RepCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Text(l.repCooperation, style: RepText.title()),
                    const SizedBox(height: RepTokens.md),
                    Row(children: [
                      for (var i = 1; i <= 5; i++) ...[
                        if (i > 1) const SizedBox(width: RepTokens.sm),
                        Expanded(
                          child: GestureDetector(
                            onTap: closed
                                ? null
                                : () {
                                    setState(() => _coop = i);
                                    _scheduleSave();
                                  },
                            child: AnimatedContainer(
                              duration: RepTokens.motion,
                              height: 48,
                              alignment: Alignment.center,
                              decoration: repBox(
                                color: (_coop ?? v.cooperationLevel) == i ? BrandTokens.yellow : BrandTokens.ink3,
                                radius: RepTokens.radiusControl,
                              ),
                              child: Text(context.n(i), style: RepText.titleLg((_coop ?? v.cooperationLevel) == i ? BrandTokens.line : BrandTokens.white)),
                            ),
                          ),
                        ),
                      ],
                    ]),
                  ]),
                ),
                const SizedBox(height: RepTokens.section),
                if (closed)
                  RepCard(child: Text(v.summary ?? l.none, style: RepText.bodyLg()))
                else
                  RepField(label: l.repVisitReport, hint: l.repVisitReportHint, controller: _summary, maxLines: 4),
                const SizedBox(height: RepTokens.md),
                if (photos.isNotEmpty) ...[
                  SizedBox(
                    height: 84,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: photos.length,
                      separatorBuilder: (_, _) => const SizedBox(width: RepTokens.sm),
                      itemBuilder: (_, i) => Container(
                        width: 84,
                        clipBehavior: Clip.antiAlias,
                        decoration: repBox(radius: RepTokens.radiusControl),
                        child: RepPhoto(photo: photos[i]),
                      ),
                    ),
                  ),
                  const SizedBox(height: RepTokens.md),
                ],
                if (!closed)
                  _DashedButton(
                    icon: Icons.add_a_photo,
                    label: l.repAddVisitPhoto,
                    busy: _photoBusy,
                    onTap: () => _addPhoto(v),
                  ),
              ],
            ),
          ),
          if (!closed)
            Padding(
              padding: const EdgeInsets.fromLTRB(RepTokens.margin, 0, RepTokens.margin, RepTokens.lg),
              child: RepButton(label: l.repCheckOut, icon: Icons.logout, kind: RepButtonKind.danger, height: 56, busy: _busy, onPressed: () => _checkOut(v)),
            ),
        ]),
      ),
    );
  }
}

/// Dashed-outline tile that opens the camera (design "add photo").
class _DashedButton extends StatelessWidget {
  const _DashedButton({required this.icon, required this.label, required this.onTap, this.busy = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: busy ? null : onTap,
        child: CustomPaint(
          painter: DashedBorderPainter(),
          child: SizedBox(
            height: 56,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (busy)
                const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: BrandTokens.yellow))
              else
                Icon(icon, color: BrandTokens.yellow),
              const SizedBox(width: RepTokens.sm),
              Text(label, style: RepText.label()),
            ]),
          ),
        ),
      );
}

/// 2px dashed rounded outline used by camera tiles.
class DashedBorderPainter extends CustomPainter {
  DashedBorderPainter({this.color = BrandTokens.mute});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(RepTokens.radiusCard));
    final path = Path()..addRRect(rrect.deflate(1));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 12) {
        canvas.drawPath(m.extractPath(d, d + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorderPainter old) => old.color != color;
}
