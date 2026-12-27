class_name TouchJoystick
extends Control
## Multi-touch safe virtual thumbstick for Android mobile movement.
## Also supports mouse click-drag for desktop editor testing.

signal direction_changed(direction: Vector2)

@export var max_radius: float = 56.0
@export var deadzone: float = 0.15

var output: Vector2 = Vector2.ZERO
var _touch_index: int = -1
var _mouse_dragging: bool = false
var _center: Vector2 = Vector2.ZERO
var _knob_offset: Vector2 = Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(150.0, 150.0)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed and _touch_index == -1:
			_touch_index = st.index
			_center = size * 0.5
			_update_knob(st.position)
			accept_event()
		elif not st.pressed and st.index == _touch_index:
			_reset()
			accept_event()
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if sd.index == _touch_index:
			_update_knob(sd.position)
			accept_event()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_mouse_dragging = true
				_center = size * 0.5
				_update_knob(mb.position)
				accept_event()
			elif _mouse_dragging:
				_reset()
				accept_event()
	elif event is InputEventMouseMotion and _mouse_dragging:
		_update_knob((event as InputEventMouseMotion).position)
		accept_event()


func _update_knob(local_pos: Vector2) -> void:
	var delta := local_pos - _center
	var dist := delta.length()
	if dist > max_radius:
		delta = delta.normalized() * max_radius
	_knob_offset = delta

	var norm := delta / max_radius
	if norm.length() < deadzone:
		output = Vector2.ZERO
	else:
		output = norm
	direction_changed.emit(output)
	queue_redraw()


func _reset() -> void:
	_touch_index = -1
	_mouse_dragging = false
	_knob_offset = Vector2.ZERO
	output = Vector2.ZERO
	direction_changed.emit(output)
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	# Outer ring
	draw_circle(center, max_radius, Color(1.0, 0.97, 0.93, 0.22))
	draw_arc(center, max_radius, 0.0, TAU, 40, Color(1.0, 0.97, 0.93, 0.65), 2.5, true)
	# Inner thumb knob
	draw_circle(center + _knob_offset, 24.0, Color("#F4A236"))
	draw_arc(center + _knob_offset, 24.0, 0.0, TAU, 32, Color("#FFF8ED"), 2.0, true)
