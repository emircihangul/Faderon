// SequencerGrid — bugünkü antrenman planı (egzersiz × set) sekans ızgarası.
//
//   SequencerGrid(
//     color: k.workout,
//     rows: [
//       SequencerRow(label: 'Bench press', cells: [
//         SeqCell.done('80×8'), SeqCell.done('80×8'), SeqCell.next(), SeqCell.planned(),
//       ]),
//       SequencerRow(label: 'Barfiks', cells: [SeqCell.planned(), SeqCell.planned()]),
//     ],
//     onCellTap: (row, col) => ...,
//   )
//
// - done   → kanal renginde dolu hücre, içinde kısa metin ("80×8", "0:45").
// - next   → sıradaki set; çerçevesi nabız atar (1,6 s).
// - planned→ sönük LED rengi.
// - Bir hücre done'a geçince "damla" animasyonuyla düşer (420 ms pop).
// - Set sayısı ekrana sığmazsa ızgara yatay kaydırılır.

import 'package:flutter/material.dart';

import '../../../app/konsol_tokens.dart';

enum SeqCellState { planned, next, done }

@immutable
class SeqCell {
  const SeqCell(this.state, [this.text]);
  const SeqCell.planned() : this(SeqCellState.planned);
  const SeqCell.next() : this(SeqCellState.next);
  const SeqCell.done([String? text]) : this(SeqCellState.done, text);

  final SeqCellState state;
  final String? text;

  @override
  bool operator ==(Object other) =>
      other is SeqCell && other.state == state && other.text == text;

  @override
  int get hashCode => Object.hash(state, text);
}

@immutable
class SequencerRow {
  const SequencerRow({required this.label, required this.cells, this.id});

  final String label;
  final List<SeqCell> cells;

  /// Satırın kalıcı kimliği (egzersiz id'si). Sıra değişirse animasyonlar
  /// doğru hücrede kalsın diye anahtar olarak kullanılır.
  final Object? id;
}

class SequencerGrid extends StatelessWidget {
  const SequencerGrid({
    super.key,
    required this.rows,
    this.color,
    this.onCellTap,
    this.onRowTap,
    this.labelWidth = 104,
    this.cellWidth = 48,
    this.cellHeight = 32,
    this.gap = 4,
    this.showHeader = true,
  });

  final List<SequencerRow> rows;
  final Color? color;
  final void Function(int row, int col)? onCellTap;
  final void Function(int row)? onRowTap;
  final double labelWidth;
  final double cellWidth;
  final double cellHeight;
  final double gap;
  final bool showHeader;

  int get columnCount =>
      rows.fold(0, (m, r) => r.cells.length > m ? r.cells.length : m);

  @override
  Widget build(BuildContext context) {
    final k = context.konsol;
    final c = color ?? k.accent;
    final cols = columnCount;
    final labelStyle = TextStyle(
      fontFamily: KonsolFonts.sans,
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: k.ink,
    );

    Widget labelCell(Widget child, {VoidCallback? onTap}) => SizedBox(
          width: labelWidth,
          height: cellHeight,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Align(alignment: AlignmentDirectional.centerStart, child: child),
          ),
        );

    final lines = <Widget>[];
    if (showHeader && cols > 0) {
      lines.add(Row(
        children: [
          labelCell(const SizedBox.shrink()),
          for (var i = 0; i < cols; i++) ...[
            SizedBox(width: gap),
            SizedBox(
              width: cellWidth,
              child: Text(
                '${i + 1}',
                textAlign: TextAlign.center,
                style: KonsolText.label.copyWith(color: k.inkMuted),
              ),
            ),
          ],
        ],
      ));
      lines.add(SizedBox(height: gap));
    }

    for (var r = 0; r < rows.length; r++) {
      final row = rows[r];
      if (r > 0) lines.add(SizedBox(height: gap));
      lines.add(Row(
        key: row.id == null ? null : ValueKey(row.id),
        children: [
          labelCell(
            Text(row.label,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: labelStyle),
            onTap: onRowTap == null ? null : () => onRowTap!(r),
          ),
          for (var i = 0; i < row.cells.length; i++) ...[
            SizedBox(width: gap),
            _SeqCellView(
              cell: row.cells[i],
              color: c,
              width: cellWidth,
              height: cellHeight,
              semanticLabel: '${row.label} ${i + 1}',
              onTap: onCellTap == null ? null : () => onCellTap!(r, i),
            ),
          ],
        ],
      ));
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: lines,
      ),
    );
  }
}

class _SeqCellView extends StatefulWidget {
  const _SeqCellView({
    required this.cell,
    required this.color,
    required this.width,
    required this.height,
    required this.semanticLabel,
    this.onTap,
  });

  final SeqCell cell;
  final Color color;
  final double width;
  final double height;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  State<_SeqCellView> createState() => _SeqCellViewState();
}

class _SeqCellViewState extends State<_SeqCellView>
    with TickerProviderStateMixin {
  late final AnimationController _drop = AnimationController(
    vsync: this,
    duration: KonsolMotion.dropDuration,
    value: 1,
  );
  late final CurvedAnimation _dropCurve =
      CurvedAnimation(parent: _drop, curve: KonsolMotion.drop);
  late final Animation<double> _dropScale =
      _dropCurve.drive(Tween(begin: 0.55, end: 1.0));
  AnimationController? _pulse;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(_SeqCellView old) {
    super.didUpdateWidget(old);
    if (old.cell.state != SeqCellState.done &&
        widget.cell.state == SeqCellState.done &&
        !KonsolMotion.reduced(context)) {
      _drop.forward(from: 0);
    }
    _syncPulse();
  }

  void _syncPulse() {
    final want =
        widget.cell.state == SeqCellState.next && !KonsolMotion.reduced(context);
    if (want && _pulse == null) {
      _pulse = AnimationController(
        vsync: this,
        duration: KonsolMotion.pulseCycle ~/ 2,
      )..repeat(reverse: true);
    } else if (!want && _pulse != null) {
      _pulse!.dispose();
      _pulse = null;
    }
  }

  @override
  void dispose() {
    _dropCurve.dispose();
    _drop.dispose();
    _pulse?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final k = context.konsol;
    final state = widget.cell.state;

    Widget box(double pulse) {
      final (Color fill, Color border) = switch (state) {
        SeqCellState.done => (widget.color, widget.color),
        SeqCellState.next => (
            k.keySurface,
            Color.lerp(k.line, widget.color, 0.4 + 0.6 * pulse)!,
          ),
        SeqCellState.planned => (k.ledOff, k.ledOff),
      };
      return AnimatedContainer(
        duration: KonsolMotion.fillColor,
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: border,
            width: state == SeqCellState.next ? 1.5 : 1,
          ),
        ),
        alignment: Alignment.center,
        child: widget.cell.text == null
            ? null
            : Text(
                widget.cell.text!,
                maxLines: 1,
                overflow: TextOverflow.clip,
                softWrap: false,
                style: KonsolText.valueSmall.copyWith(
                  fontSize: 11,
                  color: state == SeqCellState.done
                      ? KonsolPalette.lightInk
                      : k.inkMuted,
                ),
              ),
      );
    }

    Widget child = _pulse == null
        ? box(1)
        : AnimatedBuilder(
            animation: _pulse!,
            builder: (context, _) =>
                box(Curves.easeInOut.transform(_pulse!.value)),
          );

    child = ScaleTransition(
      scale: _dropScale,
      child: child,
    );

    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      value: widget.cell.text,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: child,
      ),
    );
  }
}
