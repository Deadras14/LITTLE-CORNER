# Android Optimization Guidelines — Little Corner

**Target:** Smooth `30–60 FPS` on mid-range Android devices (Snapdragon 6/7 series, Mali/Adreno GPUs) using Godot 4.8 **Mobile Renderer**.

---

## 1. Project & Renderer Defaults (`project.godot`)
- `renderer/rendering_method = "mobile"` (already active)
- `3d/physics_engine = "Jolt Physics"` (already active)
- **Shadow Atlas:** Keep directional shadow distance tight (`40–60 m`), `directional_shadow/split_1` or `2` splits max, avoid real-time shadows on small clutter/grass.
- **Anti-Aliasing:** Disable MSAA on Low preset; `2x` MSAA on Medium/High (or FSR/scaling).
- **Multi-Bounce Occlusion:** Note `lights_and_shadows/multi_bounce_occlusion/enabled=true` is currently set in `project.godot` — disable on Low/Medium Android presets to save GPU cost.

---

## 2. Texture & Asset Budgets
- **Texture Compression:** Use `VRAM Compressed` (`ETC2`/`ASTC` for Android) with mipmaps enabled on all 3D textures.
- **Texture Size Caps:**
  - `Downtown City MegaKit` & `Stylized Nature MegaKit` ship with `2048x2048` PNGs. Override `.import` `process/size_limit` to `1024` (or `512` for bark/clutter) before Android export.
  - NPOT `Flowers.png` (`1008x981`): clamp/resize to `512x512` or `1024x1024` for clean mipmapping.
- **Draw Calls & Instancing:**
  - Target `< 150–250` draw calls per view on Android.
  - Use `MultiMeshInstance3D` for repeated grass tufts, bushes, fences, and street pebbles.
  - Merge static neighborhood block props or use `VisibilityRange` (`visibility_range_end`) on small street clutter (`25–35 m`).
- **Lights:** Max `1` shadow-casting `DirectionalLight3D`. Use baked lightmaps (`LightmapGI`) or unshadowed `OmniLight3D` (max `2–4` active per camera view) for streetlights and interiors.
- **Audio:** Stream `.ogg` Vorbis (`loop` off for SFX); limit simultaneous voices via `AudioManager` pool.

---

## 3. Recommended Quality Presets

| Setting | Low (Budget Android) | Medium (Default Android) | High (Flagship / PC) |
|---|---|---|---|
| **Render Scale** | `0.75` | `0.85–1.0` | `1.0` |
| **MSAA 3D** | Disabled | `2x` | `4x` |
| **Directional Shadows** | Soft Very Low (`25 m`) | Soft Low (`45 m`) | Soft Medium (`65 m`) |
| **Foliage / Clutter Distance** | `20 m` | `35 m` | `60 m` |
| **Target FPS** | `30 FPS` | `60 FPS` (or `30` thermal cap) | `60 FPS` |
