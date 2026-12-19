/// UI and HUD-in-world constants (docs/06-controls-and-ux.md,
/// docs/08-art-and-audio.md). Visual only: nothing here affects the
/// simulation. Sizes in the game world are metres (ADR-0005).
library;

import 'dart:ui';

import 'package:hook_it/core/constants/payload_specs.dart';

/// Radius of one "accepts" marker drawn by a target, in metres.
const double kTargetMarkerRadius = 0.2;

/// Gap between a target's top edge and its marker row, in metres.
const double kTargetMarkerGap = 0.12;

/// Centre-to-centre distance of neighbouring markers, in metres.
const double kTargetMarkerSpacing = 0.5;

/// Width of the outline around each marker, in metres.
const double kTargetMarkerOutlineWidth = 0.04;

/// Font size of a tag chip's letter, in metres.
const double kTargetTagFontSize = 0.26;

/// Backdrop disc behind every marker, so it reads on any scene.
const Color kTargetMarkerBackdrop = Color(0xCC1B2230);

/// Outline of the marker backdrop.
const Color kTargetMarkerOutline = Color(0xFFF4F1E8);

/// Fill of a tag chip.
const Color kTargetTagChipColor = Color(0xFF6C5CE7);

/// Letter colour of a tag chip.
const Color kTargetTagTextColor = Color(0xFFFFFFFF);

/// Fill of the marker for a payload id the level does not define.
const Color kTargetUnknownMarkerColor = Color(0xFF9AA0A6);

/// Main colour of each payload kind's marker glyph.
const Map<PayloadKind, Color> kPayloadGlyphColors = {
  PayloadKind.rubberBall: Color(0xFFE8473C),
  PayloadKind.ironBall: Color(0xFF7D8590),
  PayloadKind.woodBox: Color(0xFFB07A43),
  PayloadKind.balloon: Color(0xFFFF7EB6),
  PayloadKind.boomBarrel: Color(0xFFD63A1F),
  PayloadKind.iceBlock: Color(0xFFA8E6F5),
};

/// Detail colour (stripe, band, shine, planks) of each payload kind's
/// marker glyph.
const Map<PayloadKind, Color> kPayloadGlyphDetailColors = {
  PayloadKind.rubberBall: Color(0xFFFFFFFF),
  PayloadKind.ironBall: Color(0xFFD8DDE3),
  PayloadKind.woodBox: Color(0xFF6E4520),
  PayloadKind.balloon: Color(0xFFFFFFFF),
  PayloadKind.boomBarrel: Color(0xFFFFD23F),
  PayloadKind.iceBlock: Color(0xFFFFFFFF),
};
