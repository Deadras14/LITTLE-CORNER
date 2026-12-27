# Character Production Specification — Little Corner

## 1. Evaluation of Supplied `Universal Base Characters[Standard]`
Inspected files in `res://assets/characters/universal_base/`:
- **Meshes:** `Superhero_Male_FullBody.gltf`, `Superhero_Female_FullBody.gltf`
- **Skeleton:** 65-bone humanoid rig (`root`, `pelvis`, `spine_01..03`, `neck_01`, `Head`, `clavicle_l/r`, `upperarm_l/r`, `lowerarm_l/r`, `hand_l/r`, full finger chains, `thigh/calf/foot/ball_l/r`). Matches `UAL1_Standard.glb` 100% (0 missing/extra bones).
- **Hairstyles (6):** `Hair_Beard`, `Hair_Buns`, `Hair_Buzzed`, `Hair_BuzzedFemale`, `Hair_Long`, `Hair_SimpleParted` + 2 eyebrow meshes (`Eyebrows_Female`, `Eyebrows_Regular`).
- **Skin Textures:** `Dark` and `Light` base color, normal, roughness.
- **Broken References Found:** `Superhero_Male_FullBody.gltf` references `T_Hair_1_Normal_png.png` & `T_Eye_Normal_png.png`; `Superhero_Female_FullBody.gltf` references `T_Eye_Normal_png.png` (actual files are `T_Hair_1_Normal.png` and `T_Eye_Normal.png`).

### Verdict
**Unsuitable for final player or NPCs.** The supplied meshes have **superhero/athletic bodysuit proportions** and include **zero civilian clothing** (no t-shirts, polos, shorts, jeans, skirts, dresses, tsinelas/slippers, or aprons). They are approved **strictly as temporary animation/rig test dummies** during Phase 0/1 technical prototyping.

---

## 2. Target Civilian Character Specification (Filipino Life Sim)
- **Proportions:** Everyday stylized civilian (`~6.5–7` heads tall, `1.70 m` average height), approachable, friendly silhouette, softer shoulders/waist than superhero base.
- **Options:** Male, Female, and Neutral body variants; warm Filipino skin tone palette (morena, kayumanggi, fair, deep brown — `4–6` presets via shader/albedo tint or palette swap).
- **Hair Variations (Target Minimum for Phase 2+):** 8–12 casual hairstyles (short crop, side-part, bob, ponytail, messy bun, curly/wavy, bangs, beard/mustache options).
- **Clothing System (Modular Slot Architecture):**
  - `Head/Hat` (optional cap, salakot, headband)
  - `Hair` (rigged to `Head` bone or skinned)
  - `Top` (t-shirt, sando, polo, barong/casual blouse, sari-sari apron)
  - `Bottom` (shorts, maong/jeans, casual pants, skirt)
  - `Footwear` (tsinelas/sandals, sneakers, slip-ons)
- **Material & Mobile Performance Standards:**
  - Max `2–3` material slots per character (`Skin`, `Hair`, `Outfit` atlas).
  - Texture budget: `512x512` (or `1024x1024` shared outfit atlas), `ORM` packed (Occlusion/Roughness/Metallic), `roughness ~0.75` for fabric/skin.
- **Skeleton & Retargeting Requirement:**
  - **Recommended:** Author or source civilian characters (e.g., **KayKit Character Animations / Adventurers** or custom Blender civilian meshes) **retarged to Godot `SkeletonProfileHumanoid`** OR directly rigged to the **65-bone UAL1 skeleton** so all 43 `UAL1_Standard.glb` animations work out of the box.
