extends Node2D

const VisualsScript = preload("res://2d/structure_visuals.gd")
const RoomScript = preload("res://2d/interior_room.gd")
const ContractorScript = preload("res://2d/native_contractor_ui.gd")
const VillageIntroScript = preload("res://2d/village_builder_intro.gd")
const Spawner = preload("res://2d/structure_spawner.gd")
const Worldview = preload("res://2d/worldview_engine.gd")

var structures: Array = []
var world_ref: Node2D
var visuals: Node2D
var room: Node2D
var contractor_ui: Node2D
var village_intro: Node2D

var blocked_cells: Dictionary = {}
var occupied_regions: Dictionary = {}
var nearby_building: Dictionary = {}
var nearby_person: Dictionary = {}
var _next_pop_cursor: int = 10

func setup(world: Node2D):
	world_ref = world
	visuals = Node2D.new()
	visuals.set_script(VisualsScript)
	visuals.structure_mgr = self
	visuals.z_index = -3
	world_ref.add_child(visuals)
	
	room = Node2D.new()
	room.set_script(RoomScript)
	room.visible = false
	room.z_index = 10
	world_ref.add_child(room)
	
	village_intro = Node2D.new()
	village_intro.set_script(VillageIntroScript)
	world_ref.add_child(village_intro)
	
	contractor_ui = Node2D.new()
	contractor_ui.set_script(ContractorScript)
	world_ref.hero.ui_mgr.add_child.call_deferred(contractor_ui)
	contractor_ui.setup.call_deferred(world_ref.hero, self)

func is_inside_building() -> bool: return room != null and room.visible
func is_structure_blocked(cell: Vector2i) -> bool: return blocked_cells.has(cell)

func is_near_any_structure(cell: Vector2i) -> bool:
	var rx = int(floor(float(cell.x) / 36.0))
	var ry = int(floor(float(cell.y) / 36.0))
	return occupied_regions.has(Vector2i(rx, ry))

func try_spawn_structure(cell: Vector2i, dist_from_start: float) -> bool:
	return Spawner.try_spawn(self, cell, dist_from_start)

func try_enter_nearby_building() -> bool:
	if is_inside_building():
		if room.has_method("exit_room"): room.exit_room()
		elif room.has_method("exit_building"): room.exit_building()
		else: room.visible = false
		return true
	if not nearby_person.is_empty() and world_ref and world_ref.hero and world_ref.hero.ui_mgr:
		var lines = Worldview.build_conversation(world_ref.population, nearby_person["pop_id"], world_ref.hero)
		world_ref.hero.ui_mgr.start_dialogue(lines)
		return true
	if not nearby_building.is_empty():
		if room.has_method("enter_room"): room.enter_room(nearby_building, world_ref.hero)
		elif room.has_method("enter_building"): room.enter_building(nearby_building, world_ref.hero)
		return true
	return false

func _process(delta: float):
	if not world_ref or not world_ref.hero or is_inside_building(): return
	var hero = world_ref.hero
	nearby_building = {}
	nearby_person = {}
	var best_person_d = 58.0
	
	for i in range(structures.size() - 1, -1, -1):
		var s = structures[i]
		if s["hp"] <= 0.0:
			structures.remove_at(i)
			continue
		if hero.global_position.distance_to(s["pos"]) < 185.0 and not s["hostile"]:
			if village_intro and village_intro.try_trigger(s, hero): pass
			elif contractor_ui and not contractor_ui.visible: contractor_ui.open_for(s)
		for b in s["buildings"]:
			if hero.global_position.distance_to(b["pos"] + Vector2(0, 14)) < 44.0:
				nearby_building = b
		for k in range(s["inhabitants"].size() - 1, -1, -1):
			var u = s["inhabitants"][k]
			if u["hp"] <= 0.0:
				s["inhabitants"].remove_at(k)
				hero.gain_xp(25)
				world_ref.spawn_loot("gold", 3, u["pos"])
				continue
			if not u["hostile"]:
				var d_p = hero.global_position.distance_to(u["pos"])
				if d_p < best_person_d:
					best_person_d = d_p
					nearby_person = u
			_step_inhabitant(u, hero, delta)

func _unhandled_input(event: InputEvent):
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_T and world_ref:
			world_ref.skip_day_and_simulate()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_E:
			if try_enter_nearby_building():
				get_viewport().set_input_as_handled()

func _step_inhabitant(u: Dictionary, hero: Node2D, delta: float):
	if u["cd"] > 0.0: u["cd"] -= delta
	var target = Vector2.INF
	if u["hostile"] and u["pos"].distance_to(hero.global_position) < 220.0:
		target = hero.global_position
	elif not u["hostile"] and hero.enemy_mgr:
		for e in hero.enemy_mgr.enemies:
			if u["pos"].distance_to(e["pos"]) < 200.0:
				target = e["pos"]
				break
	if target != Vector2.INF:
		var diff = target - u["pos"]
		if diff.length() > 30.0:
			u["pos"] += diff.normalized() * u["speed"] * delta
			u["anim"] += delta * 11.0
			u["facing"] = 1.0 if diff.x >= 0.0 else -1.0
		elif u["cd"] <= 0.0:
			u["cd"] = 1.0
			if u["hostile"] and hero.invuln_timer <= 0.0:
				hero.hp -= u["damage"]
				hero.invuln_timer = 0.7
	else:
		var p_diff = u["patrol"] - u["pos"]
		if p_diff.length() < 10.0:
			u["anim"] += delta * 2.5
			if randf() < 0.015:
				u["patrol"] = u["home"] + Vector2(randf_range(-95, 95), randf_range(-65, 80))
		else:
			u["pos"] += p_diff.normalized() * (u["speed"] * 0.45) * delta
			u["anim"] += delta * 8.0
			u["facing"] = 1.0 if p_diff.x >= 0.0 else -1.0

func damage_structures_at(hit_pos: Vector2, damage: float) -> bool:
	var hit = false
	for s in structures:
		if not s["hostile"]: continue
		if s["pos"].distance_to(hit_pos) < 110.0:
			s["hp"] -= damage
			hit = true
		for u in s["inhabitants"]:
			if u["pos"].distance_to(hit_pos) < 75.0:
				u["hp"] -= damage
				hit = true
	return hit
