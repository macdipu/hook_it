# art/ — 3D source files

Source `.blend` files, textures and render configs. **Track with Git LFS** (or keep in a separate art repository) and never commit large binaries to normal Git.

```bash
git lfs install
git lfs track "*.blend" "*.blend1" "art/**/*.png" "art/**/*.exr" "art/**/*.hdr"
```

Pipeline, render settings, layers and budgets: [docs/14-art-pipeline.md](../docs/14-art-pipeline.md).

```
art/
  master_scene.blend         # camera, lights, render settings — link, don't copy
  payloads/  launcher/  hookie/  mechanisms/  hazards/  worlds/<world>/  vfx/  ui/
  configs/<asset>.yaml       # layers, frame counts, pivots, output names
```
