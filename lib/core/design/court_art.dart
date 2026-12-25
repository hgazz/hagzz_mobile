import 'dart:math' as math;

import 'package:bookit/core/design/sport_visuals.dart';
import 'package:flutter/material.dart';

/// The playing surface seen from above, with the real markings of the sport.
/// Venues have no photos, so this is what a court looks like in the app.
class CourtArt extends StatelessWidget {
  const CourtArt(this.visual, {super.key, this.child});

  final SportVisual visual;
  final Widget? child;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        excluding: child == null,
        child: ColoredBox(
          color: visual.surface,
          child:
              CustomPaint(painter: _CourtPainter(visual.court), child: child),
        ),
      );
}

class _CourtPainter extends CustomPainter {
  const _CourtPainter(this.kind);

  final CourtKind kind;

  // Length to width of the real court.
  double get _ratio => switch (kind) {
        CourtKind.padel => 2,
        CourtKind.tennis => 23.77 / 10.97,
        CourtKind.football => 1.6,
        CourtKind.basketball => 28 / 15,
        CourtKind.volleyball => 2,
        CourtKind.pool => 2.2,
        CourtKind.mat => 1,
        CourtKind.plain => 1,
      };

  @override
  void paint(Canvas canvas, Size size) {
    if (kind == CourtKind.plain || size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);

    // Drawn larger than the frame and turned a little, like a cropped photo.
    final width = math.max(size.height * 1.2, size.width * .44);
    final court = Size(width * _ratio, width);
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-.32);
    canvas.translate(-court.width / 2, -court.height / 2);

    final area = Offset.zero & court;
    canvas.drawRect(area, Paint()..color = Colors.white.withValues(alpha: .08));
    final line = Paint()
      ..color = Colors.white.withValues(alpha: .62)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.6, court.height * .013);
    final w = court.width, h = court.height;
    void seg(double x1, double y1, double x2, double y2, [Paint? p]) => canvas
        .drawLine(Offset(x1 * w, y1 * h), Offset(x2 * w, y2 * h), p ?? line);
    final net = Paint()
      ..color = Colors.white
      ..strokeWidth = line.strokeWidth * 1.7;

    switch (kind) {
      case CourtKind.padel:
        canvas.drawRect(area, line);
        // Service lines are 6.95 m from the net on a 20 m court.
        seg(.1525, 0, .1525, 1);
        seg(.8475, 0, .8475, 1);
        seg(.1525, .5, .8475, .5);
        seg(.5, 0, .5, 1, net);
      case CourtKind.tennis:
        canvas.drawRect(area, line);
        seg(0, .125, 1, .125);
        seg(0, .875, 1, .875);
        seg(.231, .125, .231, .875);
        seg(.769, .125, .769, .875);
        seg(.231, .5, .769, .5);
        seg(.5, 0, .5, 1, net);
      case CourtKind.football:
        canvas.drawRect(area, line);
        seg(.5, 0, .5, 1);
        canvas.drawCircle(area.center, h * .17, line);
        canvas.drawCircle(
            area.center, line.strokeWidth * 1.4, Paint()..color = Colors.white);
        for (final left in [true, false]) {
          for (final (depth, half) in [(.15, .3), (.055, .15)]) {
            final x = left ? 0.0 : w * (1 - depth);
            canvas.drawRect(
                Rect.fromLTWH(x, h * (.5 - half), w * depth, h * half * 2),
                line);
          }
        }
      case CourtKind.basketball:
        canvas.drawRect(area, line);
        seg(.5, 0, .5, 1);
        canvas.drawCircle(area.center, h * .12, line);
        for (final left in [true, false]) {
          final baseline = left ? 0.0 : w;
          final key = w * .207;
          canvas.drawRect(
              Rect.fromLTWH(left ? 0 : w - key, h * .337, key, h * .326), line);
          canvas.drawArc(
              Rect.fromCircle(center: Offset(baseline, h / 2), radius: h * .45),
              left ? -math.pi / 2 : math.pi / 2,
              math.pi,
              false,
              line);
        }
      case CourtKind.volleyball:
        canvas.drawRect(area, line);
        seg(.333, 0, .333, 1);
        seg(.667, 0, .667, 1);
        seg(.5, 0, .5, 1, net);
      case CourtKind.pool:
        canvas.drawRect(area, line);
        for (var lane = 1; lane < 6; lane++) {
          final y = h * lane / 6;
          for (var x = 0.0; x < w; x += h * .11) {
            canvas.drawLine(Offset(x, y), Offset(x + h * .06, y), line);
          }
        }
      case CourtKind.mat:
        for (var i = -1; i <= 2; i++) {
          seg(i.toDouble(), -1, i.toDouble(), 2);
          seg(-1, i.toDouble(), 2, i.toDouble());
          seg(i + .5, -1, i + .5, 2);
          seg(-1, i + .5, 2, i + .5);
        }
      case CourtKind.plain:
        break;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CourtPainter old) => old.kind != kind;
}
