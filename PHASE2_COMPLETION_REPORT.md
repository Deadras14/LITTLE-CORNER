# PHASE 2 COMPLETION REPORT — LITTLE CORNER

**Project:** Little Corner (Cozy Open-World Filipino Life Simulator)  
**Engine:** Godot `4.8.stable` (`Mobile` renderer, `Jolt Physics`)  
**Phase Status:** **COMPLETE — Ready for Phase 3**

---

## 1. Areas & Buildings Created

### Main Neighborhood (`Barangay Maligaya`)
- [barangay_maligaya.tscn](file:///Users/emerson/little-corner/scenes/world/neighborhood/barangay_maligaya.tscn):
  - **Connected Road & Sidewalk Grid:** `6.0 m`-wide two-lane East-West street and North-South avenue using `Kenney City Kit Roads 2.2` (`road-crossroad.glb`, `road-straight.glb`, `road-end-round.glb`) with `StaticBody3D` sidewalks (`0.14 m` curb height), streetlights (`light-curved.glb`), and a parked stylized taxi.
  - **Residential District:**
    - [filipino_house_a.tscn](file:///Users/emerson/little-corner/scenes/buildings/residential/filipino_house_a.tscn) (**Kuya's House** — accessible interior + South Residence exterior).
    - [filipino_two_story.tscn](file:///Users/emerson/little-corner/scenes/buildings/residential/filipino_two_story.tscn) (Two-story neighbor residence — exterior-only in Phase 2).
  - **Commercial District:**
    - [sari_sari_store_ext.tscn](file:///Users/emerson/little-corner/scenes/buildings/commercial/sari_sari_store_ext.tscn) (**Aling Nena's Sari-Sari Store** — awning, signboard, food display, street-facing window counter + accessible interior).
    - [carinderia_ext.tscn](file:///Users/emerson/little-corner/scenes/buildings/commercial/carinderia_ext.tscn) (**Kuya Ben's Carinderia** — awning, signboard, outdoor dining table/chair + accessible interior).
  - **Public Space:**
    - [community_park.tscn](file:///Users/emerson/little-corner/scenes/world/parks/community_park.tscn): Community basketball half-court with hoop/backboard, `Kenney Furniture` park benches, `Stylized Nature MegaKit` trees & flowering bushes, and streetlight.
    - **Barangay Noticeboard** at the central street corner.

### Accessible Interiors
1. **Kuya's House Interior:** [test_house_interior.tscn](file:///Users/emerson/little-corner/scenes/interiors/test_house_interior.tscn) (returns to `Spawn_KuyaHouse`).
2. **Aling Nena's Sari-Sari Store Interior:** [sari_sari_interior.tscn](file:///Users/emerson/little-corner/scenes/interiors/shops/sari_sari_interior.tscn) (counter, cooler/fridge, shelves, bread/banana display, stationed Aling Nena, interactive `ShopCounterInteractable`, returns to `Spawn_SariSari`).
3. **Kuya Ben's Carinderia Interior:** [carinderia_interior.tscn](file:///Users/emerson/little-corner/scenes/interiors/restaurants/carinderia_interior.tscn) (dining tables/chairs, serving counter, kitchen fridge, soup display, stationed Kuya Ben, interactive `ShopCounterInteractable`, returns to `Spawn_Carinderia`).

---

## 2. NPCs, Interactions & World Systems

- **NPC Foundation ([npc_controller.gd](file:///Users/emerson/little-corner/scripts/npc/npc_controller.gd), [npc_base.tscn](file:///Users/emerson/little-corner/scenes/npc/npc_base.tscn)):**
  - Uses `CharacterVisual` + `UAL1_Standard.glb` (`Idle`, `Walk`, `Idle_Talking`) and `NavigationAgent3D`.
  - **5 Functional NPCs:** `Ate Maya` (patrolling north sidewalk), `Kuya Tomas` (patrolling park/south street), `Mang Jose` (park visitor), `Aling Nena` (Sari-Sari shopkeeper), `Kuya Ben` (Carinderia cook).
- **Working Interactions & Economy:**
  - Reusable `DoorPortal` + `pending_spawn_tag` (`Marker3D` spawn points) cleanly transitions between street and all 3 interiors without duplicate players or lost state.
  - Real offline `₱` PHP currency & inventory persistence in [player_profile_data.gd](file:///Users/emerson/little-corner/scripts/save/player_profile_data.gd) + [shop_catalog_data.gd](file:///Users/emerson/little-corner/scripts/buildings/shop_catalog_data.gd) reading [sari_sari_catalog.json](file:///Users/emerson/little-corner/data/buildings/sari_sari_catalog.json) and [carinderia_menu.json](file:///Users/emerson/little-corner/data/buildings/carinderia_menu.json).
  - Purchase & door SFX using `Kenney UI Audio` (`click1.ogg`) and `Kenney RPG Audio` (`doorOpen_1.ogg`).
- **World Atmosphere ([day_cycle_foundation.gd](file:///Users/emerson/little-corner/scripts/world/day_cycle_foundation.gd)):**
  - Lightweight `TimePreset` system (`MORNING`, `AFTERNOON`, `GOLDEN_HOUR`, `EVENING`) controlling `DirectionalLight3D` and `ProceduralSkyMaterial`.

---

## 3. Navigation, Performance & Testing

### Tests Performed (`42 / 42` Passed)
- **Phase 1 Regression Suite ([test_phase1.gd](file:///Users/emerson/little-corner/tests/test_phase1.gd)):** **`21 passed, 0 failed`** (exit code `0`).
- **Phase 2 Test Suite ([test_phase2.gd](file:///Users/emerson/little-corner/tests/test_phase2.gd)):** **`21 passed, 0 failed`** (exit code `0`):
  - All 9 Phase 2 world, interior, park, and building scenes load cleanly.
  - Player collides with `SariSariStore` wall (`StaticBody3D`).
  - `SariSariWindowCounter` opens `ShopPanel`, deducts `₱15`, and increments inventory (`Bag: 1`).
  - `Ate Maya` navigates along `NavigationRegion3D` via `NavigationAgent3D`; `Mang Jose` interaction opens dialogue.
  - `Spawn_SariSari` marker exists; `DayCycleFoundation` switches presets; interiors have `ExitDoor` portals.

### Performance Observations
- Interiors load on-demand via `change_scene_to_file` (never loaded simultaneously with the neighborhood).
- NPC population kept lean (`3` outdoor + `1` per interior) with `avoidance_enabled = false` on `NavigationAgent3D`.
- Single shadow-casting `DirectionalLight3D` outdoors; `1` unshadowed `OmniLight3D` per interior.

### Bugs Fixed
- Refreshed `.godot/global_script_class_cache.cfg` via `--import --quit` after adding new `class_name` scripts (`ShopCatalogData`, `ShopCounterInteractable`, `BuildingIdentity`, `NPCController`, `DayCycleFoundation`) so headless test runners resolve all global types cleanly.

---

## 4. Remaining Limitations & Phase 3 Recommendations
- **Limitations:**
  - Characters still use the `Universal Base Characters` prototype rig (awaiting civilian outfits).
  - `NavigationRegion3D` uses a clean neighborhood-wide walkable polygon; per-building obstacle baking should be refined in the Godot Editor NavigationMesh baker when adding more props.
  - Two-story neighbor house is exterior-only in Phase 2.
- **Phase 3 Recommendations:**
  1. Integrate civilian Filipino character clothing & outfits (`Top`, `Bottom`, `Footwear`).
  2. Expand inventory UI (bag screen, consuming food/drinks to restore energy) and daily NPC schedules driven by `GameTime`.
  3. Add part-time neighborhood jobs (e.g., Sari-Sari restocking, Carinderia serving) and home decoration placement in Kuya's House.
