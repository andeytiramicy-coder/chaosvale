extends Control

var max_radius = 65.0
var touch_index = -1
var stick_pos = Vector2.ZERO
var output = Vector2.ZERO
var is_active = false

func _ready():
	var s = get_viewport_rect().size
	global_position = Vector2(115, s.y - 115)
	queue_redraw()

func _input(event):
	if not visible:
		return
	var screen_size = get_viewport_rect().size
	if event is InputEventScreenTouch:
		if event.pressed and touch_index == -1 and event.position.x < screen_size.x * 0.45:
			touch_index = event.index
			global_position = event.position
			stick_pos = Vector2.ZERO
			output = Vector2.ZERO
			is_active = true
			queue_redraw()
			get_viewport().set_input_as_handled()
		elif not event.pressed and event.index == touch_index:
			touch_index = -1
			is_active = false
			stick_pos = Vector2.ZERO
			output = Vector2.ZERO
			global_position = Vector2(115, screen_size.y - 115)
			queue_redraw()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index == touch_index:
		var delta_pos = event.position - global_position
		stick_pos = delta_pos.limit_length(max_radius)
		output = stick_pos / max_radius
		queue_redraw()
		get_viewport().set_input_as_handled()

func _draw():
	draw_circle(Vector2.ZERO, max_radius, Color(1, 1, 1, 0.25 if is_active else 0.15))
	draw_arc(Vector2.ZERO, max_radius, 0.0, TAU, 32, Color(1, 1, 1, 0.5), 2.0)
	draw_circle(stick_pos, 28.0, Color(1, 1, 1, 0.85 if is_active else 0.5))
