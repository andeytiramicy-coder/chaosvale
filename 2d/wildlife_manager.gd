extends Node2D

const DB = preload("res://2d/entity_db.gd")

var animals = [] # {"type": String, "pos": Vector2, "hp": float, "max_hp": float, "dir": Vector2, "timer": float, "facing": float, "anim": float, "atk_cd": float, "tamed": bool, "heart_timer": float}
var lassos = []  # {"pos": Vector2, "vel": Vector2, "age": float, "active": bool}

var hero_ref: Node2D
var world_ref: Node2D
var _had_entities: bool = false

func try_spawn_animal(type: String, pos: Vector2):
	if not DB.ANIMALS.has(type):
		return
	var wild_count = 0
	for a in animals:
		if not a.get("tamed", false):
			wild_count += 1
	if wild_count >= 16:
		return
		
	var data = DB.ANIMALS[type]
	animals.append({
		"type": type,
		"pos": pos,
		"hp": data["hp"],
		"max_hp": data["hp"],
		"dir": Vector2.ZERO,
		"timer": randf() * 2.0,
		"facing": 1.0 if randf() > 0.5 else -1.0,
		"anim": randf() * 10.0,
		"atk_cd": 0.0,
		"tamed": false,
		"heart_timer": 0.0
	})

func throw_lasso(from_pos: Vector2, dir: Vector2):
	lassos.append({
		"pos": from_pos,
		"vel": dir.normalized() * 310.0,
		"age": 0.0,
		"active": true
	})

func _process(delta: float):
	if animals.is_empty() and lassos.is_empty():
		if _had_entities:
			_had_entities = false
			queue_redraw()
		return
		
	if not hero_ref or not world_ref:
		return
		
	_had_entities = true
	_update_lassos(delta)
	_update_animals(delta)
	queue_redraw()

func _update_lassos(delta: float):
	for i in range(lassos.size() - 1, -1, -1):
		var l = lassos[i]
		l["age"] += delta
		
		if l["active"]:
			l["pos"] += l["vel"] * delta
			l["vel"] = l["vel"].lerp(Vector2.ZERO, 4.5 * delta)
			
			var caught = false
			for a in animals:
				if a["type"] == "cow" and not a["tamed"] and l["pos"].distance_to(a["pos"]) < 42.0:
					a["tamed"] = true
					a["heart_timer"] = 2.5
					hero_ref.collect_resource("cow", 1)
					caught = true
					break
					
			if caught:
				lassos.remove_at(i)
				continue
				
			if l["age"] >= 0.55:
				l["active"] = false
				l["vel"] = Vector2.ZERO
		else:
			if l["pos"].distance_to(hero_ref.global_position) < 28.0:
				hero_ref.collect_resource("lasso", 1)
				lassos.remove_at(i)
				continue
			if l["pos"].distance_to(hero_ref.global_position) > 800.0:
				lassos.remove_at(i)

func _update_animals(delta: float):
	for i in range(animals.size() - 1, -1, -1):
		var a = animals[i]
		if a["atk_cd"] > 0.0: a["atk_cd"] -= delta
		if a["heart_timer"] > 0.0: a["heart_timer"] -= delta
		
		var dist_hero = a["pos"].distance_to(hero_ref.global_position)
		# Прирученные коровы не исчезают, когда убегаешь далеко
		if not a["tamed"] and dist_hero > 750.0:
			animals.remove_at(i)
			continue
			
		var data = DB.ANIMALS[a["type"]]
		var behavior = data["behavior"]
		var spd = data["speed"]
		
		# 1. СКОТ (КОРОВЫ): дикие пасутся, прирученные ходят за Героем или стоят у костра
		if behavior == "livestock":
			if a["tamed"]:
				_update_tamed_cow(a, spd, delta)
			else:
				_wander(a, 42.0, 8.0, delta)
			continue
			
		# 2. ЗАЯЦ: убегает от угроз
		if behavior == "flee":
			var threat = _find_threat_for_hare(a["pos"])
			if threat != Vector2.INF:
				var away = (a["pos"] - threat).normalized()
				_move_animal(a, away * spd * delta, delta, 16.0)
				continue
				
		# 3. ЛИСА: боится Героя и охотится на зайцев
		elif behavior == "hunt_small":
			if dist_hero < 140.0:
				var away = (a["pos"] - hero_ref.global_position).normalized()
				_move_animal(a, away * spd * delta, delta, 14.0)
				continue
			var hare_idx = _find_nearest_hare(a["pos"], 220.0)
			if hare_idx != -1:
				var h_pos = animals[hare_idx]["pos"]
				var dir = (h_pos - a["pos"]).normalized()
				_move_animal(a, dir * spd * delta, delta, 14.0)
				if a["pos"].distance_to(h_pos) < 20.0 and a["atk_cd"] <= 0.0:
					a["atk_cd"] = 1.0
					animals[hare_idx]["hp"] -= 25.0
					if animals[hare_idx]["hp"] <= 0.0:
						animals.remove_at(hare_idx)
						break
				continue
				
		# 4. ВОЛК: хищник
		elif behavior == "predator":
			if dist_hero < data["aggro_range"]:
				var dir = (hero_ref.global_position - a["pos"]).normalized()
				_move_animal(a, dir * spd * delta, delta, 14.0)
				if dist_hero < 26.0 and a["atk_cd"] <= 0.0 and hero_ref.invuln_timer <= 0.0 and hero_ref.dash_timer <= 0.0:
					a["atk_cd"] = 1.1
					hero_ref.hp -= data["damage"]
					hero_ref.invuln_timer = 0.6
				continue
				
		_wander(a, spd * 0.45, 8.0, delta)

func _update_tamed_cow(c: Dictionary, spd: float, delta: float):
	var home_target = hero_ref.global_position
	var stop_dist = 75.0
	if hero_ref.base_mgr and not hero_ref.base_mgr.campfires.is_empty():
		for camp_pos in hero_ref.base_mgr.campfires:
			if c["pos"].distance_to(camp_pos) < 280.0:
				home_target = camp_pos
				stop_dist = 55.0
				break
				
	if c["pos"].distance_to(home_target) > stop_dist:
		var dir = (home_target - c["pos"]).normalized()
		_move_animal(c, dir * spd * delta, delta, 10.0)

func _wander(a: Dictionary, move_spd: float, anim_spd: float, delta: float):
	a["timer"] -= delta
	if a["timer"] <= 0.0:
		if randf() < 0.42:
			a["dir"] = Vector2.ZERO
			a["timer"] = randf_range(1.2, 2.8)
		else:
			var ang = randf() * TAU
			a["dir"] = Vector2(cos(ang), sin(ang))
			a["timer"] = randf_range(1.0, 2.4)
			
	if a["dir"] != Vector2.ZERO:
		if not _move_animal(a, a["dir"] * move_spd * delta, delta, anim_spd):
			a["dir"] = -a["dir"]

func _find_threat_for_hare(pos: Vector2) -> Vector2:
	if pos.distance_to(hero_ref.global_position) < 150.0:
		return hero_ref.global_position
	for other in animals:
		if other["type"] in ["fox", "wolf"] and pos.distance_to(other["pos"]) < 160.0:
			return other["pos"]
	return Vector2.INF

func _find_nearest_hare(pos: Vector2, max_d: float) -> int:
	var best = -1
	var best_d = max_d
	for i in range(animals.size()):
		if animals[i]["type"] == "hare":
			var d = pos.distance_to(animals[i]["pos"])
			if d < best_d:
				best_d = d
				best = i
	return best

func _move_animal(a: Dictionary, step: Vector2, delta: float, anim_spd: float) -> bool:
	if abs(step.x) > 0.1:
		a["facing"] = 1.0 if step.x >= 0.0 else -1.0
	var next_p = a["pos"] + step
	var min_mult = 0.8 if a["type"] == "cow" else 0.3
	if world_ref.get_terrain_speed_mult(next_p) >= min_mult:
		a["pos"] = next_p
		a["anim"] += delta * anim_spd
		return true
	return false

func _draw():
	# 1. Рисуем летящее или упавшее лассо
	for l in lassos:
		var p = l["pos"]
		if l["active"] and hero_ref:
			draw_line(hero_ref.global_position + Vector2(0, -12), p, Color.BURLYWOOD, 2.0)
		draw_circle(p + Vector2(2, 3), 9.0, Color(0, 0, 0, 0.25))
		draw_arc(p, 10.0, 0, TAU, 16, Color.SADDLE_BROWN, 3.0)
		draw_arc(p, 10.0, 0, TAU, 16, Color.BURLYWOOD, 1.5)
		
	# 2. Рисуем всех животных
	for a in animals:
		var p = a["pos"]
		var bob = abs(sin(a["anim"])) * (2.5 if a["type"] == "cow" else 3.0)
		var leg = sin(a["anim"]) * 4.0
		var f = a["facing"]
		
		draw_set_transform(p + Vector2(5, 4), 0.0, Vector2(1.0, 0.5))
		draw_circle(Vector2.ZERO, 15.0 if a["type"] == "cow" else 10.0, Color(0, 0, 0, 0.28))
		draw_set_transform(p + Vector2(0, -bob), 0.0, Vector2(f, 1.0))
		
		if a["type"] == "cow":
			draw_rect(Rect2(-9 + leg, -3, 3, 8), Color.DIM_GRAY)
			draw_rect(Rect2(6 - leg, -3, 3, 8), Color.DIM_GRAY)
			draw_rect(Rect2(-13, -15, 26, 14), Color.WHITE_SMOKE)
			draw_rect(Rect2(-5, -15, 9, 8), Color.BLACK)
			if a["tamed"]:
				draw_rect(Rect2(9, -16, 3, 12), Color.ROYAL_BLUE)
				draw_circle(Vector2(11, -4), 2.5, Color.GOLD)
			draw_rect(Rect2(11, -18, 9, 10), Color.WHITE_SMOKE)
			draw_rect(Rect2(17, -14, 4, 6), Color.PINK)
			draw_rect(Rect2(13, -22, 2, 4), Color.BURLYWOOD)
		elif a["type"] == "hare":
			draw_rect(Rect2(-6, -8, 12, 8), Color.LIGHT_GRAY)
			draw_circle(Vector2(-7, -5), 2.5, Color.WHITE)
			draw_circle(Vector2(5, -9), 4.0, Color.LIGHT_GRAY)
			draw_rect(Rect2(3, -17, 2, 7), Color.LIGHT_GRAY)
			draw_rect(Rect2(6, -16, 2, 6), Color.PINK)
		elif a["type"] == "fox":
			draw_rect(Rect2(-10, -11, 18, 9), Color.DARK_ORANGE)
			draw_rect(Rect2(-18, -11, 9, 5), Color.ORANGE_RED)
			draw_rect(Rect2(-21, -11, 4, 5), Color.WHITE)
			draw_circle(Vector2(8, -12), 5.0, Color.DARK_ORANGE)
			draw_polygon(PackedVector2Array([Vector2(6, -16), Vector2(8, -21), Vector2(10, -16)]), PackedColorArray([Color.BLACK, Color.BLACK, Color.BLACK]))
		elif a["type"] == "wolf":
			draw_rect(Rect2(-13, -14, 24, 12), Color.DIM_GRAY)
			draw_rect(Rect2(-21, -13, 9, 5), Color.DARK_SLATE_GRAY)
			draw_circle(Vector2(11, -15), 6.0, Color.DIM_GRAY)
			draw_rect(Rect2(14, -15, 6, 4), Color.GRAY)
			draw_circle(Vector2(12, -16), 1.5, Color.YELLOW)
			
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		
		if a["heart_timer"] > 0.0:
			draw_circle(p + Vector2(-3, -32), 4.0, Color.CRIMSON)
			draw_circle(p + Vector2(3, -32), 4.0, Color.CRIMSON)
			draw_colored_polygon(PackedVector2Array([p + Vector2(-7, -31), p + Vector2(7, -31), p + Vector2(0, -23)]), Color.CRIMSON)
