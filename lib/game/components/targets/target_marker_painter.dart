import 'dart:math' as math;

import 'package:flame/extensions.dart';
import 'package:hook_it/core/constants/payload_specs.dart';
import 'package:hook_it/core/constants/ui_constants.dart';
import 'package:hook_it/game/components/targets/target_markers.dart';
import 'package:material_ui/material_ui.dart';

/// Draws [TargetMarker]s as small vector glyphs (docs/08-art-and-audio.md).
///
/// Every glyph sits on a dark backdrop disc of [kTargetMarkerRadius] with a
/// light outline. Payload kinds get a colour and a shape each; tags get a
/// chip with the tag's first letter. All sizes are metres: the canvas is in
/// the target's local frame. Visual only.
class TargetMarkerPainter {
  final Map<String, TextPainter> _letters = {};

  final Paint _backdrop = Paint()..color = kTargetMarkerBackdrop;
  final Paint _outline = Paint()
    ..color = kTargetMarkerOutline
    ..style = PaintingStyle.stroke
    ..strokeWidth = kTargetMarkerOutlineWidth;
  final Paint _fill = Paint();
  final Paint _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round;

  /// Draws each of [markers] centred on the matching entry of [centres].
  void paint(Canvas canvas, List<TargetMarker> markers, List<Vector2> centres) {
    for (var i = 0; i < markers.length; i++) {
      final c = centres[i].toOffset();
      canvas
        ..drawCircle(c, kTargetMarkerRadius, _backdrop)
        ..drawCircle(c, kTargetMarkerRadius, _outline);
      switch (markers[i]) {
        case PayloadKindMarker(:final kind):
          _paintKind(canvas, kind, c);
        case TagMarker(:final letter):
          _paintChip(canvas, c, kTargetTagChipColor, letter);
        case UnknownPayloadMarker():
          _paintChip(canvas, c, kTargetUnknownMarkerColor, '?');
      }
    }
  }

  /// Frees the cached text layouts.
  void dispose() {
    for (final t in _letters.values) {
      t.dispose();
    }
    _letters.clear();
  }

  void _paintChip(Canvas canvas, Offset c, Color color, String letter) {
    const r = kTargetMarkerRadius * 0.78;
    _fill.color = color;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: r * 2, height: r * 1.6),
        const Radius.circular(r * 0.5),
      ),
      _fill,
    );
    final text = _letters.putIfAbsent(
      letter,
      () => TextPainter(
        text: TextSpan(
          text: letter,
          style: const TextStyle(
            color: kTargetTagTextColor,
            fontSize: kTargetTagFontSize,
            fontWeight: FontWeight.w800,
            height: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(),
    );
    text.paint(canvas, c - Offset(text.width / 2, text.height / 2));
  }

  void _paintKind(Canvas canvas, PayloadKind kind, Offset c) {
    const g = kTargetMarkerRadius * 0.68;
    final main = kPayloadGlyphColors[kind]!;
    final detail = kPayloadGlyphDetailColors[kind]!;
    _fill.color = main;
    _stroke
      ..color = detail
      ..strokeWidth = g * 0.22;
    switch (kind) {
      case PayloadKind.rubberBall:
        // Red ball with a white seam.
        canvas
          ..drawCircle(c, g, _fill)
          ..drawArc(
            Rect.fromCircle(center: c, radius: g * 0.65),
            math.pi * 1.1,
            math.pi * 0.8,
            false,
            _stroke,
          );
      case PayloadKind.ironBall:
        // Grey ball with a highlight.
        _fill.color = main;
        canvas.drawCircle(c, g, _fill);
        _fill.color = detail;
        canvas.drawCircle(
          c + const Offset(-g * 0.35, -g * 0.35),
          g * 0.28,
          _fill,
        );
      case PayloadKind.woodBox:
        // Brown square with two planks.
        final rect = Rect.fromCircle(center: c, radius: g * 0.85);
        canvas
          ..drawRect(rect, _fill)
          ..drawLine(rect.topLeft, rect.bottomRight, _stroke)
          ..drawRect(rect, _stroke);
      case PayloadKind.balloon:
        // Pink oval on a string.
        final body = Rect.fromCenter(
          center: c - const Offset(0, g * 0.2),
          width: g * 1.5,
          height: g * 1.75,
        );
        _stroke.strokeWidth = g * 0.12;
        canvas
          ..drawLine(
            Offset(c.dx, body.bottom),
            Offset(c.dx, c.dy + g * 1.05),
            _stroke,
          )
          ..drawOval(body, _fill);
      case PayloadKind.boomBarrel:
        // Red barrel with a yellow band.
        final rect = Rect.fromCenter(
          center: c,
          width: g * 1.4,
          height: g * 1.8,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(g * 0.3)),
          _fill,
        );
        _fill.color = detail;
        canvas.drawRect(
          Rect.fromCenter(center: c, width: rect.width, height: g * 0.4),
          _fill,
        );
      case PayloadKind.iceBlock:
        // Pale-blue square with a shine.
        final rect = Rect.fromCircle(center: c, radius: g * 0.85);
        canvas
          ..drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(g * 0.2)),
            _fill,
          )
          ..drawLine(
            rect.topLeft + const Offset(g * 0.35, g * 0.9),
            rect.topLeft + const Offset(g * 0.9, g * 0.35),
            _stroke,
          );
    }
  }
}
