import 'dart:math' as math;
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// A deterministic, connected-looking jigsaw silhouette for one grid cell.
/// Adjacent edges use the same seed and opposite directions so tabs match.
class JigsawPiece extends StatelessWidget {
  const JigsawPiece({super.key, required this.image, required this.index, required this.rows, this.rotation = 0});
  final ImageProvider image;
  final int index;
  final int rows;
  final int rotation;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth, h = c.maxHeight;
      if (!w.isFinite || !h.isFinite || w <= 0 || h <= 0) return const SizedBox.shrink();
      final col = index % rows, row = index ~/ rows;
      final top = row == 0 ? 0 : _edge(row - 1, col);
      final right = col == rows - 1 ? 0 : _edge(row, col);
      final bottom = row == rows - 1 ? 0 : -_edge(row, col);
      final left = col == 0 ? 0 : -_edge(row, col - 1);
      return ClipPath(
        clipper: _JigsawClipper(top: top, right: right, bottom: bottom, left: left),
        child: ClipRect(child: SizedBox(width: w, height: h, child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: w * rows, maxWidth: w * rows,
          minHeight: h * rows, maxHeight: h * rows,
          child: Transform.translate(
            offset: Offset(-col * w, -row * h),
            child: Image(image: image, width: w * rows, height: h * rows, fit: BoxFit.cover),
          ),
        ))),
      );
    });
  }

  // Shared edge sign: adjacent cells read the same value from opposite sides.
  int _edge(int r, int c) => ((r * 73856093 ^ c * 19349663 ^ rows * 83492791) & 1) == 0 ? 1 : -1;
}

class _JigsawClipper extends CustomClipper<Path> {
  const _JigsawClipper({required this.top, required this.right, required this.bottom, required this.left});
  final int top, right, bottom, left;

  @override
  Path getClip(Size s) {
    final w = s.width, h = s.height;
    final tab = math.min(w, h) * .17;
    final p = Path()..moveTo(0, 0);
    void edgeTop() {
      if (top == 0) { p.lineTo(w, 0); return; }
      p.lineTo(w * .34, 0);
      p.cubicTo(w * .36, -top * tab * .25, w * .39, -top * tab, w * .5, -top * tab);
      p.cubicTo(w * .61, -top * tab, w * .64, -top * tab * .25, w * .66, 0);
      p.lineTo(w, 0);
    }
    void edgeRight() {
      if (right == 0) { p.lineTo(w, h); return; }
      p.lineTo(w, h * .34);
      p.cubicTo(w + right * tab * .25, h * .36, w + right * tab, h * .39, w + right * tab, h * .5);
      p.cubicTo(w + right * tab, h * .61, w + right * tab * .25, h * .64, w, h * .66);
      p.lineTo(w, h);
    }
    void edgeBottom() {
      if (bottom == 0) { p.lineTo(0, h); return; }
      p.lineTo(w * .66, h);
      p.cubicTo(w * .64, h + bottom * tab * .25, w * .61, h + bottom * tab, w * .5, h + bottom * tab);
      p.cubicTo(w * .39, h + bottom * tab, w * .36, h + bottom * tab * .25, w * .34, h);
      p.lineTo(0, h);
    }
    void edgeLeft() {
      if (left == 0) { p.close(); return; }
      p.lineTo(0, h * .66);
      p.cubicTo(left * tab * .25, h * .64, left * tab, h * .61, left * tab, h * .5);
      p.cubicTo(left * tab, h * .39, left * tab * .25, h * .36, 0, h * .34);
      p.close();
    }
    edgeTop(); edgeRight(); edgeBottom(); edgeLeft();
    return p;
  }

  @override
  bool shouldReclip(covariant _JigsawClipper old) =>
      old.top != top || old.right != right || old.bottom != bottom || old.left != left;
}
