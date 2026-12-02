extends RefCounted

static func choose_task(u: Dictionary, bag_total: int, hero: Node2D, world: Node2D, enemy_mgr: Node2D):
	var can_auto = hero.auto_attack_enabled if hero else true
	
	var site = hero.base_mgr.find_unfinished_site(u["pos"], 550.0) if (hero and hero.base_mgr) else null
	if site != null:
		u["mode"] = "build"
		u["target_site"] = site
		return
		
	if bag_total >= u["bag_cap"]:
		u["mode"] = "deliver"
		u["target_pos"] = hero.global_position
		return
		
	var enemy = find_nearest_enemy(u["pos"], 175.0, enemy_mgr) if can_auto else null
	if enemy != null:
		u["mode"] = "fight"
		u["target_pos"] = enemy["pos"]
		return
		
	var res_pos = find_nearest_resource(u["pos"], 16, world)
	if res_pos != Vector2.INF:
		u["mode"] = "harvest"
		u["target_pos"] = res_pos
	elif bag_total > 0:
		u["mode"] = "deliver"
		u["target_pos"] = hero.global_position
	else:
		u["mode"] = "follow"
		u["target_pos"] = hero.global_position

static func step_build(u: Dictionary, hero: Node2D, world: Node2D, move_fn: Callable, delta: float):
	var site = u.get("target_site")
	if site != null and hero.base_mgr and site in hero.base_mgr.structures and site.get("progress", 1.0) < 1.0:
		var dist = u["pos"].distance_to(site["pos"])
		u["facing"] = 1.0 if site["pos"].x >= u["pos"].x else -1.0
		if dist > 48.0:
			move_fn.call(u, site["pos"], world, delta)
		else:
			var spd = site.get("build_speed", 0.30)
			site["progress"] = min(1.0, site["progress"] + spd * delta)
			if u["cd"] <= 0.0:
				u["cd"] = 0.45
				u["swing"] = 0.25
	else:
		u["think_timer"] = 0.0


static func find_nearest_enemy(from_pos: Vector2, max_dist: float, enemy_mgr: Node2D):
	if not enemy_mgr: return null
	var best = null
	var best_d = max_dist
	for e in enemy_mgr.enemies:
		var d = from_pos.distance_to(e["pos"])
		if d < best_d:
			best_d = d
			best = e
	return best

# Инженеры изначально оснащены топором и киркой (не зависят от Героя!)
static func find_nearest_resource(from_pos: Vector2, tile_radius: int, world: Node2D) -> Vector2:
	if not ("world_objects" in world): return Vector2.INF
	var cx = int(floor(from_pos.x / world.tile_size))
	var cy = int(floor(from_pos.y / world.tile_size))
	var best_pos = Vector2.INF
	var best_dist = 999999.0
	
	for dx in range(-tile_radius, tile_radius + 1):
		for dy in range(-tile_radius, tile_radius + 1):
			var cell = Vector2i(cx + dx, cy + dy)
			if world.world_objects.has(cell):
				var w_pos = Vector2(cell.x * world.tile_size + 16, cell.y * world.tile_size + 16)
				var d = from_pos.distance_to(w_pos)
				if d < best_dist:
					best_dist = d
					best_pos = w_pos
	return best_pos
