#!/usr/bin/env bash
# Rebuild the whole art pipeline from scratch (docs/14). Git Bash on Windows.
# Override the Blender location with BLENDER=/path/to/blender.exe.
set -euo pipefail
cd "$(dirname "$0")/../.."

BLENDER="${BLENDER:-/c/Program Files/Blender Foundation/Blender 4.5/blender.exe}"
PY="${BLENDER_PY:-$(dirname "$BLENDER")/4.5/python/bin/python.exe}"

echo "== 1/5 master scene"
"$BLENDER" -b --factory-startup --python tool/art/build_master_scene.py
echo "== 2/5 models"
"$BLENDER" -b art/master_scene.blend --python tool/art/build_models.py
echo "== 3/5 renders (128 px/m masters)"
rm -rf art/out/renders
"$BLENDER" -b art/master_scene.blend --python tool/art/render_sprites.py -- --all
echo "== 4/5 atlases (high / standard / low)"
for atlas in $("$PY" -c "import sys; sys.path.insert(0, 'tool/art'); from hookart import assets; print(' '.join(sorted({c['atlas'] for c in assets.all_configs()})))"); do
  "$PY" tool/art/pack_atlases.py --atlas "$atlas"
done
echo "== 5/5 validate"
"$PY" tool/art/validate_assets.py
