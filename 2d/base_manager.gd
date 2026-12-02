extends Node2D

const BaseDB = preload("res://2d/base_db.gd")
const BaseVisualsScript = preload("res://2d/base_visuals.gd")

var structures = []
var hero_ref: Node2D
var enemy_mgr: Node2D
var income_timer: float = 15.0

func _ready():
	var vis = Node2D.new()
	vis.set_script(BaseVisualsScript)
	vis.base_mgr = self
	add_child(vis)

func build_structure(b_type: String, pos: Vector2, instant: bool = false):
	var cfg = BaseDB.BUILDINGS.get(b_type, BaseDB.BUILDINGS["fence"])
	structures.append({
		"type": b_type,
		"pos": pos,
		"hp": cfg["hp"],
		"max_hp": cfg["hp"],
		"build_speed": cfg["build_speed"],
		"cd": 0.0,
		"progress": 1.0 if instant else 0.08
	})

func build_fence(pos: Vector2, instant: bool = false): build_structure("fence", pos, instant)
func build_camp(pos: Vector2, instant: bool = false): build_structure("camp", pos, instant)
func build_tower(pos: Vector2, instant: bool = false): build_structure("tower", pos, instant)
func build_forge(pos: Vector2, instant: bool = false): build_structure("forge", pos, instant)

func find_unfinished_site(from_pos: Vector2, max_dist: float):
	var best = null
	var best_d = max_dist
	for s in structures:
		if s.get("progress", 1.0) < 1.0:
			var d = from_pos.distance_to(s["pos"])
			if d < best_d:
				best_d = d
				best = s
	return best

func _process(delta: float):
	if structures.is_empty(): return
	var tavern_count = 0
	var near_forge = false
	
	for i in range(structures.size() - 1, -1, -1):
		var s = structures[i]
		if s["hp"] <= 0.0:
			structures.remove_at(i)
			continue
		if s.get("progress", 1.0) < 1.0:
			continue
			
		match s["type"]:
			"camp", "tavern", "castle":
				if s["type"] == "tavern": tavern_count += 1
				if hero_ref and hero_ref.global_position.distance_to(s["pos"]) < 140.0 and hero_ref.hp < hero_ref.max_hp:
					hero_ref.hp = min(hero_ref.max_hp, hero_ref.hp + 18.0 * delta)
			"tower":
				if enemy_mgr:
					s["cd"] -= delta
					if s["cd"] <= 0.0:
						var target = _find_nearest_enemy(s["pos"], 285.0)
						if target != null:
							target["hp"] -= 25.0
							s["cd"] = 1.1
			"forge":
				if hero_ref and hero_ref.global_position.distance_to(s["pos"]) < 95.0:
					near_forge = true
					
	if hero_ref and hero_ref.ui_mgr:
		hero_ref.ui_mgr.set_forge_visible(near_forge)
		
	if tavern_count > 0 and hero_ref:
		income_timer -= delta
		if income_timer <= 0.0:
			income_timer = 15.0
			hero_ref.collect_resource("gold", tavern_count)

func _find_nearest_enemy(pos: Vector2, max_range: float):
	var best = null
	var best_d = max_range
	for e in enemy_mgr.enemies:
		var d = pos.distance_to(e["pos"])
		if d < best_d:
			best_d = d
			best = e
	return best
