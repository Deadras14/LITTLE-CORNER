class_name UITokens
extends RefCounted
## Reusable UI design tokens and StyleBox helpers for Little Corner.
## Aligned with docs/UI_UX_DESIGN_STANDARDS.md for cozy mobile-first readability.

const COLOR_BG_CREAM := Color("#FFF8ED")
const COLOR_BG_WARM_SAND := Color("#F5E6CE")
const COLOR_PRIMARY_MANGO := Color("#F4A236")
const COLOR_SECONDARY_TEAL := Color("#2E9E8F")
const COLOR_ACCENT_CORAL := Color("#E76F51")
const COLOR_TEXT_DARK := Color("#2D241E")
const COLOR_TEXT_MUTED := Color("#736357")
const COLOR_BORDER_WOOD := Color("#D8C3A5")

const RADIUS_SM := 8
const RADIUS_MD := 14
const RADIUS_LG := 22

const SPACING_XS := 6
const SPACING_SM := 12
const SPACING_MD := 18
const SPACING_LG := 24

const MIN_TOUCH_TARGET := Vector2(56.0, 56.0)

const FONT_SIZE_TITLE_XL := 36
const FONT_SIZE_HEADING_LG := 26
const FONT_SIZE_BODY_MD := 18
const FONT_SIZE_CAPTION_SM := 14


static func make_panel_style(
	bg_color: Color = COLOR_BG_CREAM,
	border_color: Color = COLOR_BORDER_WOOD,
	radius: int = RADIUS_MD,
	border_width: int = 2
) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.content_margin_left = SPACING_MD
	style.content_margin_right = SPACING_MD
	style.content_margin_top = SPACING_SM
	style.content_margin_bottom = SPACING_SM
	return style
