extends RefCounted

const Actions = preload("res://2d/action_system.gd")
const BuildAI = preload("res://2d/worker_build_ai.gd")

static func step_unit(u: Dictionary, idx: int, all_units: Array, hero: Node2D, world: Node2D, enemy_mgr: Node2D, delta: float):
	if u["cd"] > 0.0: u["cd"] -= delta
	if u["swing"] > 0.0: u["swing"] -= delta
	if u["stuck_timer"] > 0.0: u["stuck_timer"] -= delta
	u["think_timer"] -= delta
	
	var bag_total = get_bag_count(u)
	if bag_total > 0 and hero and u["pos"].distance_to(hero.global_position) < 62.0:
		_deliver_bag_to_hero(u, hero)
		bag_total = 0
		
	if u["manual_order"]:
		_handle_manual(u, hero, world, enemy_mgr, delta)
		_apply_separation(u, idx, all_units, world, delta)
		return
		
	if u["think_timer"] <= 0.0:
		u["think_timer"] = 0.25
		BuildAI.choose_task(u, bag_total, hero, world, enemy_mgr)
					
	match u["mode"]:
		"build":
			BuildAI.step_build(u, hero, world, move_smart, delta)
		"deliver":
			if u["pos"].distance_to(hero.global_position) > 54.0:
				move_smart(u, hero.global_position, world, delta)
			else:
				_deliver_bag_to_hero(u, hero)
		"fight":
			var enemy = BuildAI.find_nearest_enemy(u["pos"], 200.0, enemy_mgr)
			if enemy != null:
				_move_or_act(u, enemy["pos"], 52.0, "fight", hero, world, enemy_mgr, delta)
			else:
				u["think_timer"] = 0.0
		"harvest":
			var cell = Vector2i(int(floor(u["target_pos"].x / world.tile_size)), int(floor(u["target_pos"].y / world.tile_size)))
			if world.world_objects.has(cell):
				_move_or_act(u, u["target_pos"], 56.0, "harvest", hero, world, enemy_mgr, delta)
			else:
				u["think_timer"] = 0.0
		_:
			if u["pos"].distance_to(hero.global_position) > 85.0:
				move_smart(u, hero.global_position, world, delta)
			else:
				u["anim"] += delta * 3.0
				
	_apply_separation(u, idx, all_units, world, delta)

static func get_bag_count(u: Dictionary) -> int:
	var b = u["bag"]
	return b["wood"] + b["stone"] + b["gold"]

static func _deliver_bag_to_hero(u: Dictionary, hero: Node2D):
	var b = u["bag"]
	if b["wood"] > 0:
		hero.collect_resource("tree", b["wood"])
		b["wood"] = 0
	if b["stone"] > 0:
		hero.collect_resource("stone", b["stone"])
		b["stone"] = 0
	if b["gold"] > 0:
		hero.collect_resource("gold", b["gold"])
		b["gold"] = 0

static func _handle_manual(u: Dictionary, hero: Node2D, world: Node2D, enemy_mgr: Node2D, delta: float):
	if u["mode"] == "hold_pos":
		if u["pos"].distance_to(u["target_pos"]) > 14.0:
			move_smart(u, u["target_pos"], world, delta)
		else:
			u["anim"] += delta * 3.0
	elif u["mode"] == "manual_attack":
		var near_e = BuildAI.find_nearest_enemy(u["target_pos"], 120.0, enemy_mgr)
		if near_e != null:
			_move_or_act(u, near_e["pos"], 52.0, "fight", hero, world, enemy_mgr, delta)
		elif u["pos"].distance_to(u["target_pos"]) > 45.0:
			_move_or_act(u, u["target_pos"], 60.0, "fight", hero, world, enemy_mgr, delta)
		else:
			u["manual_order"] = false
	elif u["mode"] == "harvest":
		var cell = Vector2i(int(floor(u["target_pos"].x / world.tile_size)), int(floor(u["target_pos"].y / world.tile_size)))
		if world.world_objects.has(cell):
			_move_or_act(u, u["target_pos"], 56.0, "harvest", hero, world, enemy_mgr, delta)
		else:
			u["manual_order"] = false

static func _move_or_act(u: Dictionary, target_pos: Vector2, reach: float, mode: String, hero: Node2D, world: Node2D, enemy_mgr: Node2D, delta: float):
	var dist = u["pos"].distance_to(target_pos)
	u["facing"] = 1.0 if target_pos.x >= u["pos"].x else -1.0
	if dist > reach:
		move_smart(u, target_pos, world, delta)
	elif u["cd"] <= 0.0:
		u["cd"] = 0.72
		u["swing"] = 0.25
		if mode == "fight":
			Actions.perform_attack(u["pos"], u["facing"], u["damage"], 95.0, world, enemy_mgr, hero)
		elif mode == "harvest":
			var got = world.try_harvest(u["pos"] + Vector2(u["facing"] * 35.0, -10.0), true, true, false, u["facing"])
			if got.get("status", "") == "done":
				u["bag"][got["type"]] += got["amount"]
				u["think_timer"] = 0.05

static func move_smart(u: Dictionary, target_pos: Vector2, world: Node2D, delta: float):
	var base_dir = (target_pos - u["pos"]).normalized()
	if base_dir == Vector2.ZERO: return
	var step_len = u["speed"] * delta
	var check_ahead = max(18.0, step_len * 2.5)
	var angles = [0.0, 0.45, -0.45, 0.95, -0.95, 1.5, -1.5, 2.2, -2.2]
	if u["stuck_timer"] > 0.0 and u["avoid_sign"] < 0.0:
		angles = [0.0, -0.45, 0.45, -0.95, 0.95, -1.5, 1.5, -2.2, 2.2]
	for ang in angles:
		var dir = base_dir.rotated(ang)
		var t_mult = world.get_terrain_speed_mult(u["pos"] + dir * check_ahead)
		if t_mult > 0.0:
			if ang != 0.0:
				u["avoid_sign"] = 1.0 if ang > 0.0 else -1.0
				u["stuck_timer"] = 0.45
			u["pos"] += dir * step_len * t_mult
			u["anim"] += delta * 12.0 * max(0.5, t_mult)
			if abs(dir.x) > 0.08:
				u["facing"] = 1.0 if dir.x > 0.0 else -1.0
			return

static func _apply_separation(u: Dictionary, idx: int, all_units: Array, world: Node2D, delta: float):
	var push = Vector2.ZERO
	for j in range(all_units.size()):
		if idx == j: continue
		var diff = u["pos"] - all_units[j]["pos"]
		var dist = diff.length()
		if dist > 0.01 and dist < 28.0:
			push += diff.normalized() * (28.0 - dist) * 5.0
	if push != Vector2.ZERO:
		var next_p = u["pos"] + push * delta
		if world.get_terrain_speed_mult(next_p) > 0.0:
			u["pos"] = next_p
