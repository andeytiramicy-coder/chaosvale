extends RefCounted

static func step(hero: CharacterBody2D, delta: float):
	if hero.attack_timer > 0.0: hero.attack_timer -= delta
	if hero.attack_cd_timer > 0.0: hero.attack_cd_timer -= delta
	if hero.dash_cooldown > 0.0: hero.dash_cooldown -= delta
	if hero.invuln_timer > 0.0: hero.invuln_timer -= delta
	if hero.combo_window_timer > 0.0:
		hero.combo_window_timer -= delta
		if hero.combo_window_timer <= 0.0:
			hero.combo_step = 0

	if hero.is_talking:
		hero.velocity = Vector2.ZERO
		hero.rts_order_type = ""
		hero.walk_time += delta * 2.0
		return
		
	if hero.hp < hero.max_hp and hero.invuln_timer <= 0.0:
		hero.hp = min(hero.max_hp, hero.hp + (hero.stats["vit"] - 1) * 0.8 * delta)
	if hero.mp < hero.max_mp:
		hero.mp = min(hero.max_mp, hero.mp + (2.5 + hero.stats["int"] * 0.6) * delta)
	
	_handle_movement(hero, delta)
	_check_auto_attack(hero)
	_check_contact_damage(hero)

static func _handle_movement(hero: CharacterBody2D, delta: float):
	var move_vec = Vector2.ZERO
	var is_dashing = false
	var input_dir = hero.controls.get_move_vector() if hero.controls else Vector2.ZERO
	
	if input_dir != Vector2.ZERO:
		hero.rts_order_type = ""
		hero.rts_target_pos = Vector2.INF
		
	if hero.dash_timer > 0.0:
		hero.dash_timer -= delta
		move_vec = hero.dash_vector * hero.DASH_SPEED
		is_dashing = true
	elif input_dir != Vector2.ZERO:
		move_vec = input_dir * hero.move_speed
		hero.last_move_dir = input_dir.normalized()
		if abs(move_vec.x) > 5.0:
			hero.facing_dir = 1.0 if move_vec.x > 0.0 else -1.0
	elif hero.rts_order_type != "" and hero.rts_target_pos != Vector2.INF:
		var to_target = hero.rts_target_pos - hero.global_position
		var dist = to_target.length()
		var stop_reach = 14.0 if hero.rts_order_type == "move" else 56.0
		
		if dist > stop_reach:
			var dir = to_target.normalized()
			move_vec = dir * hero.move_speed
			hero.last_move_dir = dir
			if abs(dir.x) > 0.05:
				hero.facing_dir = 1.0 if dir.x > 0.0 else -1.0
		else:
			if abs(to_target.x) > 1.0:
				hero.facing_dir = 1.0 if to_target.x > 0.0 else -1.0
			if hero.rts_order_type == "attack":
				hero._on_attack_pressed()
			elif hero.rts_order_type == "harvest":
				hero._on_harvest_pressed()
			hero.rts_order_type = ""
			hero.rts_target_pos = Vector2.INF
			
	var world = hero.world
	if move_vec != Vector2.ZERO and world and world.has_method("get_terrain_speed_mult"):
		var t_mult = world.get_terrain_speed_mult(hero.global_position + move_vec * delta)
		if t_mult > 0.0:
			hero.velocity = move_vec * t_mult
			hero.move_and_slide()
		else:
			var mult_x = world.get_terrain_speed_mult(hero.global_position + Vector2(move_vec.x * delta, 0))
			var mult_y = world.get_terrain_speed_mult(hero.global_position + Vector2(0, move_vec.y * delta))
			if mult_x > 0.0:
				hero.velocity = Vector2(move_vec.x * mult_x, 0)
				hero.move_and_slide()
			elif mult_y > 0.0:
				hero.velocity = Vector2(0, move_vec.y * mult_y)
				hero.move_and_slide()
			else:
				hero.velocity = Vector2.ZERO
				hero.rts_order_type = ""
				
		if hero.velocity != Vector2.ZERO and not is_dashing:
			hero.walk_time += delta * 14.0 * max(0.5, t_mult if t_mult > 0.0 else 0.8)
			return
			
	hero.velocity = Vector2.ZERO
	hero.walk_time += delta * 3.0

static func _check_auto_attack(hero: CharacterBody2D):
	if not hero.auto_attack_enabled or hero.attack_cd_timer > 0.0 or hero.dash_timer > 0.0:
		return
	var target_pos = Vector2.INF
	var world = hero.world
	if hero.enemy_mgr:
		for e in hero.enemy_mgr.enemies:
			if hero.global_position.distance_to(e["pos"]) <= 88.0:
				target_pos = e["pos"]
				break
	if target_pos == Vector2.INF and world and world.camp_mgr:
		for cell in world.camp_mgr.camps.keys():
			var c_pos = Vector2(cell.x * world.tile_size + 16, cell.y * world.tile_size + 16)
			if hero.global_position.distance_to(c_pos) <= 105.0:
				target_pos = c_pos
				break
	if target_pos == Vector2.INF and world and world.structure_mgr:
		for s in world.structure_mgr.structures:
			if not s["hostile"]: continue
			if hero.global_position.distance_to(s["pos"]) <= 115.0:
				target_pos = s["pos"]
				break
			for inh in s["inhabitants"]:
				if hero.global_position.distance_to(inh["pos"]) <= 88.0:
					target_pos = inh["pos"]
					break
			if target_pos != Vector2.INF: break
	if target_pos != Vector2.INF:
		var aim = (target_pos - hero.global_position).normalized()
		if aim != Vector2.ZERO:
			hero.last_move_dir = aim
		if abs(aim.x) > 0.05:
			hero.facing_dir = 1.0 if aim.x > 0.0 else -1.0
		hero._on_attack_pressed()

static func _check_contact_damage(hero: CharacterBody2D):
	if hero.invuln_timer > 0.0 or hero.dash_timer > 0.0 or not hero.enemy_mgr:
		return
	for e in hero.enemy_mgr.enemies:
		if hero.global_position.distance_to(e["pos"]) < 26.0:
			var dmg = max(3.0, 15.0 - hero.armor * 1.5)
			hero.hp -= dmg
			hero.invuln_timer = 0.8
			if hero.hp <= 0.0:
				hero.hp = hero.max_hp
				hero.mp = hero.max_mp
				hero.global_position = Vector2(16, 0)
				hero.rts_order_type = ""
				hero.resources["gold"] = max(0, hero.resources["gold"] - 3)
				hero._refresh_ui()
			break
