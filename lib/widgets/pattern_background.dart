import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../theme/app_colors.dart';

// Faint line pattern behind a student page. It does not scroll with the page.
// It is always in the widget tree, also for None. Adding and removing it would
// rebuild the page and clear a half-filled form.
class PatternBackground extends StatelessWidget {
  final Widget child;

  const PatternBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Kept as its own layer, so scrolling the page does not redraw it
        RepaintBoundary(
          child: ListenableBuilder(
            listenable: AppSettings.instance,
            builder: (context, _) => CustomPaint(
              painter: PatternPainter.of(context, AppSettings.instance.background),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class PatternPainter extends CustomPainter {
  static const double tileSize = 120;

  final BackgroundPattern pattern;
  final Color pageColor;
  final Color lineColor;

  const PatternPainter({
    required this.pattern,
    required this.pageColor,
    required this.lineColor,
  });

  // Uses the colours of the current light or dark theme
  factory PatternPainter.of(BuildContext context, BackgroundPattern pattern) {
    final colors = AppColors.of(context);
    return PatternPainter(
      pattern: pattern,
      pageColor: colors.page,
      lineColor: colors.accent.withValues(alpha: 0.14),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawColor(pageColor, BlendMode.srcOver);
    if (pattern == BackgroundPattern.none) return;

    // Repeat the tile from the top left until the area is full.
    // All lines are in one path, so lines that touch do not look darker.
    final lines = Path();
    final dots = Path();
    for (double y = 0; y < size.height; y += tileSize) {
      for (double x = 0; x < size.width; x += tileSize) {
        lines.addPath(_tileLines(), Offset(x, y));
        dots.addPath(_tileDots(), Offset(x, y));
      }
    }

    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(lines, linePaint);
    canvas.drawPath(dots, Paint()..color = lineColor);
  }

  Path _tileLines() {
    return switch (pattern) {
      BackgroundPattern.none => Path(),
      BackgroundPattern.geometry => _geometry(),
      BackgroundPattern.circlesAndStripes => _circlesAndStripes(),
      BackgroundPattern.circuit => _circuit(),
    };
  }

  // Only Geometry has filled dots
  Path _tileDots() {
    final path = Path();
    if (pattern == BackgroundPattern.geometry) {
      for (final centre in const [
        Offset(55, 22),
        Offset(104, 58),
        Offset(12, 56),
        Offset(108, 110),
      ]) {
        _addCircle(path, centre, 2);
      }
    }
    return path;
  }

  void _addCircle(Path path, Offset centre, double radius) {
    path.addOval(Rect.fromCircle(center: centre, radius: radius));
  }

  // In addPolygon, true joins the last point to the first and false does not
  Path _geometry() {
    final path = Path()
      // Triangle
      ..addPolygon(const [Offset(12, 34), Offset(26, 10), Offset(40, 34)], true)
      // Hexagon
      ..addPolygon(const [
        Offset(84, 10),
        Offset(97, 17.5),
        Offset(97, 32.5),
        Offset(84, 40),
        Offset(71, 32.5),
        Offset(71, 17.5),
      ], true)
      // Square, 20 x 20 around (28, 82), turned 20 degrees
      ..addPolygon(const [
        Offset(22.02, 69.18),
        Offset(40.82, 76.02),
        Offset(33.98, 94.82),
        Offset(15.18, 87.98),
      ], true)
      // Plus
      ..addPolygon(const [Offset(56, 52), Offset(56, 64)], false)
      ..addPolygon(const [Offset(50, 58), Offset(62, 58)], false)
      // Diamond
      ..addPolygon(const [
        Offset(52, 104),
        Offset(60, 96),
        Offset(68, 104),
        Offset(60, 112),
      ], true);
    _addCircle(path, const Offset(88, 88), 12);
    return path;
  }

  Path _circlesAndStripes() {
    final path = Path()
      ..addPolygon(const [Offset(68, 48), Offset(112, 4)], false)
      ..addPolygon(const [Offset(68, 36), Offset(100, 4)], false)
      ..addPolygon(const [Offset(80, 48), Offset(112, 16)], false)
      ..addPolygon(const [Offset(8, 108), Offset(52, 64)], false)
      ..addPolygon(const [Offset(8, 96), Offset(40, 64)], false)
      ..addPolygon(const [Offset(20, 108), Offset(52, 76)], false);
    for (final radius in const [8.0, 16.0, 24.0]) {
      _addCircle(path, const Offset(30, 30), radius);
      _addCircle(path, const Offset(90, 90), radius);
    }
    return path;
  }

  Path _circuit() {
    final path = Path()
      ..addPolygon(const [
        Offset(0, 20),
        Offset(36, 20),
        Offset(52, 36),
        Offset(77, 36),
      ], false)
      ..addPolygon(const [Offset(83, 36), Offset(100, 36), Offset(120, 20)], false)
      ..addPolygon(const [
        Offset(20, 120),
        Offset(20, 88),
        Offset(36, 72),
        Offset(36, 55),
      ], false)
      ..addPolygon(const [Offset(20, 0), Offset(20, 7)], false)
      ..addPolygon(const [
        Offset(60, 120),
        Offset(60, 96),
        Offset(76, 80),
        Offset(101, 80),
      ], false)
      ..addPolygon(const [Offset(60, 0), Offset(60, 12)], false)
      ..addPolygon(const [
        Offset(87, 104),
        Offset(100, 104),
        Offset(100, 67),
      ], false);
    for (final centre in const [
      Offset(80, 36),
      Offset(36, 52),
      Offset(104, 80),
      Offset(20, 10),
      Offset(60, 15),
      Offset(84, 104),
      Offset(100, 64),
    ]) {
      _addCircle(path, centre, 3);
    }
    return path;
  }

  @override
  bool shouldRepaint(PatternPainter oldDelegate) {
    return oldDelegate.pattern != pattern ||
        oldDelegate.pageColor != pageColor ||
        oldDelegate.lineColor != lineColor;
  }
}
