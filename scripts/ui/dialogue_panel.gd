class_name DialoguePanel
extends PanelContainer
## Mobile-friendly Taglish dialogue & relationship interaction panel.

signal gift_given(npc_id: String, item_name: String, new_points: int)
signal closed

var _npc: NPCController
var _profile: PlayerProfileData
var _dialogue: Dictionary = {}

@onready var header_label: Label = $VBox/HeaderLabel
@onready var relation_label: Label = $VBox/RelationLabel
@onready var body_label: Label = $VBox/BodyLabel
@onready var ask_work_btn: Button = $VBox/Choices/AskWorkButton
@onready var ask_news_btn: Button = $VBox/Choices/AskNewsButton
@onready var gift_btn: Button = $VBox/Choices/GiftButton
@onready var close_btn: Button = $VBox/Choices/CloseButton


func _ready() -> void:
	visible = false
	add_theme_stylebox_override("panel", UITokens.make_panel_style(UITokens.COLOR_BG_CREAM, UITokens.COLOR_PRIMARY_MANGO, UITokens.RADIUS_LG))
	header_label.add_theme_color_override("font_color", UITokens.COLOR_TEXT_DARK)
	relation_label.add_theme_color_override("font_color", UITokens.COLOR_SECONDARY_TEAL)
	body_label.add_theme_color_override("font_color", UITokens.COLOR_TEXT_DARK)

	ask_work_btn.pressed.connect(func() -> void:
		body_label.text = str(_dialogue.get("ask_work", ""))
	)
	ask_news_btn.pressed.connect(func() -> void:
		body_label.text = str(_dialogue.get("ask_news", ""))
	)
	gift_btn.pressed.connect(_on_gift_pressed)
	close_btn.pressed.connect(func() -> void:
		visible = false
		closed.emit()
	)


func open_for_npc(npc: NPCController, profile: PlayerProfileData) -> void:
	_npc = npc
	_profile = profile
	_dialogue = DialogueRepository.get_dialogue(npc.npc_id)

	var gt := get_node_or_null("/root/GameTime")
	var cur_day: int = gt.day if gt != null else 1
	var gained := NPCRelationshipManager.record_talk(_profile, npc.npc_id, cur_day)
	var pts := NPCRelationshipManager.get_points(_profile, npc.npc_id)
	var tier := NPCRelationshipManager.get_tier_label(pts)

	header_label.text = "%s • %s (%s)" % [npc.npc_name, npc.npc_role, npc.get_activity_label()]
	relation_label.text = "%s (%d/100)%s" % [tier, pts, "  [+5]" if gained > 0 else ""]

	if pts >= NPCRelationshipManager.TIER_FRIEND:
		body_label.text = str(_dialogue.get("greeting_friend", "Kumusta!"))
	else:
		body_label.text = str(_dialogue.get("greeting_stranger", "Magandang araw!"))

	_refresh_gift_button()
	visible = true


func _refresh_gift_button() -> void:
	if _profile == null or _npc == null:
		gift_btn.visible = false
		return
	var gt := get_node_or_null("/root/GameTime")
	var cur_day: int = gt.day if gt != null else 1
	var can_gift := NPCRelationshipManager.can_gift_today(_profile, _npc.npc_id, cur_day)
	var has_items := _profile.get_inventory_count() > 0
	gift_btn.visible = can_gift and has_items
	if gift_btn.visible:
		gift_btn.text = "Give Gift (1x Bag Item)"


func _on_gift_pressed() -> void:
	if _profile == null or _npc == null:
		return
	var item := _profile.consume_first_inventory_item()
	if item.is_empty():
		gift_btn.visible = false
		return
	var gt := get_node_or_null("/root/GameTime")
	var cur_day: int = gt.day if gt != null else 1
	var gained := NPCRelationshipManager.record_gift(_profile, _npc.npc_id, cur_day)
	var pts := NPCRelationshipManager.get_points(_profile, _npc.npc_id)
	var tier := NPCRelationshipManager.get_tier_label(pts)
	relation_label.text = "%s (%d/100)  [+%d]" % [tier, pts, gained]
	body_label.text = str(_dialogue.get("gift_thanks", "Salamat!"))
	gift_btn.visible = false
	gift_given.emit(_npc.npc_id, str(item.get("name", "Gift")), pts)
