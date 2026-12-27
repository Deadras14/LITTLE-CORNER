# Technical Architecture — Little Corner

**Engine:** Godot 4.8.stable (Mobile Renderer, Jolt Physics)  
**Language:** Typed GDScript (`@warning_ignore` avoided; explicit types on vars, params, returns)  
**Mode:** Offline-First (100% local save/load via `user://`, zero mandatory network or cloud dependencies)

---

## 1. Directory Structure
```text
res://
├── assets/               # Imported runtime assets (archives in _archives/ ignored)
├── scenes/
│   ├── player/           # PlayerController, camera rig, visual rig
│   ├── npc/              # NPC base scene, schedule/routine nodes
│   ├── world/            # Neighborhood blocks, lighting, test scenes
│   ├── buildings/        # Exterior building prefabs (Sari-sari, Houses, Eatery)
│   ├── interiors/        # Interior scenes & teleport/door portals
│   └── ui/               # Reusable UI components & screens
├── scripts/
│   ├── core/             # GameState, TimeManager, SaveSystem, AudioManager
│   ├── player/           # Movement, camera, input adapter (touch/keyboard)
│   ├── npc/              # Routine state machine, dialogue triggers
│   ├── world/            # Chunk/zone streaming, day/night lighting
│   ├── interaction/      # Interactable interface / Area3D detector
│   ├── inventory/        # ItemData Resource, InventoryContainer
│   ├── economy/          # ShopData, SariSariStore, Currency (PHP ₱)
│   └── ui/               # UI tokens, HUD, menus, virtual joystick
├── resources/            # .tres Themes, ItemData, GraphicsPresets
├── data/                 # JSON/Resource definitions (items, dialogues, schedules)
├── shaders/              # Lightweight mobile-safe shaders (foliage sway, water)
└── tests/                # Validation & unit test scripts
```

---

## 2. Engineering Rules
1. **Minimize Autoloads:** Limit autoloads to essential singletons (`EventBus` or `GameServices`, `SaveManager`, `AudioManager`). Prefer dependency injection and `Resource` configs over global state.
2. **Composition Over Inheritance:** Use child component nodes (e.g., `InteractableComponent`, `InventoryComponent`, `ScheduleComponent`) rather than giant monolithic scripts.
3. **Signals Down/Up:** Components emit signals (`interacted`, `inventory_changed`, `time_tick`); UI listens reactively instead of polling in `_process()`.
4. **Data-Driven Content:** Define items, shops, NPC routines, and graphics presets as custom `Resource` scripts (`class_name ItemData extends Resource`) or `.json` in `res://data/`.
5. **No Per-Frame Waste:** Avoid `_process()`/`_physics_process()` on static props, UI cards, or inactive NPCs; use `Timer` or `VisibleOnScreenNotifier3D` to pause offscreen logic.

---

## 3. Phase 1 Implementation Plan (Foundation Gameplay)
1. **Core Services:** `GameTime` (minute/hour/day cycle), `GraphicsSettings` (Low/Med/High applier), `AudioBus` setup (`Master`, `BGM`, `SFX`, `UI`).
2. **Player Prototype:** `CharacterBody3D` + third-person spring-arm camera + `VirtualJoystick` (Android touch) & WASD/Gamepad support, using `UAL1_Standard.glb` in-place animations on temporary rig.
3. **Interaction System:** `RayCast3D` / `Area3D` `InteractableComponent` with mobile-friendly prompt pill.
4. **First Neighborhood Blockout:** Small playable Filipino street corner (`1` player house exterior, `1` sari-sari store, road + sidewalk + `Stylized Nature MegaKit` trees) using `Downtown City MegaKit` + `Kenney Roads`.
5. **Interior Transition:** Enter/exit door portal between street and `1` furnished interior (`Kenney Furniture Kit`).
6. **UI Shell:** Main Menu, Pause Menu, Settings (Graphics/Audio), Minimal HUD.
