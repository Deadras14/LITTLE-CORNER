class_name InteractionDetector
extends Area3D
## Detects nearby InteractableComponent nodes and selects the best active target.

signal active_interactable_changed(interactable: InteractableComponent)

var _nearby: Array[InteractableComponent] = []
var _active: InteractableComponent = null


func _ready() -> void:
	collision_layer = 0
	collision_mask = 8
	monitoring = true
	monitorable = false
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)


func _physics_process(_delta: float) -> void:
	if _nearby.size() > 1:
		_refresh_active()


func get_active_interactable() -> InteractableComponent:
	return _active


func trigger_interact(player: Node3D) -> InteractableComponent:
	if _active == null or not _active.is_enabled:
		return null
	_active.interact(player)
	return _active


func _on_area_entered(area: Area3D) -> void:
	if area is InteractableComponent:
		var comp := area as InteractableComponent
		if not _nearby.has(comp):
			_nearby.append(comp)
			_refresh_active()


func _on_area_exited(area: Area3D) -> void:
	if area is InteractableComponent:
		var comp := area as InteractableComponent
		if _nearby.has(comp):
			_nearby.erase(comp)
			_refresh_active()


func _refresh_active() -> void:
	var best: InteractableComponent = null
	var best_score := -INF
	var origin := global_position

	for comp in _nearby:
		if not is_instance_valid(comp) or not comp.is_enabled:
			continue
		var dist := origin.distance_to(comp.global_position)
		var score := float(comp.interaction_priority) * 100.0 - dist
		if score > best_score:
			best_score = score
			best = comp

	if best != _active:
		if is_instance_valid(_active):
			_active.set_focused(get_parent() as Node3D, false)
		_active = best
		if is_instance_valid(_active):
			_active.set_focused(get_parent() as Node3D, true)
		active_interactable_changed.emit(_active)
