extends Node2D

const DB = preload("res://2d/entity_db.gd")
const Brain = preload("res://2d/worker_brain.gd")
const Painter = preload("res://2d/model_painter.gd")

const WORKER_NAMES = ["Бруно", "Ганс", "Олаф", "Томас", "Эрик", "Карл", "Генрих", "Мартин"]

var units = []
var hero_ref: Node2D
var world_ref: Node2D
var enemy_mgr: Node2D

func spawn_worker(pos: Vector2):
	var base = DB.UNITS["worker"]
	units.append({
		"name": WORKER_NAMES[randi() % WORKER_NAMES.size()],
		"level": 1,
		"hp": base["hp"],
		"max_hp": base["hp"],
		"damage": 14.0,
		"speed": base["speed"],
		"bag": {"wood": 0, "stone": 0, "gold": 0},
		"bag_cap": 10,
		"pos": pos,
		"facing": 1.0,
		"anim": randf() * 10.0,
		"cd": 0.0,
		"swing": 0.0,
		"target_pos": Vector2.INF,
		"mode": "follow",
		"manual_order": false,
		"think_timer": 0.0,
		"stuck_timer": 0.0,
		"avoid_sign": 1.0
	})

func give_manual_order(u: Dictionary, order_type: String, target_pos: Vector2):
	if not (u in units):
		return
	u["manual_order"] = true
	u["target_pos"] = target_pos
	if order_type == "attack": u["mode"] = "manual_attack"
	elif order_type == "harvest": u["mode"] = "harvest"
	else: u["mode"] = "hold_pos"

func upgrade_worker(u: Dictionary) -> bool:
	var cost = u["level"] * 4
	if hero_ref and hero_ref.resources["gold"] >= cost:
		hero_ref.collect_resource("gold", -cost)
		u["level"] += 1
		u["max_hp"] += 20.0
		u["hp"] = u["max_hp"]
		u["damage"] += 4.0
		u["speed"] += 10.0
		u["bag_cap"] += 4
		return true
	return false

func _process(delta: float):
	if not hero_ref or not world_ref or units.is_empty():
		return
	for i in range(units.size()):
		Brain.step_unit(units[i], i, units, hero_ref, world_ref, enemy_mgr, delta)
	queue_redraw()

func _draw():
	for u in units:
		var p = u["pos"]
		var bob = abs(sin(u["anim"])) * 2.8
		var step = sin(u["anim"]) * 5.0
		var lvl = u["level"]
		var bag_count = Brain.get_bag_count(u)
		var f = u["facing"]
		
		# 1. Тень
		draw_set_transform(p + Vector2(4, 4), 0.0, Vector2(1.0, 0.48))
		draw_circle(Vector2.ZERO, 14.0, Color(0, 0, 0, 0.32))
		draw_set_transform(p + Vector2(0, -bob), 0.0, Vector2(f, 1.0))
		
		# 2. Рюкзак с ресурсами за спиной
		if bag_count > 0:
			draw_circle(Vector2(-9, -15), 7.5, Color(0.08, 0.07, 0.09))
			draw_circle(Vector2(-9, -15), 6.2, Color(0.65, 0.42, 0.18))
			draw_line(Vector2(-12, -18), Vector2(-6, -12), Color.GOLD, 1.5)
			
		# 3. Сапоги и штаны инженера
		Painter.draw_boot_leg(self, Vector2(-3, -8), Vector2(-4 - step, -2), Color(0.32, 0.18, 0.09))
		Painter.draw_boot_leg(self, Vector2(3, -8), Vector2(4 + step, -2), Color(0.38, 0.22, 0.11))
		
		# 4. Туника и кожаный фартук мастера с поясом
		var tunic = Color(0.18, 0.50, 0.26) if lvl >= 2 else Color(0.22, 0.44, 0.58)
		Painter.draw_armor_torso(self, 8.5, 7.0, -22.0, -8.0, tunic, Color(0.36, 0.20, 0.08))
		draw_rect(Rect2(-4.5, -19, 9, 11), Color(0.55, 0.34, 0.15))
		draw_rect(Rect2(-1.5, -10.5, 3, 3.5), Color.GOLD)
		
		# 5. Голова и укреплённая каска строителя
		draw_circle(Vector2(0, -28), 7.5, Color(0.08, 0.07, 0.09))
		draw_circle(Vector2(0, -28), 6.3, Color.PEACH_PUFF)
		draw_circle(Vector2(3, -29), 1.3, Color(0.1, 0.1, 0.15))
		var helm_col = Color.GOLD if lvl >= 3 else Color(0.85, 0.62, 0.16)
		draw_arc(Vector2(0, -30), 6.6, PI, TAU, 14, Color(0.08, 0.07, 0.09), 5.0)
		draw_arc(Vector2(0, -30), 6.2, PI, TAU, 14, helm_col, 3.5)
		draw_rect(Rect2(-6, -31, 14, 2.5), helm_col.darkened(0.15))
		
		# 6. Инструмент (топор / молот с обводкой)
		var tool_rot = 0.9 if u["swing"] > 0.0 else -0.25
		draw_set_transform(p + Vector2(6 * f, -15 - bob), tool_rot * f, Vector2(f, 1.0))
		draw_line(Vector2(-2, 0), Vector2(15, 0), Color(0.08, 0.07, 0.09), 4.5)
		draw_line(Vector2(-2, 0), Vector2(15, 0), Color.BURLYWOOD, 2.8)
		draw_rect(Rect2(11, -5.5, 6, 11), Color(0.08, 0.07, 0.09))
		draw_rect(Rect2(12, -4.5, 4, 9), Color.GOLD if lvl >= 3 else Color.LIGHT_STEEL_BLUE)
		
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
