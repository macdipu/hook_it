/// Collision categories and masks (docs/04-physics-spec.md §4).
///
/// Every shape sets `Filter(categoryBits: kCategoryX, maskBits: kMaskX)`.
/// Queries (hook sweep, rope cut) use [kQueryCategoryBits] with one of the
/// ray masks below.
///
/// Box2D v3 only reports a shape to a query when both
/// `shape.categoryBits & query.maskBits` and
/// `shape.maskBits & query.categoryBits` are non-zero. A shape with
/// `maskBits == 0` is therefore invisible to ray casts. Shapes that must
/// collide with nothing but still be found by rays (anchors, handles,
/// cutters) use [kCategoryQueryOnly] as their mask: no shape carries that
/// category, so they never collide, yet queries still see them.
library;

/// Static level geometry: walls, floors, platforms.
const int kCategorySolid = 0x0001;

/// Deliverable objects.
const int kCategoryPayload = 0x0002;

/// Swing anchors (ray cast only).
const int kCategoryAnchor = 0x0004;

/// Mechanism handles (ray cast only).
const int kCategoryHandle = 0x0008;

/// Target sensors.
const int kCategoryTarget = 0x0010;

/// Hazards that hit payloads (spikes, fire, saws' bodies).
const int kCategoryHazard = 0x0020;

/// Hazards that cut the rope (rope ray cast only).
const int kCategoryHazardCutter = 0x0040;

/// Collectible sensors (gears).
const int kCategoryCollectible = 0x0080;

/// Mechanism parts (levers, gates).
const int kCategoryMechanism = 0x0100;

/// Zone sensors (water, wind, fire).
const int kCategoryZone = 0x0200;

/// Branch limbs (World 2): collide with payloads only, invisible to the
/// hook ray (only the branch tip, an anchor shape, is hookable).
const int kCategoryBranch = 0x0400;

/// A category no shape carries; the mask of query-only shapes.
const int kCategoryQueryOnly = 0x8000;

/// Category bits used by every gameplay query (all bits set), so a query
/// sees any shape whose mask is non-zero.
const int kQueryCategoryBits = -1;

/// What solids collide with.
const int kMaskSolid = kCategoryPayload | kCategoryMechanism;

/// What payloads collide with (sensors included).
const int kMaskPayload =
    kCategorySolid |
    kCategoryPayload |
    kCategoryMechanism |
    kCategoryHazard |
    kCategoryTarget |
    kCategoryCollectible |
    kCategoryZone |
    kCategoryBranch;

/// Anchors collide with nothing; only rays find them.
const int kMaskAnchor = kCategoryQueryOnly;

/// Handles collide with nothing; only rays find them.
const int kMaskHandle = kCategoryQueryOnly;

/// What target sensors detect.
const int kMaskTarget = kCategoryPayload;

/// What hazards touch.
const int kMaskHazard = kCategoryPayload;

/// Rope cutters collide with nothing; only the rope ray finds them.
const int kMaskHazardCutter = kCategoryQueryOnly;

/// What collectible sensors detect.
const int kMaskCollectible = kCategoryPayload;

/// What mechanism parts collide with.
const int kMaskMechanism =
    kCategorySolid | kCategoryPayload | kCategoryMechanism;

/// What branch limbs collide with.
const int kMaskBranch = kCategoryPayload;

/// What a falling platform collides with once it falls: payloads only, so
/// it drops through the level and leaves it (docs/04 §8.2).
const int kMaskFallingPlatform = kCategoryPayload;

/// What pulley platforms collide with: payloads only. Their joints guide
/// them, so a wall or floor next to a rail never jams them (docs/04 §8.3).
const int kMaskPulleyPlatform = kCategoryPayload;

/// What zone sensors detect.
const int kMaskZone = kCategoryPayload;

/// The hook sweep ray mask (ADR-0013, docs/04-physics-spec.md §4).
///
/// Solids and solid mechanism parts (closed gates, platforms, seesaw
/// planks) block the shot. The hook sweep skips mechanism sensors (button
/// plates) and lever arms, so only a lever's handle is hookable.
const int kHookRayMask =
    kCategoryPayload |
    kCategoryAnchor |
    kCategoryHandle |
    kCategorySolid |
    kCategoryMechanism;

/// The rope-cut ray mask (docs/03-low-level-design.md §2.5).
const int kRopeCutRayMask = kCategoryHazardCutter;
