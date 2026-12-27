class_name PauseMenu
extends CanvasLayer
## Pause, Settings (Graphics/Camera/Audio), Save/Load, and Customization menu.

signal resume_requested
signal save_requested
signal load_requested
signal settings_changed(profile: PlayerProfileData)

var _profile: PlayerProfileData

@onready var main_panel: PanelContainer = $CenterContainer/MainPanel
@onready var settings_panel: PanelContainer = $CenterContainer/SettingsPanel
@onready var custom_panel: CustomizationPanel = $CenterContainer/CustomizationPanel

@onready var resume_btn: Button = $CenterContainer/MainPanel/VBox/ResumeButton
@onready var customize_btn: Button = $CenterContainer/MainPanel/VBox/CustomizeButton
@onready var settings_btn: Button = $CenterContainer/MainPanel/VBox/SettingsButton
@onready var save_btn: Button = $CenterContainer/MainPanel/VBox/SaveButton
@onready var load_btn: Button = $CenterContainer/MainPanel/VBox/LoadButton

@onready var quality_btn: Button = $CenterContainer/SettingsPanel/VBox/QualityRow/QualityButton
@onready var sens_slider: HSlider = $CenterContainer/SettingsPanel/VBox/SensRow/SensSlider
@onready var dist_slider: HSlider = $CenterContainer/SettingsPanel/VBox/DistRow/DistSlider
@onready var vol_slider: HSlider = $CenterContainer/SettingsPanel/VBox/VolRow/VolSlider
@onready var settings_back_btn: Button = $CenterContainer/SettingsPanel/VBox/BackButton


func _ready() -> void:
	visible = false
	main_panel.add_theme_stylebox_override("panel", UITokens.make_panel_style(UITokens.COLOR_BG_CREAM, UITokens.COLOR_BORDER_WOOD, UITokens.RADIUS_LG))
	settings_panel.add_theme_stylebox_override("panel", UITokens.make_panel_style(UITokens.COLOR_BG_CREAM, UITokens.COLOR_BORDER_WOOD, UITokens.RADIUS_LG))

	resume_btn.pressed.connect(func() -> void:
		close_menu()
		resume_requested.emit()
	)
	customize_btn.pressed.connect(func() -> void:
		main_panel.visible = false
		custom_panel.visible = true
	)
	settings_btn.pressed.connect(func() -> void:
		main_panel.visible = false
		settings_panel.visible = true
	)
	save_btn.pressed.connect(func() -> void: save_requested.emit())
	load_btn.pressed.connect(func() -> void: load_requested.emit())

	custom_panel.closed.connect(func() -> void: main_panel.visible = true)
	custom_panel.profile_updated.connect(func(p: PlayerProfileData) -> void: settings_changed.emit(p))

	settings_back_btn.pressed.connect(func() -> void:
		settings_panel.visible = false
		main_panel.visible = true
	)
	quality_btn.pressed.connect(_on_cycle_quality)
	sens_slider.value_changed.connect(_on_sens_changed)
	dist_slider.value_changed.connect(_on_dist_changed)
	vol_slider.value_changed.connect(_on_vol_changed)


func open_menu(profile: PlayerProfileData) -> void:
	_profile = profile
	if _profile != null:
		custom_panel.set_profile(_profile)
		sens_slider.set_value_no_signal(_profile.camera_sensitivity)
		dist_slider.set_value_no_signal(_profile.camera_distance)
		vol_slider.set_value_no_signal(_profile.master_volume)
		_refresh_quality_label()
	main_panel.visible = true
	settings_panel.visible = false
	custom_panel.visible = false
	visible = true


func close_menu() -> void:
	visible = false


func _on_cycle_quality() -> void:
	if _profile == null:
		return
	_profile.graphics_quality = (_profile.graphics_quality + 1) % 3
	_refresh_quality_label()
	settings_changed.emit(_profile)


func _on_sens_changed(val: float) -> void:
	if _profile != null:
		_profile.camera_sensitivity = val
		settings_changed.emit(_profile)


func _on_dist_changed(val: float) -> void:
	if _profile != null:
		_profile.camera_distance = val
		settings_changed.emit(_profile)


func _on_vol_changed(val: float) -> void:
	if _profile != null:
		_profile.master_volume = val
		settings_changed.emit(_profile)


func _refresh_quality_label() -> void:
	var labels := ["Low", "Medium", "High"]
	quality_btn.text = labels[clampi(_profile.graphics_quality, 0, 2)]
