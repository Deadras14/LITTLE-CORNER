# Asset Catalog — Little Corner

Complete inventory of all 32 supplied asset packs, their formats, art direction alignment, and runtime suitability for **Little Corner** (Cozy Stylized 3D Filipino Life Simulator on Godot 4.8 Mobile/Android).

---

## 1. Characters & Animations

| Pack | Format Extracted | Key Contents | Art Style Fit | Runtime Status |
|---|---|---|---|---|
| **Universal Base Characters [Standard]** (`res://assets/characters/universal_base/`) | glTF + BIN + PNG | `Superhero_Male_FullBody.gltf`, `Superhero_Female_FullBody.gltf`, 6 hairstyles (`Hair_Beard`, `Hair_Buns`, `Hair_Buzzed`, `Hair_BuzzedFemale`, `Hair_Long`, `Hair_SimpleParted`), 2 eyebrows, 2 skin tones (`Dark`, `Light`) | **Unsuitable as final player/NPC** (superhero/bodysuit proportions, zero civilian clothing) | **Prototype / Rig Reference Only** (has 3 broken texture URIs `*_png.png` in glTF) |
| **Universal Animation Library [Standard]** (`res://assets/animations/universal_library/`) | GLB | `UAL1_Standard.glb` (in-place) & `UAL1_Standard_RM.glb` (root motion); 43 animations on 65-bone UE-style humanoid rig | **Compatible** (clean stylized motion) | **Approved (Primary Animation Library)** — 100% bone match with Universal Base rig |

---

## 2. Vegetation & Nature

| Pack | Format Extracted | Key Contents | Art Style Fit | Runtime Status |
|---|---|---|---|---|
| **Stylized Nature MegaKit [Standard]** (`res://assets/vegetation/stylized_nature/`) | glTF + BIN + PNG | 68 nature models: trees (`CommonTree`, `Pine`, `TwistedTree`, `DeadTree`), bushes, flowers, ferns, clover, grass, rocks, pebbles | **Primary Vegetation Reference** (soft stylized foliage, cohesive color & silhouette) | **Approved (Primary)** — note 2048px textures & non-POT `Flowers.png` (1008x981) require Android import caps |
| **KayKit Forest Nature Pack 1.0** (`res://assets/vegetation/kaykit_forest/`) | glTF + BIN + PNG | 105 nature models: trees, bushes, rocks, logs, stumps, hills using a single 1024x1024 palette atlas | **Secondary** (chunkier/blockier than MegaKit; good for distant/background trees or rocks with material tuning) | **Approved (Secondary)** |
| **Kenney Nature Kit 2.1** (`res://assets/vegetation/kenney_nature/`) | GLB | 329 models: stylized trees, rocks, paths, wooden bridges, fences, camp props | **Secondary** (simpler low-poly flat/vertex-colored style; pairs well with Kenney roads/buildings if roughness matched) | **Approved (Secondary)** |

---

## 3. Buildings, Roads & Environment

| Pack | Format Extracted | Key Contents | Art Style Fit | Runtime Status |
|---|---|---|---|---|
| **Downtown City MegaKit [Standard]** (`res://assets/buildings/downtown_city/`) | glTF + BIN + PNG | 153 modular architectural pieces: brick/concrete walls, trim, columns, windows, doors, awnings, streetlights, sidewalks | **Primary Urban/Commercial Kit** (matches Stylized Nature MegaKit texel/material quality) | **Approved (Primary)** — requires Android texture size cap (2048px -> 512/1024px) |
| **Kenney City Kit Suburban 2.0** (`res://assets/buildings/kenney_suburban/`) | GLB | 40 models: suburban houses, fences, driveways, trees, hedges | **Secondary / Blockout** (clean low-poly; good for residential neighborhood prototyping or distant blocks) | **Approved (Prototype / Secondary)** |
| **Kenney City Kit Commercial 2.1** (`res://assets/buildings/kenney_commercial/`) | GLB | 41 models: shops, commercial buildings, signage | **Secondary / Blockout** | **Approved (Prototype / Secondary)** |
| **Kenney Modular Buildings 2.1** (`res://assets/buildings/kenney_modular/`) | GLB | 108 modular wall/roof/door/window pieces | **Secondary** (useful for custom sari-sari store / Filipino house blockouts) | **Approved (Secondary)** |
| **Kenney City Kit Roads 2.2** (`res://assets/environment/roads/`) | GLB | 95 road tiles: straight, curves, intersections, crosswalks, bridges, curbs | **Primary Road Grid** (consistent scale, clean geometry, low draw calls) | **Approved (Primary)** |
| **Quaternius Buildings Pack (Jan 2019)** (`res://assets/buildings/quaternius_buildings/`) | FBX + PNG | 9 pre-built buildings/houses | **Secondary** (older flat-shaded Quaternius style; FBX-only) | **Conditional (Needs FBX import check & material tuning)** |
| **Quaternius Farm Buildings (Sept 2018)** (`res://assets/buildings/quaternius_farm/`) | FBX + PNG | 13 rural/farm structures (barn, chicken coop, fence, well, water tower) | **Secondary** (useful for provincial/outskirts props like wells, fences, coops) | **Conditional (FBX)** |

---

## 4. Interiors, Furniture, Food, Vehicles & Animals

| Pack | Format Extracted | Key Contents | Art Style Fit | Runtime Status |
|---|---|---|---|---|
| **Kenney Furniture Kit 2.0** (`res://assets/furniture/kenney_furniture/`) | GLB | 140 interior furniture pieces (beds, tables, chairs, kitchen counters, bathroom fixtures, TV, shelves) | **Primary Interior Kit** (clean GLB, consistent scale, low poly) | **Approved (Primary)** |
| **Quaternius Ultimate House Interior Pack** (`res://assets/interiors/quaternius_house/`) | FBX + JPG | 123 interior props (sofas, beds, kitchen appliances, decor, plants) | **Secondary** (more detailed silhouettes than Kenney; requires FBX import & scale normalization) | **Conditional (FBX)** |
| **Kenney Food Kit 2.0** (`res://assets/food/kenney_food/`) | GLB | 200 food/kitchen items (fruits, bread, drinks, utensils, plates, snacks) | **Primary Food/Store Stock** (great for sari-sari shelves & eateries) | **Approved (Primary)** |
| **Quaternius Ultimate Food Pack** (`res://assets/food/quaternius_food/`) | FBX + PNG | 103 food items | **Secondary** (FBX-only; use selectively where Kenney lacks an item) | **Conditional (FBX)** |
| **Kenney Car Kit 3.1** (`res://assets/vehicles/kenney_cars/`) | GLB | 50 stylized vehicles (sedan, van, taxi, police, delivery truck, scooter/tractor) | **Primary Vehicles** (cozy stylized proportions match neighborhood tone) | **Approved (Primary)** |
| **Quaternius Realistic Car Pack** (`res://assets/vehicles/quaternius_realistic/`) | FBX + PNG | 7 realistic-proportioned cars (Cop, NormalCar1/2, SUV, SportsCar1/2, Taxi) | **Unsuitable** (realistic proportions clash with stylized characters & Kenney/MegaKit world) | **Rejected for Runtime** |
| **Quaternius Farm Animals** (`res://assets/animals/quaternius_farm/`) | FBX | 7 animals (`Cow`, `Horse`, `Llama`, `Pig`, `Pug`, `Sheep`, `Zebra`) | **Secondary** (`Pug`, `Pig`, `Cow` usable for neighborhood pets/provincial outskirts; `Zebra`/`Llama` out of setting) | **Conditional (FBX)** |

---

## 5. Audio, UI, Icons & Fonts

| Pack | Format Extracted | Key Contents | Art Style Fit | Runtime Status |
|---|---|---|---|---|
| **Kenney UI Pack 2.0** (`res://assets/ui/kenney_ui/`, `res://assets/fonts/kenney_ui/`) | PNG, SVG, TTF, OGG | Rounded panels, buttons, sliders, checkboxes, 2 TTF fonts, 6 UI sounds | **Primary UI Base** | **Approved (Primary)** |
| **Kenney Input Prompts 1.5A** (`res://assets/ui/input_prompts/`) | PNG, SVG | Touch/generic/flairs + Keyboard/Mouse/Controller prompts | **Primary Input Prompts** | **Approved (Primary)** |
| **Kenney Game Icons** (`res://assets/icons/kenney_game_icons/`) | PNG | 420+ clean flat white icons (tintable for HUD, inventory, map, shops) | **Primary Icons** | **Approved (Primary)** |
| **Kenney Interface Sounds / UI Audio** | OGG | 152 crisp UI click/hover/open/confirm sounds | **Primary UI Audio** | **Approved (Primary)** |
| **Kenney Impact / RPG / Digital / Casino Audio** | OGG | 300+ footsteps, door/wood/glass impacts, coin/cash register chimes | **Primary/Secondary SFX** | **Approved (Selective)** |
| **Kenney Music Jingles** | OGG | 86 short stingers/jingles (quest complete, level up, shop chime) | **Secondary** (no full looping BGM tracks included) | **Approved (Jingles Only)** |
| **Kenney Voiceover Pack #1** | OGG | 95 male/female short voice clips | **Conditional** (generic English announcer lines; not Filipino life-sim NPC barks) | **Conditional** |
| **Kenney Sci-Fi Sounds & Voiceover Fighter** | OGG | 73 sci-fi SFX, 47 fighter grunts | **Unsuitable** (out of genre) | **Rejected for Runtime** |
