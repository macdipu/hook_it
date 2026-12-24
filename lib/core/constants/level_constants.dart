/// Level-format limits checked by the validator
/// (docs/05-level-format-spec.md §4).
library;

/// Fewest vertices of a `poly` solid (L006).
const int kMinPolyVertices = 3;

/// Most vertices of a `poly` solid; the Box2D polygon limit (L006).
const int kMaxPolyVertices = 8;

/// Above this many dynamic bodies a level gets a performance warning (L012).
const int kMaxDynamicBodies = 60;

/// Fewest teeth of a cog (L013).
const int kMinCogTeeth = 3;

/// Most teeth of a cog (L013); each tooth is one physics shape.
const int kMaxCogTeeth = 24;

/// Above this tooth-tip speed (m/s) a cog gets a warning (L014): the tips
/// then move more than 0.1 m per tick and knock payloads through walls.
const double kMaxCogTipSpeed = 6;

/// Extra ticks a printed solution allows after its winning tick.
const int kSolutionTickMargin = 60;
