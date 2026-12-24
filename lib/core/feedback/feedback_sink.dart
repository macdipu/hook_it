/// What the player hears and feels, without how (ADR-0023).
///
/// The game and the screens name a [Sfx] or a [HapticPulse]; the app decides
/// what comes out of it (`DeviceFeedback`), and tests use [SilentFeedback].
library;

/// A sound effect. [file] is the base name in `assets/audio/sfx/`, written by
/// `tool/audio/synthesize.py`; with several [variants] the files end in
/// `_1`, `_2`, … and take turns.
enum Sfx {
  /// A button was pressed.
  tap('tap'),

  /// The aim snapped to something.
  aimTick('aim_tick'),

  /// The hook left the launcher.
  fire('fire'),

  /// The hook caught a payload or a handle.
  attach('attach'),

  /// The rope moved to another end.
  reanchor('reanchor'),

  /// The player let go.
  release('release'),

  /// The rope was cut.
  snap('snap'),

  /// A shot caught nothing.
  miss('miss'),

  /// Reeling; a loop.
  reel('reel'),

  /// Something hit rubber, or something rubber hit.
  hitRubber('hit_rubber', variants: 3),

  /// Wood was hit.
  hitWood('hit_wood', variants: 3),

  /// Metal was hit.
  hitMetal('hit_metal', variants: 3),

  /// Stone was hit.
  hitStone('hit_stone', variants: 3),

  /// Ice was hit.
  hitIce('hit_ice', variants: 3),

  /// A balloon popped.
  pop('pop'),

  /// A barrel blew up.
  boom('boom'),

  /// Something fell into water.
  splash('splash'),

  /// A gear was collected.
  gear('gear'),

  /// A lever tipped over.
  lever('lever'),

  /// A pressure plate moved.
  button('button'),

  /// A gate or machine started to move.
  gate('gate'),

  /// A spring pad fired.
  spring('spring'),

  /// Wood gave way.
  crack('crack'),

  /// The attempt failed.
  lost('lost'),

  /// The level was won.
  win('win'),

  /// The first star landed.
  star1('star_1'),

  /// The second star landed.
  star2('star_2'),

  /// The third star landed.
  star3('star_3'),

  /// Coins were paid out.
  coins('coins'),

  /// Something was bought.
  purchase('purchase'),

  /// Not possible, such as too few coins.
  denied('denied'),

  /// A card appeared.
  card('card');

  Sfx(this.file, {this.variants = 1});

  /// The base file name.
  final String file;

  /// How many takes there are.
  final int variants;

  /// The file names of every take, without folder or extension.
  List<String> get files => variants == 1
      ? [file]
      : [for (var i = 1; i <= variants; i++) '${file}_$i'];

  /// The star sound for the [index]th star, from 0.
  static Sfx star(int index) => const [star1, star2, star3][index.clamp(0, 2)];
}

/// A vibration.
enum HapticPulse {
  /// A tick.
  light,

  /// A knock.
  medium,

  /// A blow.
  heavy,

  /// Two knocks: well done.
  success,
}

/// Plays sounds and vibrations. Calls never fail and never wait.
abstract interface class FeedbackSink {
  /// Plays [sfx] once at [volume] (0–1) of the player's setting.
  void play(Sfx sfx, {double volume = 1});

  /// Starts or stops looping [sfx].
  void loop(Sfx sfx, {required bool on});

  /// Vibrates once.
  void pulse(HapticPulse pulse);
}

/// The app's side of a [FeedbackSink]: volumes and music.
abstract interface class FeedbackDevice implements FeedbackSink {
  /// Applies the player's settings; volumes are 0–1.
  void configure({
    required double sfxVolume,
    required double musicVolume,
    required bool haptics,
  });

  /// Loops the music called [track] (`assets/audio/music/<track>.m4a`), or
  /// goes on if it already plays. An unknown track plays the menu music, so a
  /// new world works before it has a tune of its own.
  void playMusic(String track);

  /// Silences everything while the app is in the background.
  void setActive({required bool active});
}

/// The music of the menus, and of worlds without their own.
const String kMenuMusic = 'menu';

/// Does nothing.
class SilentFeedback implements FeedbackDevice {
  /// Creates the sink.
  const SilentFeedback();

  @override
  void play(Sfx sfx, {double volume = 1}) {}

  @override
  void loop(Sfx sfx, {required bool on}) {}

  @override
  void pulse(HapticPulse pulse) {}

  @override
  void configure({
    required double sfxVolume,
    required double musicVolume,
    required bool haptics,
  }) {}

  @override
  void playMusic(String track) {}

  @override
  void setActive({required bool active}) {}
}
