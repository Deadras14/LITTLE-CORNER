# Animation Compatibility Matrix — Little Corner

**Source Inspected:** `res://assets/animations/universal_library/UAL1_Standard.glb` (in-place) and `UAL1_Standard_RM.glb` (root motion).  
**Total Clips Found:** 43 animations on a 65-bone humanoid skeleton (`100%` bone match with `Universal Base Characters`).

---

## 1. Life-Sim Action Coverage Matrix

| Required Action | Status | Available Clip(s) in `UAL1_Standard.glb` | Notes |
|---|---|---|---|
| **Idle** | **Available** | `Idle_Loop` | Primary standing idle |
| **Walking** | **Available** | `Walk_Loop`, `Walk_Formal_Loop` | `Walk_Loop` for casual; `Walk_Formal_Loop` for work/NPCs |
| **Running / Sprinting** | **Available** | `Jog_Fwd_Loop`, `Sprint_Loop` | Use `Jog_Fwd_Loop` for default run, `Sprint_Loop` for dash |
| **Jumping** | **Available** | `Jump_Start`, `Jump_Loop`, `Jump_Land` | Full 3-phase jump |
| **Turning** | **Missing (Dedicated)** | *(None)* | Handle via smooth `CharacterBody3D` yaw interpolation + `Walk_Loop` / `Idle_Loop` |
| **Sitting** | **Available** | `Sitting_Enter`, `Sitting_Idle_Loop`, `Sitting_Talking_Loop`, `Sitting_Exit` | Complete bench/chair/dining cycle |
| **Standing (from sit)** | **Available** | `Sitting_Exit` | Transitions back to `Idle_Loop` |
| **Interacting** | **Available** | `Interact`, `Fixing_Kneeling` | `Interact` for doors/counters/NPCs; `Fixing_Kneeling` for gardening/repairs |
| **Picking Up Objects** | **Available** | `PickUp_Table` | Good for counter/shelf pickups; ground pickup can blend `Crouch_Idle_Loop` + `PickUp_Table` |
| **Carrying Objects** | **Missing (Dedicated)** | *(Partial: `Idle_Torch_Loop`, `Push_Loop`)* | Missing two-handed box/grocery carry loop — **needs custom upper-body pose or Phase 2 clip** |
| **Talking** | **Available** | `Idle_Talking_Loop`, `Sitting_Talking_Loop` | Standing & seated conversation |
| **Working** | **Partial** | `Fixing_Kneeling`, `Interact`, `Driving_Loop` | Covers repairs, counter service, driving; **missing cooking/sweeping/stocking shelves** |
| **Using Furniture** | **Partial** | `Sitting_Enter`, `Sitting_Idle_Loop`, `Sitting_Exit` | Chairs/benches covered; **missing lying in bed (`Sleep`)** |
| **Bonus Social / Movement** | **Available** | `Dance_Loop`, `Crouch_Idle_Loop`, `Crouch_Fwd_Loop`, `Swim_Idle_Loop`, `Swim_Fwd_Loop`, `Roll` | Useful for neighborhood fiesta/dancing, crouching, swimming |
| **Out-of-Genre (Unused)** | **Excluded** | `Pistol_*` (6), `Sword_*` (2), `Spell_*` (4), `Punch_*` (2), `Hit_*` (2), `Death01` | Combat/magic clips ignored |

---

## 2. Reusable Godot 4.8 Animation Architecture

- **Use `UAL1_Standard.glb` (In-Place)** for `CharacterBody3D` gameplay so physics velocity and animation never fight each other.
- **Node Hierarchy (`CharacterVisual`):**
  - `Skeleton3D` (retargeted or UAL1-compatible)
  - `AnimationPlayer` (imports `UAL1_Standard.glb` library as `AnimationLibrary`)
  - `AnimationTree` (`AnimNodeStateMachine` root: `Locomotion` BlendSpace1D [`Idle_Loop` -> `Walk_Loop` -> `Jog_Fwd_Loop` -> `Sprint_Loop`], `Jump` sub-state, `Sit` sub-state, `Interact` one-shot, `Talk` state).
- **Important:** Do **not** build complex procedural IK or combat state machines in Phase 0/1. Validate the civilian character rig first before wiring `AnimationTree` states in Phase 1/2.
