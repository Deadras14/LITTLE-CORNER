# Art Direction — Visual Style Lock (`Little Corner`)

## 1. Visual Identity
**Target Style:** Cozy Stylized 3D — warm, inviting, readable Filipino neighborhood atmosphere.

- **Geometry:** Clean low-to-mid poly stylized meshes with soft, readable silhouettes (avoid jagged ultra-low-poly triangulation or high-frequency realistic noise).
- **Color Palette:** Warm tropical daylight (`#FFF4D6` sun tint), lush tropical greens, warm terracotta/cream/pastel neighborhood walls, vibrant sari-sari accents (soft coral, teal, mango yellow).
- **Lighting & Atmosphere:**
  - `DirectionalLight3D`: Warm golden-morning / late-afternoon angle, soft PCF shadows (`directional_shadow/mode = Soft Low/Medium`), ambient sky fill via `ProceduralSkyMaterial` in `WorldEnvironment`.
  - **Material Roughness Standard:** Matte-to-satin surfaces (`roughness = 0.65–0.85` for plaster, wood, foliage, fabric; `0.30–0.45` for painted metal/vehicles; `0.10–0.20` for glass/puddles). Avoid mirror-glossy plastic looks on buildings or skin.

---

## 2. Visual Consistency Report (Supplied Packs)

### Recommended Primary Assets (Style Lock Anchors)
- **Vegetation Reference:** `Stylized Nature MegaKit[Standard]` (`res://assets/vegetation/stylized_nature/`)
- **Urban / Storefront Architecture:** `Downtown City MegaKit[Standard]` (`res://assets/buildings/downtown_city/`)
- **Roads & Sidewalks:** `Kenney City Kit Roads 2.2` (`res://assets/environment/roads/`)
- **Vehicles:** `Kenney Car Kit 3.1` (`res://assets/vehicles/kenney_cars/`)
- **Interiors & Furniture:** `Kenney Furniture Kit 2.0` (`res://assets/furniture/kenney_furniture/`)
- **Food & Sari-Sari Goods:** `Kenney Food Kit 2.0` (`res://assets/food/kenney_food/`)
- **UI & Icons:** `Kenney UI Pack 2.0`, `Kenney Game Icons`, `Kenney Input Prompts 1.5`

### Recommended Secondary Assets
- `KayKit Forest Nature Pack 1.0` & `Kenney Nature Kit 2.1` (background trees, rocks, wooden fences, bridges)
- `Kenney City Kit Suburban 2.0`, `Commercial 2.1`, `Modular Buildings 2.1` (neighborhood blockout & modular sari-sari/house prototyping)
- `Quaternius Ultimate House Interior Pack` & `Ultimate Food Pack` (selective hero props after FBX material roughness tuning)
- `Quaternius Farm Buildings` & `Farm Animals` (`Pug`, `Pig`, `Cow` for neighborhood pets/outskirts)

### Assets Requiring Material or Scaling Adjustments
- **Kenney 3D Kits:** Use flat/paletted materials with uniform roughness; apply a shared `roughness` override (`~0.75` for buildings/roads, `0.35` for cars) so they sit naturally beside `Downtown City MegaKit` and `Stylized Nature MegaKit`.
- **Quaternius Legacy FBX Packs:** Verify 1.0m unit scale on import; clamp specular/metallic values if legacy Blinn-Phong imports look overly shiny.

### Assets Unsuitable / Rejected for Current Art Direction
- **`Quaternius Realistic Car Pack`:** Realistic proportions and sharp automotive silhouettes clash with stylized characters and Kenney/MegaKit buildings. **Rejected.**
- **`Kenney Sci-Fi Sounds` & `Voiceover Pack: Fighter`:** Out of genre for a cozy Filipino life simulator. **Rejected.**
- **`Universal Base Characters[Standard]` (Visual Mesh):** Superhero bodysuit proportions are unsuitable for final civilian/Filipino characters (retained strictly as a temporary rig/animation test dummy).

---

## 3. World & Environment Scale Standards (1 Godot Unit = 1 Meter)

| Element | Standard Dimension | Notes |
|---|---|---|
| **Player / NPC Height** | `1.70 m – 1.75 m` | Eye level at `~1.55 m` |
| **Doorway Opening** | `1.10 m` wide × `2.20 m` tall | Generous clearance for 3rd-person camera & NPC pathing |
| **Window Sill / Height** | Sill at `0.90 m`, height `1.10 m` | Aligned to interior furniture |
| **Story / Floor Height** | `3.00 m` (ground floor `3.20 m` for stores) | Prevents cramped interior camera |
| **Two-Lane Neighborhood Road** | `6.00 m – 7.00 m` wide | Matches Kenney road tiles (`1.0x` or scaled uniformly) |
| **Sidewalk Width / Curb Height** | `1.80 m – 2.20 m` wide, `0.15 m` curb | Comfortable for pedestrians & sari-sari frontage |
| **Streetlight Height** | `4.20 m – 4.80 m` | Warm `OmniLight3D` / baked or vertex-lit night glow |
