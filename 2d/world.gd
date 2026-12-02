extends Node2D

const ChunkScript = preload("res://2d/chunk.gd")
const ObjectVisualsScript = preload("res://2d/object_visuals.gd")
const CampManagerScript = preload("res://2d/camp_manager.gd")
const StructureManagerScript = preload("res://2d/structure_manager.gd")
const TerrainGenScript = preload("res://2d/terrain_generator.gd")
const WildlifeManagerScript = preload("res://2d/wildlife_manager.gd")
const HarvestEffectsScript = preload("res://2d/harvest_effects.gd")
const CombatFxScript = preload("res://2d/combat_fx_2d.gd")
const HarvestHelper = preload("res://2d/world_harvest.gd")
const PopScript = preload("res://2d/world_population.gd")
const FateSim = preload("res://2d/fate_simulator.gd")
const TimeScript = preload("res://2d/time_system.gd")

var tile_size = 32
var chunk_size = 10
var render_distance = 3
var current_continent: int = 0

var loaded_chunks = {}
var chunk_queue = []
var world_objects = {}
var object_hp = {}
var mountain_peaks = {}
var last_chunk = Vector2i(999999, 999999)

var terrain = TerrainGenScript.new()
var population = PopScript.new()

var obj_visuals: Node2D
var harvest_fx: Node2D
var combat_fx: Node2D
var camp_mgr: Node2D
var structure_mgr: Node2D
var wildlife_mgr: Node2D
var loot_mgr: Node2D
var time_sys: Node

@onready var hero = $Hero

func _ready():
	obj_visuals = Node2D.new()
	obj_visuals.set_script(ObjectVisualsScript)
	obj_visuals.world_ref = self
	obj_visuals.z_index = -4
	add_child(obj_visuals)
	
	harvest_fx = Node2D.new()
	harvest_fx.set_script(HarvestEffectsScript)
	harvest_fx.world_ref = self
	harvest_fx.z_index = -3
	add_child(harvest_fx)

	combat_fx = Node2D.new()
	combat_fx.set_script(CombatFxScript)
	combat_fx.z_index = 15
	add_child(combat_fx)

	camp_mgr = Node2D.new()
	camp_mgr.set_script(CampManagerScript)
	add_child(camp_mgr)
	camp_mgr.setup(self)
	
	structure_mgr = Node2D.new()
	structure_mgr.set_script(StructureManagerScript)
	add_child(structure_mgr)
	structure_mgr.setup(self)
	
	wildlife_mgr = Node2D.new()
	wildlife_mgr.set_script(WildlifeManagerScript)
	wildlife_mgr.hero_ref = hero
	wildlife_mgr.world_ref = self
	add_child(wildlife_mgr)
	
	time_sys = Node.new()
	time_sys.set_script(TimeScript)
	add_child(time_sys)
	time_sys.setup(self)
	
	FateSim.simulate_hours(population, 24)
	check_chunk_change(true)

func on_game_hour_tick():
	FateSim.simulate_hours(population, 1)

func _process(_delta: float):
	if structure_mgr and structure_mgr.is_inside_building():
		return
	check_chunk_change(false)
	_process_chunk_queue()

func skip_day_and_simulate():
	if time_sys:
		time_sys.advance_hours(24)
	else:
		FateSim.simulate_hours(population, 24)
	if hero and hero.ui_mgr:
		var date_str = time_sys.get_date_text() if time_sys else ""
		var c_name = PopScript.CONTINENT_NAMES[current_continent]
		var news = "%s | %s.\nПрошли сутки (24 ч. просчитано для 100 000 жителей)." % [date_str, c_name]
		if not population.world_rumors.is_empty():
			var last_r = population.world_rumors[population.world_rumors.size() - 1]
			news += "\nСвежая весть: %s — %s" % [last_r["name"], last_r["text"]]
		hero.ui_mgr.start_dialogue([
			{"who": "Летопись Мира (Отдых 24 ч.)", "portrait": "hero", "col": Color.GOLD, "btn": "Продолжить [Пробел]", "text": news}
		])

func get_height(wx: int, wy: int) -> float: return terrain.get_height(wx, wy)
func get_moisture(wx: int, wy: int) -> float: return terrain.get_moisture(wx, wy)
func get_biome_color(h: float, m: float = 0.0) -> Color: return terrain.get_smooth_biome_color(h, m)
func redraw_cell_chunk(_cell: Vector2i): if obj_visuals: obj_visuals.queue_redraw()
func spawn_loot(type: String, amount: int, pos: Vector2): if loot_mgr: loot_mgr.spawn_drop(type, amount, pos)

func is_cell_blocked(cell: Vector2i) -> bool:
	return world_objects.has(cell) or mountain_peaks.has(cell) or (camp_mgr != null and camp_mgr.has_camp(cell)) or (structure_mgr != null and structure_mgr.is_structure_blocked(cell))

func get_terrain_speed_mult(world_pos: Vector2) -> float:
	if structure_mgr and structure_mgr.is_inside_building():
		return 0.0 if structure_mgr.room.is_point_blocked(world_pos) else 1.0
	var wx = int(floor(world_pos.x / tile_size))
	var wy = int(floor(world_pos.y / tile_size))
	if is_cell_blocked(Vector2i(wx, wy)): return 0.0
	for offset in [Vector2(-10, 0), Vector2(10, 0), Vector2(0, -10), Vector2(0, 10)]:
		var c = Vector2i(int(floor((world_pos.x + offset.x) / tile_size)), int(floor((world_pos.y + offset.y) / tile_size)))
		if is_cell_blocked(c): return 0.0
	return terrain.get_terrain_mult_by_biome(get_height(wx, wy), get_moisture(wx, wy))

func try_harvest(hit_pos: Vector2, has_axe: bool, has_pickaxe: bool, drop_physical: bool = true, hit_dir: float = 1.0) -> Dictionary:
	return HarvestHelper.try_harvest(self, hit_pos, has_axe, has_pickaxe, drop_physical, hit_dir)

func _process_chunk_queue():
	if chunk_queue.is_empty(): return
	var created = false
	for _i in range(2):
		if chunk_queue.is_empty(): break
		var coord = chunk_queue.pop_front()
		if not loaded_chunks.has(coord):
			create_chunk(coord)
			created = true
	if created and obj_visuals: obj_visuals.queue_redraw()

func check_chunk_change(instant: bool = false):
	var tx = int(floor(hero.global_position.x / tile_size))
	var ty = int(floor(hero.global_position.y / tile_size))
	var cur = Vector2i(int(floor(float(tx) / chunk_size)), int(floor(float(ty) / chunk_size)))
	if cur != last_chunk:
		last_chunk = cur
		update_chunks(cur, instant)

func update_chunks(cur: Vector2i, instant: bool = false):
	chunk_queue.clear()
	var to_load = []
	for cx in range(cur.x - render_distance, cur.x + render_distance + 1):
		for cy in range(cur.y - render_distance, cur.y + render_distance + 1):
			var cc = Vector2i(cx, cy)
			if not loaded_chunks.has(cc): to_load.append(cc)
	to_load.sort_custom(func(a, b): return a.distance_squared_to(cur) < b.distance_squared_to(cur))
	if instant:
		for coord in to_load: create_chunk(coord)
		if obj_visuals: obj_visuals.queue_redraw()
	else:
		chunk_queue = to_load
	for cc in loaded_chunks.keys():
		if abs(cc.x - cur.x) > render_distance + 1 or abs(cc.y - cur.y) > render_distance + 1:
			unload_chunk(cc)

func create_chunk(chunk_coord: Vector2i):
	var chunk_node = Sprite2D.new()
	chunk_node.set_script(ChunkScript)
	chunk_node.chunk_coord = chunk_coord
	chunk_node.chunk_size = chunk_size
	chunk_node.tile_size = tile_size
	chunk_node.world_ref = self
	chunk_node.position = Vector2(chunk_coord.x * chunk_size * tile_size, chunk_coord.y * chunk_size * tile_size)
	chunk_node.z_index = -10
	add_child(chunk_node)
	loaded_chunks[chunk_coord] = chunk_node
	
	var camp_spawned = false
	for x in range(chunk_size):
		for y in range(chunk_size):
			var wx = chunk_coord.x * chunk_size + x
			var wy = chunk_coord.y * chunk_size + y
			var cell = Vector2i(wx, wy)
			var h = get_height(wx, wy)
			var m = get_moisture(wx, wy)
			var biome = terrain.get_biome_id(h, m)
			var res_val = terrain.get_resource_noise(wx, wy)
			var dist = Vector2(wx, wy).length()
			var w_pos = Vector2(wx * tile_size + 16, wy * tile_size + 16)
			
			if dist < 5.0: continue
			if biome == "snow_peaks": mountain_peaks[cell] = true; continue
			if structure_mgr.try_spawn_structure(cell, dist):
				for ox in range(-6, 7):
					for oy in range(-5, 6): world_objects.erase(Vector2i(wx + ox, wy + oy))
				continue
			if _is_near_building_footprint(w_pos): continue
			if not camp_spawned and dist > 75.0 and x >= 1 and x <= chunk_size - 2 and y >= 1 and y <= chunk_size - 2 and camp_mgr.try_spawn_in_cell(cell, h, dist):
				for ox in range(-1, 2):
					for oy in range(-1, 2): world_objects.erase(Vector2i(wx + ox, wy + oy))
				camp_spawned = true
			elif not camp_mgr.is_near_any_camp(cell):
				match biome:
					"forest":
						if res_val > -0.18: world_objects[cell] = "pine"
						elif randf() < 0.045 and wildlife_mgr: wildlife_mgr.try_spawn_animal("wolf" if randf() < 0.55 else "fox", w_pos)
					"plains":
						if res_val > -0.05: world_objects[cell] = "tree"
						elif randf() < 0.038 and wildlife_mgr: wildlife_mgr.try_spawn_animal("cow" if randf() < 0.55 else "hare", w_pos)
					"desert": if res_val > 0.15: world_objects[cell] = "cactus"
					"swamp": if res_val > 0.05: world_objects[cell] = "tree"
					"highlands":
						if res_val > 0.22: world_objects[cell] = "gold"
						elif res_val > -0.08: world_objects[cell] = "stone"
						elif randf() < 0.030 and wildlife_mgr: wildlife_mgr.try_spawn_animal("wolf", w_pos)

func _is_near_building_footprint(w_pos: Vector2) -> bool:
	if not structure_mgr: return false
	for s in structure_mgr.structures:
		if s["pos"].distance_to(w_pos) < 175.0:
			return true
	return false

func unload_chunk(chunk_coord: Vector2i):
	for x in range(chunk_size):
		for y in range(chunk_size):
			var cell = Vector2i(chunk_coord.x * chunk_size + x, chunk_coord.y * chunk_size + y)
			world_objects.erase(cell)
			object_hp.erase(cell)
			mountain_peaks.erase(cell)
			if camp_mgr: camp_mgr.remove_camp(cell)
	loaded_chunks[chunk_coord].queue_free()
	loaded_chunks.erase(chunk_coord)
