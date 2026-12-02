extends Node

var cam: Camera2D
var target_zoom: float = 1.2
var shake_strength: float = 0.0
const MIN_ZOOM: float = 0.55
const MAX_ZOOM: float = 1.85

func setup(camera_node: Camera2D):
	cam = camera_node
	if cam:
		cam.zoom = Vector2(target_zoom, target_zoom)

func add_shake(amount: float):
	shake_strength = max(shake_strength, amount)

func _process(delta: float):
	if cam:
		var z = lerpf(cam.zoom.x, target_zoom, 10.0 * delta)
		cam.zoom = Vector2(z, z)
		if shake_strength > 0.1:
			cam.offset = Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength))
			shake_strength = lerpf(shake_strength, 0.0, 16.0 * delta)
		else:
			cam.offset = Vector2.ZERO

func zoom_in():
	target_zoom = clampf(target_zoom + 0.15, MIN_ZOOM, MAX_ZOOM)

func zoom_out():
	target_zoom = clampf(target_zoom - 0.15, MIN_ZOOM, MAX_ZOOM)

func _unhandled_input(event: InputEvent):
	# Колесико мыши на ПК
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_in()
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_out()
	# Клавиши + и - на клавиатуре
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_EQUAL or event.keycode == KEY_KP_ADD:
			zoom_in()
		elif event.keycode == KEY_MINUS or event.keycode == KEY_KP_SUBTRACT:
			zoom_out()
	# Жест щипка (Pinch) двумя пальцами на телефоне
	elif event is InputEventMagnifyGesture:
		target_zoom = clampf(target_zoom * event.factor, MIN_ZOOM, MAX_ZOOM)
