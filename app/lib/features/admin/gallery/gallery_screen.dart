import 'package:material_ui/material_ui.dart';

import '../../../core/errors.dart';
import '../../../core/l10n/l10n_ext.dart';
import '../../../core/theme/brand_tokens.dart';
import '../../../widgets/brand_button.dart';
import '../../../widgets/brand_card.dart';
import '../../../widgets/brand_chips.dart';
import '../../../widgets/brand_inputs.dart';
import '../../../widgets/brand_table.dart';
import '../../../widgets/charts.dart';
import '../../../widgets/feedback.dart';
import '../../../widgets/kpi_tile.dart';
import '../../../widgets/liquid_progress.dart';
import '../../../widgets/map_pins.dart';
import '../../../widgets/states.dart';
import '../../../widgets/status_pill.dart';
import '../../manager/widgets/manager_ui.dart';
import '../../rep/widgets/rep_ui.dart';

/// Component gallery (Figma frame 3:32 "Component system"): every shared widget in its states.
/// Reached from Settings; values here are labelled samples, not data.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final _field = TextEditingController();
  bool _chip = true;
  int _toggle = 0;
  String? _filter;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  /// Gallery controls are live: tapping one confirms the interaction in a snackbar.
  void _demo() => toast(context, context.l.gallerySample);

  Widget _section(String title, List<Widget> children) => BrandCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CardHeading(title: title),
          const SizedBox(height: BrandTokens.s16),
          Wrap(spacing: BrandTokens.s16, runSpacing: BrandTokens.s16, crossAxisAlignment: WrapCrossAlignment.center, children: children),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return ListView(
      padding: const EdgeInsets.fromLTRB(BrandTokens.pagePadH, BrandTokens.pagePadTop, BrandTokens.pagePadH, BrandTokens.pagePadBottom),
      children: [
        PageHeading(title: l.galleryTitle, subtitle: l.gallerySubtitle),
        const SizedBox(height: BrandTokens.sectionGap),
        _section(l.galleryButtons, [
          BrandButton(label: l.newTask, onPressed: _demo),
          BrandButton.secondary(label: l.export, onPressed: _demo),
          BrandButton(label: l.rejectStore, kind: BrandButtonKind.danger, onPressed: _demo),
          BrandButton(label: l.signIn, kind: BrandButtonKind.outline, onPressed: _demo),
          BrandButton(label: l.save, onPressed: null),
          BrandButton(label: l.save, busy: true, onPressed: _demo),
          SizedBox(width: 300, child: SearchInput(hint: l.storeSearchHint, onChanged: (_) {})),
          SizedBox(width: 240, child: LabeledField(label: l.fieldName, child: BrandTextField(controller: _field, hint: l.sampleStoreName))),
          FilterDropdownChip<String>(
            label: l.allSizes,
            allLabel: l.allSizes,
            value: _filter,
            options: [('large', l.legendLarge), ('medium', l.legendMedium), ('small', l.legendSmall)],
            onSelected: (v) => setState(() => _filter = v),
          ),
          BrandChip(label: l.benchmark, selected: _chip, onTap: () => setState(() => _chip = !_chip)),
          ChipToggle<int>(value: _toggle, options: [(0, l.boardView), (1, l.tableView)], onChanged: (v) => setState(() => _toggle = v)),
        ]),
        const SizedBox(height: BrandTokens.sectionGap),
        // iPhone rep components (Stitch design system).
        _section(l.galleryPhone, [
          SizedBox(width: 240, child: RepButton(label: l.repCheckIn, icon: Icons.pin_drop, onPressed: _demo)),
          RepButton(label: l.repCheckOut, icon: Icons.logout, kind: RepButtonKind.danger, expand: false, onPressed: _demo),
          RepButton(label: l.retry, kind: RepButtonKind.dark, expand: false, onPressed: _demo),
          RepIconButton(icon: Icons.add, primary: true, tooltip: l.repAddStore, onPressed: _demo),
          RepChip(label: l.repBenchmark, selected: _chip, onTap: () => setState(() => _chip = !_chip)),
          RepChip(
            label: l.allStatuses,
            icon: Icons.keyboard_arrow_down,
            onTap: () => showRepPicker<String>(context, title: l.allStatuses, selected: null, options: [
              (null, l.allStatuses),
              for (final s in const ['approved', 'pending', 'rejected']) (s, context.statusLabel(s)),
            ]),
          ),
          RepToggle(value: _chip, onChanged: (v) => setState(() => _chip = v)),
          for (final s in const ['approved', 'pending', 'rejected']) RepPill(label: context.statusLabel(s), color: RepPill.forStatus(s)),
          const SizedBox(width: 240, child: RepLiquidBar(value: 0.35)),
          const SizedBox(width: 240, child: RepStepper(step: 1)),
          SizedBox(width: 240, child: RepCard(child: Text(l.sampleStoreName, style: RepText.titleLg()))),
          SizedBox(width: 180, child: ManagerKpiCard(label: l.kpiVisits, value: context.n(42), note: l.kpiUp(context.pct(12)), noteColor: BrandTokens.success)),
          SizedBox(width: 320, child: ManagerStaleBanner(error: ApiException('network', 'network'))),
          SizedBox(width: 320, child: ManagerOffline(error: ApiException('network', 'network'), onRetry: _demo)),
        ]),
        const SizedBox(height: BrandTokens.sectionGap),
        _section(l.galleryStatuses, [
          for (final s in const ['pending', 'approved', 'rejected', 'open', 'done', 'cancelled'])
            StatusPill(label: context.statusLabel(s), color: StatusPill.colorFor(s)),
          BenchmarkBadge(label: l.benchmark),
          DotLabel(label: l.systemsOk, color: BrandTokens.success),
          DotLabel(label: l.signalLost, color: BrandTokens.danger),
          Row(mainAxisSize: MainAxisSize.min, children: [
            const SyncDrop(state: SyncState.pending),
            Text(l.syncPending, style: BrandText.caption()),
            const SizedBox(width: BrandTokens.s12),
            const SyncDrop(state: SyncState.synced),
            Text(l.syncDone, style: BrandText.caption()),
            const SizedBox(width: BrandTokens.s12),
            const SyncDrop(state: SyncState.error),
            Text(l.syncError, style: BrandText.caption()),
          ]),
        ]),
        const SizedBox(height: BrandTokens.sectionGap),
        _section(l.galleryData, [
          SizedBox(width: 273, child: KpiTile(label: l.sampleKpiLabel, value: context.n(128), note: l.kpiUp(context.pct(18)))),
          SizedBox(width: 273, child: KpiTile(label: l.kpiVisits, value: context.n(346), note: l.kpiDown(context.pct(4)), noteColor: BrandTokens.danger)),
          SizedBox(
            width: 236,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final v in const [0.25, 0.6, 0.92]) ...[LiquidProgress(value: v), const SizedBox(height: BrandTokens.s12)],
            ]),
          ),
          DonutChart(
            center: context.n(128),
            caption: l.totalStores,
            segments: [(32, sizeColor('large')), (58, sizeColor('medium')), (38, sizeColor('small'))],
          ),
          SizedBox(
            width: 420,
            height: 160,
            child: LineChart(
              labels: [for (var i = 0; i < 7; i++) context.weekdayShort(DateTime(2026, 12, 5 + i))],
              series: const [LineSeries([40, 44, 43, 52, 49, 56, 55], BrandTokens.yellow)],
            ),
          ),
          SizedBox(
            width: 420,
            height: 160,
            child: BarChart(
              values: const [38, 44, 40, 52, 46, 58, 54],
              targets: const [45, 45, 45, 55, 50, 60, 55],
              labels: [for (var i = 0; i < 7; i++) context.weekdayShort(DateTime(2026, 12, 5 + i))],
            ),
          ),
          SizedBox(
            width: 640,
            height: 42 + 58 * 2,
            child: BrandTable<int>(
              rows: const [0, 1],
              rowKey: (i) => '$i',
              selectedKey: '0',
              columns: [
                BrandColumn(label: l.colStoreName, flex: 3, cell: (_) => cellText(l.sampleStoreName, strong: true)),
                BrandColumn(label: l.colTerritory, flex: 2, cell: (_) => cellText(l.sampleTerritory)),
                BrandColumn(label: l.colRep, flex: 2, cell: (_) => cellText(l.sampleRep)),
                BrandColumn(
                  label: l.colStatus,
                  width: 120,
                  cell: (i) => StatusPill(label: context.statusLabel(i == 0 ? 'pending' : 'approved'), color: StatusPill.colorFor(i == 0 ? 'pending' : 'approved')),
                ),
              ],
            ),
          ),
        ]),
        const SizedBox(height: BrandTokens.sectionGap),
        _section(l.galleryMap, [
          const StorePin(sizeCode: 'large'),
          const StorePin(sizeCode: 'medium'),
          const StorePin(sizeCode: 'small'),
          const StorePin(sizeCode: 'large', benchmark: true),
          const StorePin(sizeCode: 'small', selected: true),
          ClusterBubble(count: 8, label: context.n(8)),
          ClusterBubble(count: 240, label: context.n(240)),
          const RepMarker(),
          const RepMarker(selected: true),
          const RepMarker(lost: true),
          const RepMarker(offShift: true),
          const VisitStop(number: 1),
          const VisitStop(number: 2),
        ]),
        const SizedBox(height: BrandTokens.sectionGap),
        _section(l.gallerySample, [
          const SizedBox(width: 200, height: 80, child: LoadingView()),
          SizedBox(width: 240, height: 100, child: EmptyView(text: l.noResults)),
          SizedBox(width: 320, height: 140, child: ErrorView(error: Exception(l.errNetwork), onRetry: _demo)),
        ]),
      ],
    );
  }
}
