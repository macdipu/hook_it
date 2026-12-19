#!/usr/bin/env bash
# Copies the spike's inputs into spikes/rive/assets/ (git-ignored):
# - the Hookie idle_blink sprite atlas from art/spikes (run `git lfs pull` first);
# - one sample .riv from the rive package's example assets (MIT, (c) Rive),
#   taken from the local pub cache, so no art is downloaded from the web.
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
root="$(cd "$here/../.." && pwd)"
tier="${1:-standard}"
mkdir -p "$here/assets/hookie" "$here/assets/rive"
cp "$root/art/spikes/hookie_spike_atlas/$tier/hookie_spike.atlas.json" "$here/assets/hookie/"
cp "$root/art/spikes/hookie_spike_atlas/$tier/hookie_spike.atlas.png" "$here/assets/hookie/"
if [[ -n "${LOCALAPPDATA:-}" ]]; then
  cache="$(cygpath "$LOCALAPPDATA" 2>/dev/null || echo "$LOCALAPPDATA")/Pub/Cache"
else
  cache="${PUB_CACHE:-$HOME/.pub-cache}"
fi
src="$cache/hosted/pub.dev/rive-0.14.11/example/assets/perf/rivs"
cp "$src/Zombie_Character.riv" "$here/assets/rive/character.riv"   # vector rig
cp "$src/../../coyote.riv" "$here/assets/rive/parts.riv"            # image-parts rig (embedded PNGs)
ls -la "$here/assets/hookie" "$here/assets/rive"
