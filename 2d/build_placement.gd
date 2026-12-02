extends Node2D

const Actions = preload("res://2d/action_system.gd")

var hero_ref: Node2D
var active_type: String = ""
var assigned_worker: Dictionary = {}
var ignore_frame: int = 0

const BUILD_NAMES = {
	"fence": "Забор (1 Дерево)",
	"camp": "Костёр (2 Дерева, 1 Золото)",
	"tower": "Вышка (3 Дерева, 2 Золота)",
	"forge": "Кузница (4 Д, 4 Камня, 2 Золота)"
}

func is_placing() -> bool:
	return active_type != ""

func start_placing(b_type: String, worker: Dictionary, hero: Node2D):
	active_type = b_type
	assigned_worker = worker
	hero_ref = hero
	ignore_frame = Engine.get_process_frames()
	z_index = 25
	visible = true
	queue_redraw()

func cancel():
	active_type = ""
	assigned_worker = {}
	visible = false

func _process(_delta: float):
	if active_type != "":
		queue_redraw()

func _unhandled_input(event: InputEvent):
	if active_type == "" or not hero_ref:
		return
	if Engine.get_process_frames() == ignore_frame:
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			var pos = hero_ref.get_global_mouse_position()
			if Actions.try_build(active_type, pos, hero_ref, hero_ref.base_mgr):
				if not assigned_worker.is_empty():
					assigned_worker["manual_order"] = false
					assigned_worker["think_timer"] = 0.0
			cancel()
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			cancel()
			get_viewport().set_input_as_handled()

func _draw():
	if active_type == "" or not hero_ref:
		return
	var p = hero_ref.get_global_mouse_position()
	var font = ThemeDB.fallback_font
	draw_circle(p, 26.0, Color(0.2, 1.0, 0.3, 0.25))
	draw_arc(p, 26.0, 0.0, TAU, 24, Color.LIME_GREEN, 2.5)
	draw_string(font, p + Vector2(-110, -34), "ЛКМ: Построить %s | ПКМ: Отмена" % BUILD_NAMES.get(active_type, ""), HORIZONTAL_ALIGNMENT_CENTER, 220, 12, Color.LIME_GREEN)
