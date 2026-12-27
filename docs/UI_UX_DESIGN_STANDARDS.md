# UI/UX Design Standards — Little Corner

## 1. Visual & Interaction Philosophy
- **Tone:** Warm, cozy, approachable, commercial-grade (inspired by *Animal Crossing*, *Stardew Valley*, and sunny Filipino neighborhood warmth).
- **Layout:** Clean hierarchy, generous breathing room, rounded corners (`12–24 px`), subtle warm drop shadows, zero debug-style raw gray boxes.
- **Fonts:** Primary UI font from `res://assets/fonts/kenney_ui/` (`Kenney Future.ttf` / `Kenney Future Narrow.ttf` for headers/badges, or a clean rounded sans-serif readable at 16–20 sp for body/dialogue).

---

## 2. Color Tokens (Cozy Tropical Palette)
Defined in `res://scripts/ui/ui_tokens.gd`:

| Token | Hex | Usage |
|---|---|---|
| `COLOR_BG_CREAM` | `#FFF8ED` | Primary card/panel background |
| `COLOR_BG_WARM_SAND` | `#F5E6CE` | Secondary container / inventory slots |
| `COLOR_PRIMARY_MANGO` | `#F4A236` | Primary CTA buttons, highlights, active tabs |
| `COLOR_SECONDARY_TEAL` | `#2E9E8F` | Confirmations, shop/business accents |
| `COLOR_ACCENT_CORAL` | `#E76F51` | Alerts, close/cancel, energy/warnings |
| `COLOR_TEXT_DARK` | `#2D241E` | Primary body text (high contrast on cream) |
| `COLOR_TEXT_MUTED` | `#736357` | Subtitles, secondary labels |
| `COLOR_BORDER_WOOD` | `#D8C3A5` | Panel borders & dividers |

---

## 3. Mobile / Android Ergonomics & Safe Areas
- **Reference Resolution:** `1280 x 720` (landscape) with `canvas_items` stretch mode & `expand` aspect (`project.godot` already configured).
- **Minimum Touch Target:** `48 x 48 dp` (`>= 56 px` at 720p base) for all buttons, inventory slots, and interaction prompts.
- **Safe Areas:** All HUD edges (`MarginContainer`) must respect `DisplayServer.get_display_safe_area()` to avoid camera cutouts, rounded corners, and Android navigation gestures.
- **Virtual Controls (Mobile):**
  - Left thumb: Floating/dynamic virtual joystick (`140 px` outer ring, `56 px` thumb).
  - Right thumb: Context-sensitive **Interact** button (`84 px` diameter) + **Jump / Sprint** secondary buttons (`60 px`), keeping `>= 16 px` spacing.
- **Typography Scale:**
  - `TITLE_XL`: `36 px` | `HEADING_LG`: `26 px` | `BODY_MD`: `18 px` | `CAPTION_SM`: `14 px` (never below `14 px` on mobile).

---

## 4. Screen Standards (To Be Built Alongside Phase 1–4 Systems)
- **Main Menu:** Live 3D neighborhood backdrop, Resume/Continue, New Game, Settings, Credits.
- **Pause Menu:** Centered modal card (`max_width = 480 px`), Resume, Settings, Save & Quit.
- **Settings:** Tabs for Graphics (Low/Med/High), Audio (Master/BGM/SFX), Controls (Touch/Gamepad).
- **HUD:** Minimal top-left (Time of day, Peso `₱` balance, Energy), top-right (Bag, Map, Phone/Quest, Pause), bottom-center (Interaction prompt pill).
- **Dialogue / Shop / Inventory / Map / Customization:** Consistent `COLOR_BG_CREAM` rounded cards, 2-column split on landscape mobile (grid on left, item/preview details on right).
