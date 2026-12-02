extends Node2D

const DB = preload("res://2d/entity_db.gd")
const EnemyVisualsScript = preload("res://2d/enemy_visuals.gd")

var enemies = []
var hero_ref: Node2D
var world_ref: Node2D
var base_mgr: Node2D

var shore_spawn_timer: float = 7.0

func _ready():
	var visuals = Node2D.new()
	visuals.set_script(EnemyVisualsScript)
	visuals.enemy_mgr = self
	add_child(visuals)

func spawn_monster(m_type: String, pos: Vector2, home_pos: Vector2):
	var data = DB.MONSTERS.get(m_type, DB.MONSTERS["goblin"])
	enemies.append({
		"type": m_type,
		"pos": pos,
		"home": home_pos,
		"hp": data["hp"],
		"max_hp": data["hp"],
		"damage": data["damage"],
		"speed": data["speed"],
		"aggro_range": data["aggro_range"],
		"loot_gold": data["loot_gold"],
		"facing": 1.0,
		"anim": randf() * 6.0,
		"patrol_target": home_pos,
		"patrol_wait": randf_range(0.5, 2.0),
		"atk_cd": 0.0,
		"vel": Vector2.ZERO,
		"stun": 0.0,
		"hurt_flash": 0.0
	})

func _process(delta: float):
	if not hero_ref or not world_ref:
		return
		
	_try_spawn_shore_murlocs(delta)
	
	for i in range(enemies.size() - 1, -1, -1):
		var e = enemies[i]
		if e["hp"] <= 0.0:
			var drop_pos = e["pos"]
			var gold_reward = e.get("loot_gold", 2)
			enemies.remove_at(i)
			if hero_ref.has_method("gain_xp"):
				hero_ref.gain_xp(gold_reward * 12)
			if world_ref.has_method("spawn_loot"):
				world_ref.spawn_loot("gold", gold_reward, drop_pos)
			continue
			
		if e["atk_cd"] > 0.0: e["atk_cd"] -= delta
		if e["hurt_flash"] > 0.0: e["hurt_flash"] -= delta

		if e["vel"].length() > 8.0:
			var slide = e["vel"] * delta
			if world_ref.get_terrain_speed_mult(e["pos"] + slide) > 0.0:
				e["pos"] += slide
			e["vel"] = e["vel"].lerp(Vector2.ZERO, 10.0 * delta)
		else:
			e["vel"] = Vector2.ZERO

		if e["stun"] > 0.0:
			e["stun"] -= delta
			continue
			
		var target_pos = _get_aggro_target(e)
		if target_pos != Vector2.INF:
			_chase_and_attack(e, target_pos, delta)
		else:
			_do_patrol(e, delta)

func _try_spawn_shore_murlocs(delta: float):
	shore_spawn_timer -= delta
	if shore_spawn_timer > 0.0 or enemies.size() >= 18:
		return
	shore_spawn_timer = 12.0
	
	var ang = randf() * TAU
	var probe = hero_ref.global_position + Vector2(cos(ang), sin(ang)) * randf_range(240.0, 420.0)
	var wx = int(floor(probe.x / world_ref.tile_size))
	var wy = int(floor(probe.y / world_ref.tile_size))
	var biome = world_ref.terrain.get_biome_id(world_ref.get_height(wx, wy), world_ref.get_moisture(wx, wy))
	if biome == "beach" or biome == "ocean":
		spawn_monster("murloc", probe, probe)

func _get_aggro_target(e: Dictionary) -> Vector2:
	if world_ref.structure_mgr and world_ref.structure_mgr.is_inside_building():
		return Vector2.INF
		
	var best_target = Vector2.INF
	var min_d = e["aggro_range"]
	
	var d_hero = e["pos"].distance_to(hero_ref.global_position)
	if d_hero < min_d:
		min_d = d_hero
		best_target = hero_ref.global_position
		
	if base_mgr:
		for st in base_mgr.structures:
			if st["type"] != "tower": continue
			var d_t = e["pos"].distance_to(st["pos"])
			if d_t < min_d:
				min_d = d_t
				best_target = st["pos"]
				
	if hero_ref.unit_mgr:
		for u in hero_ref.unit_mgr.units:
			var d_u = e["pos"].distance_to(u["pos"])
			if d_u < min_d:
				min_d = d_u
				best_target = u["pos"]
				
	return best_target

func _do_patrol(e: Dictionary, delta: float):
	var diff = e["patrol_target"] - e["pos"]
	if diff.length() < 12.0:
		e["patrol_wait"] -= delta
		e["anim"] += delta * 2.5
		if e["patrol_wait"] <= 0.0:
			var ang = randf() * TAU
			e["patrol_target"] = e["home"] + Vector2(cos(ang), sin(ang)) * randf_range(25.0, 75.0)
			e["patrol_wait"] = randf_range(1.5, 3.5)
	else:
		_move_step(e, diff.normalized(), e["speed"] * 0.55, delta)

func _chase_and_attack(e: Dictionary, target_pos: Vector2, delta: float):
	var diff = target_pos - e["pos"]
	var dist = diff.length()
	if dist > 28.0:
		_move_step(e, diff.normalized(), e["speed"], delta)
	elif e["atk_cd"] <= 0.0:
		e["atk_cd"] = 1.0
		_deal_melee_damage(e)

func _move_step(e: Dictionary, dir: Vector2, spd: float, delta: float):
	var step = dir * spd * delta
	var t_mult = world_ref.get_terrain_speed_mult(e["pos"] + step)
	if t_mult > 0.0:
		e["pos"] += step * t_mult
		e["anim"] += delta * 11.0 * max(0.5, t_mult)
		if abs(dir.x) > 0.08:
			e["facing"] = 1.0 if dir.x > 0.0 else -1.0

func _deal_melee_damage(e: Dictionary):
	var dmg = e["damage"]
	if e["pos"].distance_to(hero_ref.global_position) <= 34.0 and hero_ref.invuln_timer <= 0.0 and hero_ref.dash_timer <= 0.0:
		hero_ref.hp -= dmg
		hero_ref.invuln_timer = 0.7
		return
	if hero_ref.unit_mgr:
		for i in range(hero_ref.unit_mgr.units.size() - 1, -1, -1):
			var u = hero_ref.unit_mgr.units[i]
			if e["pos"].distance_to(u["pos"]) <= 34.0:
				u["hp"] -= dmg
				if u["hp"] <= 0.0:
					hero_ref.unit_mgr.units.remove_at(i)
				return
	if base_mgr:
		for st in base_mgr.structures:
			if e["pos"].distance_to(st["pos"]) <= 42.0:
				st["hp"] -= dmg
				return
