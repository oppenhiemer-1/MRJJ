import 'package:material_ui/material_ui.dart';

import '../core/theme/brand_tokens.dart';

/// A column of a [BrandTable]. `flex` columns share remaining width; `width` columns are fixed.
class BrandColumn<T> {
  const BrandColumn({required this.label, required this.cell, this.width, this.flex = 1, this.sortKey});

  final String label;
  final Widget Function(T row) cell;
  final double? width;
  final int flex;

  /// Server sort key; header becomes clickable when set.
  final String? sortKey;
}

/// Figma table: header band (ink-deep, yellow SemiBold 12, 42 high) and 58-high rows on ink-2 with
/// an ink-3 bottom border; selected row ink-3. Rows are virtualised (ListView.builder) and the
/// list requests more data near the end ([onLoadMore]) for keyset paging.
class BrandTable<T> extends StatefulWidget {
  const BrandTable({
    super.key,
    required this.columns,
    required this.rows,
    required this.rowKey,
    this.onRowTap,
    this.selectedKey,
    this.onLoadMore,
    this.hasMore = false,
    this.loadingMore = false,
    this.sortKey,
    this.sortAsc = false,
    this.onSort,
    this.rowHeight = BrandTokens.tableRowHeight,
    this.headerHeight = BrandTokens.tableHeaderHeight,
    this.leading,
    this.empty,
    this.rowColor,
  });

  final List<BrandColumn<T>> columns;
  final List<T> rows;
  final String Function(T) rowKey;
  final ValueChanged<T>? onRowTap;
  final String? selectedKey;
  final VoidCallback? onLoadMore;
  final bool hasMore;
  final bool loadingMore;
  final String? sortKey;
  final bool sortAsc;
  final ValueChanged<String>? onSort;
  final double rowHeight;
  final double headerHeight;

  /// Optional leading cell (e.g. checkbox) and its header.
  final ({double width, Widget header, Widget Function(T) cell})? leading;
  final Widget? empty;
  final Color? Function(T)? rowColor;

  @override
  State<BrandTable<T>> createState() => _BrandTableState<T>();
}

class _BrandTableState<T> extends State<BrandTable<T>> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_maybeLoad);
  }

  void _maybeLoad() {
    if (!widget.hasMore || widget.loadingMore || widget.onLoadMore == null) return;
    if (_scroll.position.extentAfter < widget.rowHeight * 20) widget.onLoadMore!();
  }

  @override
  void didUpdateWidget(BrandTable<T> old) {
    super.didUpdateWidget(old);
    // Short first pages may not fill the viewport; keep loading until they do.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) _maybeLoad();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  List<Widget> _cells(Widget Function(BrandColumn<T>) build) => [
        for (final c in widget.columns)
          if (c.width != null) SizedBox(width: c.width, child: build(c)) else Expanded(flex: c.flex, child: build(c)),
      ];

  Widget _header(BrandColumn<T> c) {
    final style = BrandText.cellStrong(BrandTokens.yellow);
    if (c.sortKey == null || widget.onSort == null) return Text(c.label, style: style, overflow: TextOverflow.ellipsis);
    final active = widget.sortKey == c.sortKey;
    return InkWell(
      onTap: () => widget.onSort!(c.sortKey!),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Flexible(child: Text(c.label, style: style, overflow: TextOverflow.ellipsis)),
        if (active) Icon(widget.sortAsc ? Icons.arrow_upward : Icons.arrow_downward, size: 14, color: BrandTokens.yellow),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    const pad = EdgeInsets.symmetric(horizontal: BrandTokens.tableCellPadH);
    final lead = widget.leading;
    return Column(children: [
      Container(
        height: widget.headerHeight,
        color: BrandTokens.inkDeep,
        padding: pad,
        child: Row(children: [
          if (lead != null) SizedBox(width: lead.width, child: lead.header),
          ..._cells(_header),
        ]),
      ),
      Expanded(
        child: widget.rows.isEmpty && !widget.loadingMore && widget.empty != null
            ? widget.empty!
            : Scrollbar(
                controller: _scroll,
                child: ListView.builder(
                  controller: _scroll,
                  itemExtent: widget.rowHeight,
                  itemCount: widget.rows.length + (widget.hasMore || widget.loadingMore ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (i >= widget.rows.length) {
                      return const Center(child: SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2)));
                    }
                    final row = widget.rows[i];
                    final selected = widget.selectedKey != null && widget.rowKey(row) == widget.selectedKey;
                    return Material(
                      color: selected ? BrandTokens.ink3 : (widget.rowColor?.call(row) ?? BrandTokens.ink2),
                      child: InkWell(
                        onTap: widget.onRowTap == null ? null : () => widget.onRowTap!(row),
                        hoverColor: BrandTokens.ink3.withValues(alpha: 0.5),
                        child: Container(
                          padding: pad,
                          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: BrandTokens.ink3))),
                          child: Row(children: [
                            if (lead != null) SizedBox(width: lead.width, child: lead.cell(row)),
                            ..._cells((c) => Align(alignment: AlignmentDirectional.centerStart, child: c.cell(row))),
                          ]),
                        ),
                      ),
                    );
                  },
                ),
              ),
      ),
    ]);
  }
}

/// Plain text cell.
Widget cellText(String text, {Color color = BrandTokens.white, bool strong = false}) =>
    Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: strong ? BrandText.cellStrong(color) : BrandText.cell(color));
