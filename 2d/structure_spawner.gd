extends RefCounted

const DB = preload("res://2d/structure_db.gd")
const Pop = preload("res://2d/world_population.gd")

const REGION_PREFIXES = [
	"Вольный", "Северный", "Старый", "Пепельный", "Каменный",
	"Дальний", "Тихий", "Пограничный", "Тёмный", "Железный"
]

const HOUSE_OFFSETS = [
	Vector2(0, -64), Vector2(-110, -18), Vector2(110, -18),
	Vector2(-90, 68), Vector2(90, 68), Vector2(0, 82)
]

const UNIT_ROLES = {
	"villager": {"title": "Житель", "hp": 80.0, "dmg": 8.0, "spd": 105.0},
	"guard": {"title": "Стражник", "hp": 140.0, "dmg": 18.0, "spd": 130.0},
	"arcane_guard": {"title": "Боевой маг", "hp": 125.0, "dmg": 24.0, "spd": 125.0},
	"mage": {"title": "Чародей", "hp": 100.0, "dmg": 28.0, "spd": 110.0},
	"brute_guard": {"title": "Орк-вышибала", "hp": 180.0, "dmg": 25.0, "spd": 120.0},
	"raider": {"title": "Разбойник", "hp": 110.0, "dmg": 16.0, "spd": 140.0}
}

static func try_spawn(mgr: Node2D, cell: Vector2i, dist_from_start: float) -> bool:
	var world_ref = mgr.world_ref
	if dist_from_start < 28.0: return false
	
	# Крупный сектор 80x80 тайлов (2560 px) — поселения больше никогда не слипаются!
	var rx = int(floor(float(cell.x) / 80.0))
	var ry = int(floor(float(cell.y) / 80.0))
	var reg = Vector2i(rx, ry)
	if mgr.occupied_regions.has(reg): return false
	
	var center = Vector2(cell.x * world_ref.tile_size + 16, cell.y * world_ref.tile_size + 16)
	for existing in mgr.structures:
		if existing["pos"].distance_to(center) < 1800.0:
			return false
			
	var h = world_ref.get_height(cell.x, cell.y)
	var m = world_ref.get_moisture(cell.x, cell.y)
	var biome = world_ref.terrain.get_biome_id(h, m)
	if biome in ["ocean", "beach", "snow_peaks"]: return false
	if abs(hash(cell)) % 100 >= 6: return false
	
	mgr.occupied_regions[reg] = true
	var lvl = clampi(1 + int(dist_from_start / 55.0), 1, 5)
	
	# Возле старта (до 95 тайлов) спавнятся ТОЛЬКО мирные поселения людей, враги — дальше в пустошах
	var friendly_types: Array = []
	var hostile_types: Array = []
	for t in DB.STRUCTURES.keys():
		if DB.STRUCTURES[t].get("hostile", false):
			hostile_types.append(t)
		else:
			friendly_types.append(t)
			
	var pool = friendly_types if (dist_from_start < 95.0 or hostile_types.is_empty()) else DB.STRUCTURES.keys()
	if pool.is_empty(): pool = DB.STRUCTURES.keys()
	var s_type = pool[abs(hash(cell + Vector2i(7, 3))) % pool.size()]
	
	var cfg = DB.STRUCTURES[s_type]
	var pref = REGION_PREFIXES[abs(hash(cell)) % REGION_PREFIXES.size()]
	var s_name = "%s %s" % [pref, cfg.get("title", "Поселение")]
	var is_hostile = cfg.get("hostile", false)
	
	var s_data = {
		"type": s_type, "name": s_name, "level": lvl, "hostile": is_hostile,
		"banner_color": cfg.get("color", Color.CRIMSON if is_hostile else Color.GOLD), "pos": center,
		"hp": 350.0 + lvl * 180.0, "max_hp": 350.0 + lvl * 180.0,
		"buildings": [], "inhabitants": []
	}
	var b_list = cfg.get("buildings", [])
	for i in range(b_list.size()):
		var entry = b_list[i]
		var b_type = entry["type"] if entry is Dictionary else str(entry)
		var b_pos = center + (entry["offset"] if (entry is Dictionary and entry.has("offset")) else HOUSE_OFFSETS[i % HOUSE_OFFSETS.size()])
		var b_cfg = DB.BUILDINGS.get(b_type, {"w": 64, "h": 54})
		s_data["buildings"].append({"type": b_type, "pos": b_pos, "struct": s_data})
		var hw = int(b_cfg["w"] / 64.0)
		var hh = int(b_cfg["h"] / 64.0)
		var bcx = int(floor(b_pos.x / world_ref.tile_size))
		var bcy = int(floor((b_pos.y - 16) / world_ref.tile_size))
		for dx in range(-hw, hw + 1):
			for dy in range(-hh, 1):
				mgr.blocked_cells[Vector2i(bcx + dx, bcy + dy)] = true
				
	var pop = world_ref.population
	var u_list = cfg.get("units", cfg.get("inhabitants", cfg.get("npcs", [])))
	if u_list.is_empty():
		u_list = ["raider", "raider", "brute_guard", "raider"] if is_hostile else ["villager", "villager", "guard", "villager", "guard"]
		
	for j in range(u_list.size()):
		var role = str(u_list[j])
		var r_cfg = UNIT_ROLES.get(role, UNIT_ROLES["raider" if is_hostile else "villager"])
		var u_pos = center + Vector2(randf_range(-95, 95), randf_range(-65, 80))
		var pid = _assign_person_id(mgr, pop, mgr.occupied_regions.size(), j, is_hostile)
		var d_name = pop.get_npc_name(pid) if pop else r_cfg["title"]
		s_data["inhabitants"].append({
			"pop_id": pid, "role": role, "title": d_name, "faction": s_name,
			"level": lvl, "pos": u_pos, "home": center,
			"hp": r_cfg["hp"] * (1.0 + (lvl - 1) * 0.25),
			"max_hp": r_cfg["hp"] * (1.0 + (lvl - 1) * 0.25),
			"damage": r_cfg["dmg"] * (1.0 + (lvl - 1) * 0.2),
			"speed": r_cfg["spd"], "hostile": is_hostile,
			"facing": 1.0, "anim": randf() * 6.0, "cd": 0.0, "patrol": u_pos
		})
	mgr.structures.append(s_data)
	return true

static func _assign_person_id(mgr: Node2D, pop, struct_num: int, slot_idx: int, is_hostile: bool) -> int:
	if not pop: return 0
	var cur_cont = mgr.world_ref.current_continent if "current_continent" in mgr.world_ref else 0
	if slot_idx == 0 and struct_num % 2 == 0:
		var lost_id = pop.claim_unspawned_lost_on_continent(cur_cont)
		if lost_id != -1:
			return lost_id
	var pid = mgr._next_pop_cursor % pop.POP_SIZE
	while pop.continent[pid] != cur_cont or (pop.flags[pid] & Pop.FLAG_AMNESIAC) != 0:
		mgr._next_pop_cursor += 1
		pid = mgr._next_pop_cursor % pop.POP_SIZE
	mgr._next_pop_cursor += 1
	if not is_hostile and slot_idx == 1 and struct_num % 3 == 1:
		pop.flags[pid] |= Pop.FLAG_OUTLAW
		pop.trust_humans[pid] = -45
		pop.add_event(pid, "Скрывается после кражи серебра у местного старосты.", true)
	elif not is_hostile and slot_idx == 2 and struct_num % 4 == 2:
		pop.trust_demons[pid] = 45
		pop.add_event(pid, "Выжил в обвале шахты благодаря помощи странствующего демона.", true)
	return pid
