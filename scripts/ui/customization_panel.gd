class_name CustomizationPanel
extends PanelContainer
## Character customization UI panel using only assets verified in Phase 0.

signal profile_updated(profile: PlayerProfileData)
signal closed

const HAIR_COLORS: Array[Color] = [
	Color("#241C18"), # Natural Black
	Color("#4A3222"), # Dark Brown
	Color("#7A4E2D"), # Chestnut
	Color("#B88948"), # Warm Honey
	Color("#8A2E2E"), # Auburn
]

var _profile: PlayerProfileData
var _hairstyles: Array[String] = []
var _hair_idx: int = 0
var _hair_color_idx: int = 0

@onready var name_edit: LineEdit = $VBox/NameRow/NameEdit
@onready var body_button: Button = $VBox/BodyRow/BodyButton
@onready var skin_button: Button = $VBox/SkinRow/SkinButton
@onready var hair_button: Button = $VBox/HairRow/HairButton
@onready var hair_color_button: Button = $VBox/HairColorRow/HairColorButton
@onready var close_button: Button = $VBox/CloseButton


func _ready() -> void:
	add_theme_stylebox_override("panel", UITokens.make_panel_style(UITokens.COLOR_BG_CREAM, UITokens.COLOR_BORDER_WOOD, UITokens.RADIUS_LG))
	_hairstyles = CharacterVisual.get_available_hairstyles()

	name_edit.text_changed.connect(_on_name_changed)
	body_button.pressed.connect(_on_cycle_body)
	skin_button.pressed.connect(_on_cycle_skin)
	hair_button.pressed.connect(_on_cycle_hair)
	hair_color_button.pressed.connect(_on_cycle_hair_color)
	close_button.pressed.connect(func() -> void:
		visible = false
		closed.emit()
	)


func set_profile(profile: PlayerProfileData) -> void:
	_profile = profile
	if _profile == null:
		return
	name_edit.text = _profile.player_name
	_hair_idx = maxi(0, _hairstyles.find(_profile.hairstyle_id))
	_refresh_labels()


func _on_name_changed(new_text: String) -> void:
	if _profile == null:
		return
	_profile.player_name = new_text.strip_edges() if not new_text.strip_edges().is_empty() else "Juan"
	profile_updated.emit(_profile)


func _on_cycle_body() -> void:
	if _profile == null:
		return
	_profile.body_type = "female" if _profile.body_type == "male" else "male"
	_refresh_labels()
	profile_updated.emit(_profile)


func _on_cycle_skin() -> void:
	if _profile == null:
		return
	_profile.skin_tone_id = "dark" if _profile.skin_tone_id == "light" else "light"
	_refresh_labels()
	profile_updated.emit(_profile)


func _on_cycle_hair() -> void:
	if _profile == null or _hairstyles.is_empty():
		return
	_hair_idx = (_hair_idx + 1) % _hairstyles.size()
	_profile.hairstyle_id = _hairstyles[_hair_idx]
	_refresh_labels()
	profile_updated.emit(_profile)


func _on_cycle_hair_color() -> void:
	if _profile == null:
		return
	_hair_color_idx = (_hair_color_idx + 1) % HAIR_COLORS.size()
	_profile.hair_color = HAIR_COLORS[_hair_color_idx]
	_refresh_labels()
	profile_updated.emit(_profile)


func _refresh_labels() -> void:
	if _profile == null:
		return
	body_button.text = _profile.body_type.capitalize()
	skin_button.text = _profile.skin_tone_id.capitalize()
	hair_button.text = _profile.hairstyle_id.replace("_", " ").capitalize()
	hair_color_button.text = "Color #%d" % (_hair_color_idx + 1)
