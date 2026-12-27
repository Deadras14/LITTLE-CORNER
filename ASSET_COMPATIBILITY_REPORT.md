# Asset Compatibility Report — Little Corner

**Engine:** Godot 4.8.stable (Mobile Renderer + Jolt Physics)  
**Target Platform:** Android (Primary), iOS & PC (Future)

---

## 1. Format & Import Compatibility

| Format Category | Packs | Godot 4.8 Status | Notes & Action Required |
|---|---|---|---|
| **GLB (`.glb`)** | All Kenney 3D kits, `Universal Animation Library[Standard]` | **Native, Optimal** | Single-file binary glTF; embedded materials/buffers. Zero broken external paths. |
| **glTF + BIN + PNG (`.gltf`)** | `Stylized Nature MegaKit`, `Downtown City MegaKit`, `KayKit Forest Nature`, `Universal Base Characters` | **Native** | Verified 336 `.gltf` files across extracted directories. **333/336 have 100% valid texture URIs.** |
| **Broken glTF URIs Found** | `Universal Base Characters[Standard]` | **3 Broken URIs** | `Superhero_Male_FullBody.gltf` references `T_Hair_1_Normal_png.png` & `T_Eye_Normal_png.png`; `Superhero_Female_FullBody.gltf` references `T_Eye_Normal_png.png`. Actual files on disk are `T_Hair_1_Normal.png` and `T_Eye_Normal.png`. Must be remapped in Godot import or material override if used for prototyping. |
| **FBX (`.fbx`)** | 6 older Quaternius packs (`Buildings Pack`, `Farm Buildings`, `Farm Animals`, `Realistic Car Pack`, `Ultimate Food Pack`, `Ultimate House Interior Pack`) | **Supported via built-in `ufbx`** | Godot 4.3+ includes built-in `ufbx` importer (no external `FBX2glTF` binary needed). However, older Quaternius FBX files may have 100x scale or legacy Blinn-Phong material roughness that requires per-pack `.import` verification. |
| **Audio (`.ogg`)** | All Kenney Audio packs | **Native, Optimal** | Vorbis `.ogg` streams natively on Android with low memory overhead. |
| **UI / Icons / Fonts (`.png`, `.svg`, `.ttf`)** | `kenney_ui-pack`, `kenney_input-prompts_1.5`, `kenney_game-icons` | **Native, Optimal** | PNGs for raster UI, SVG for crisp resolution-independent scaling, TTF for DynamicFont/FontFile. |

---

## 2. Mobile / Android Compatibility Risks

1. **Oversized Textures (2048x2048):**
   - `Downtown City MegaKit[Standard]` contains 2048x2048 `BaseColor`, `Normal`, and `ORM` PNGs.
   - `Stylized Nature MegaKit[Standard]` contains 2048x2048 `Bark_*` and `Leaf_*` PNGs.
   - **Risk:** High VRAM usage and slow load times on mid/low-end Android devices.
   - **Mitigation:** Configure Godot `.import` `mipmaps/generate = true`, `compress/mode = 2 (VRAM Compressed / ETC2/ASTC)`, and `process/size_limit = 1024` (512 for Low preset / foliage / props).

2. **Non-Power-of-Two (NPOT) Texture:**
   - `Stylized Nature MegaKit[Standard]/glTF/Flowers.png` is `1008 x 981`.
   - **Risk:** NPOT textures can cause suboptimal mipmap generation or compression artifacts on older mobile GPUs.
   - **Mitigation:** Set `process/size_limit = 1024` or pad/resize to `1024 x 1024` in a derived project texture if artifacts appear on Android hardware.

3. **Duplicate Format Exclusion:**
   - Original archives contain `.obj`, `.mtl`, `.stl`, `.dae`, `.blend`, and duplicate `.fbx` alongside `.glb`/`.gltf`.
   - **Action Taken:** Only `.glb`/`.gltf` were extracted for packs that provide them, preventing duplicate imports and wasted `.godot/imported/` cache space.

---

## 3. Character & Animation Rig Compatibility

- **Skeleton Match:** `UAL1_Standard.glb` (43 animations, 65 skin joints) matches `Superhero_Male_FullBody.gltf` (65 bones) and `Superhero_Female_FullBody.gltf` (65 bones) with **0 missing bones and 0 extra bones**.
- **Root Motion vs In-Place:** `UAL1_Standard.glb` (in-place) is recommended for `CharacterBody3D` gameplay movement; `UAL1_Standard_RM.glb` is reserved for cutscenes or root-motion-driven interactions.
- **Content Gap:** `Universal Base Characters[Standard]` lacks everyday civilian clothing, Filipino casual wear, and non-superhero proportions. See `docs/CHARACTER_PRODUCTION_SPEC.md`.
