/// Level-format limits checked by the validator
/// (docs/05-level-format-spec.md §4).
library;

/// Fewest vertices of a `poly` solid (L006).
const int kMinPolyVertices = 3;

/// Most vertices of a `poly` solid; the Box2D polygon limit (L006).
const int kMaxPolyVertices = 8;

/// Above this many dynamic bodies a level gets a performance warning (L012).
const int kMaxDynamicBodies = 60;
