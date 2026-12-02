extends Node2D

const Painter = preload("res://2d/model_painter.gd")
const Worldview = preload("res://2d/worldview_engine.gd")

var building_data: Dictionary = {}
var hero_ref: Node2D
var exit_world_pos: Vector2 = Vector2.ZERO
var room_center: Vector2 = Vector2.ZERO
var room_half: Vector2 = Vector2(180, 130)
var room_npc: Dictionary = {}

func enter_room(b_data: Dictionary, hero: Node2D):
	building_data = b_data
	hero_ref = hero
	exit_world_pos = hero.global_position
	room_center = b_data["pos"]
	hero.global_position = room_center + Vector2(0, room_half.y - 34.0)
	hero.rts_order_type = ""
	visible = true
	
	var pop = hero.world.population if (hero.world and "population" in hero.world) else null
	var pid = abs(hash(b_data["pos"])) % (pop.POP_SIZE if pop else 1000)
	room_npc = {
		"pop_id": pid,
		"name": pop.get_npc_name(pid) if pop else "Хозяин дома",
		"pos": room_center + Vector2(-45, -25)
	}
	queue_redraw()

func exit_room():
	visible = false
	if hero_ref:
		hero_ref.global_position = exit_world_pos
		hero_ref.rts_order_type = ""
	building_data = {}

func is_point_blocked(world_pos: Vector2) -> bool:
	if not visible: return false
	var rel = world_pos - room_center
	if abs(rel.x) > room_half.x - 16.0 or abs(rel.y) > room_half.y - 16.0:
		return true
	# Стол в центре комнаты
	if Rect2(room_center + Vector2(-36, -14), Vector2(72, 34)).has_point(world_pos):
		return true
	return false

func _unhandled_input(event: InputEvent):
	if not visible: return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		if hero_ref and not room_npc.is_empty() and hero_ref.global_position.distance_to(room_npc["pos"]) < 68.0:
			var pop = hero_ref.world.population
			if pop and hero_ref.ui_mgr:
				hero_ref.ui_mgr.start_dialogue(Worldview.build_conversation(pop, room_npc["pop_id"], hero_ref))
				get_viewport().set_input_as_handled()
				return
		exit_room()
		get_viewport().set_input_as_handled()

func _draw():
	if not visible: return
	var font = ThemeDB.fallback_font
	var out = Color(0.08, 0.06, 0.05)
	
	# Затемнение внешнего мира вокруг комнаты
	draw_rect(Rect2(room_center - Vector2(1600, 1100), Vector2(3200, 2200)), Color(0.03, 0.04, 0.06, 0.92))
	
	# Каменные стены и деревянный пол
	var outer = Rect2(room_center - room_half - Vector2(12, 12), (room_half + Vector2(12, 12)) * 2.0)
	var inner = Rect2(room_center - room_half, room_half * 2.0)
	draw_rect(outer, Color(0.28, 0.30, 0.36))
	draw_rect(outer, out, false, 3.0)
	draw_rect(inner, Color(0.46, 0.30, 0.16))
	
	for py in range(int(inner.position.y) + 16, int(inner.end.y), 16):
		draw_line(Vector2(inner.position.x, py), Vector2(inner.end.x, py), Color(0.34, 0.20, 0.10), 1.5)
		
	# Камин / очаг у верхней стены
	var fp = room_center + Vector2(65, -room_half.y + 10)
	draw_rect(Rect2(fp.x - 24, fp.y - 8, 48, 22), Color(0.32, 0.32, 0.36))
	draw_circle(fp + Vector2(0, 6), 10.0, Color.ORANGE_RED)
	draw_circle(fp + Vector2(0, 6), 5.0, Color.YELLOW)
	
	# Кровать у левой стены и стол с кружками в центре
	draw_rect(Rect2(room_center.x - room_half.x + 14, room_center.y - 55, 34, 56), Color(0.55, 0.16, 0.16))
	draw_rect(Rect2(room_center.x - room_half.x + 16, room_center.y - 53, 30, 14), Color.IVORY)
	draw_rect(Rect2(room_center.x - 32, room_center.y - 10, 64, 28), Color(0.34, 0.19, 0.08))
	draw_circle(room_center + Vector2(-12, 2), 4.0, Color.GOLD)
	
	# Коврик выхода снизу
	var door_p = room_center + Vector2(0, room_half.y - 4)
	draw_rect(Rect2(door_p.x - 28, door_p.y - 10, 56, 14), Color(0.65, 0.22, 0.16))
	draw_string(font, door_p + Vector2(-70, 26), "[E] Выйти на улицу", HORIZONTAL_ALIGNMENT_CENTER, 140, 13, Color.GOLD)
	
	# Хозяин дома внутри
	if not room_npc.is_empty():
		var np = room_npc["pos"]
		Painter.draw_boot_leg(self, np + Vector2(-3, -8), np + Vector2(-3, -2), Color(0.28, 0.18, 0.10))
		Painter.draw_boot_leg(self, np + Vector2(3, -8), np + Vector2(3, -2), Color(0.34, 0.22, 0.12))
		Painter.draw_armor_torso(self, 7.5, 6.0, np.y - 21.0, np.y - 8.0, Color(0.24, 0.45, 0.32), Color.BURLYWOOD)
		draw_circle(np + Vector2(0, -27), 6.5, Color.PEACH_PUFF)
		draw_string(font, np + Vector2(-75, -40), "%s [E]" % room_npc["name"], HORIZONTAL_ALIGNMENT_CENTER, 150, 12, Color.CYAN)
