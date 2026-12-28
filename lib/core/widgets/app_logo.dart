import 'package:flutter/material.dart';

/// The FitTrack mark: an "F" built from progress bars, as on the app icon.
class AppLogo extends StatelessWidget {
  final double size;

  /// Draws the rounded dark tile behind the mark. Turn it off on backgrounds
  /// that already have the tile's colour.
  final bool showTile;

  const AppLogo({super.key, required this.size, this.showTile = true});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'FitTrack logo',
      image: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: _AppLogoPainter(showTile: showTile),
      ),
    );
  }
}

class _AppLogoPainter extends CustomPainter {
  final bool showTile;

  const _AppLogoPainter({required this.showTile});

  // Drawn on a 1024 unit square, the same numbers the launcher icons use.
  static const _bars = [
    (Rect.fromLTWH(282, 248, 128, 528), Color(0xFFFFFFFF)),
    (Rect.fromLTWH(446, 248, 296, 128), Color(0xFF2DD4BF)),
    (Rect.fromLTWH(446, 442, 190, 128), Color(0xFFFF7A00)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 1024, size.height / 1024);
    if (showTile) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(0, 0, 1024, 1024),
          const Radius.circular(225),
        ),
        Paint()..color = const Color(0xFF0C413D),
      );
    } else {
      // Without the tile the mark fills the whole square (528 units tall).
      canvas.translate(512, 512);
      canvas.scale(1024 / 528);
      canvas.translate(-512, -512);
    }
    for (final (rect, color) in _bars) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(18)),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_AppLogoPainter oldDelegate) =>
      oldDelegate.showTile != showTile;
}
