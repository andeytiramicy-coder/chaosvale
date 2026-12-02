extends RefCounted

static func find_at_pos(click_pos: Vector2, hero_ref: Node2D, world_ref: Node2D) -> Dictionary:
	if not hero_ref or not world_ref:
		return {}
		
	var best_pick: Dictionary = {}
	var best_dist: float = 38.0
	
	var d_hero = click_pos.distance_to(hero_ref.global_position + Vector2(0, -14))
	if d_hero < best_dist:
		best_dist = d_hero
		best_pick = {"category": "hero", "ref": hero_ref}
		
	if hero_ref.unit_mgr:
		for u in hero_ref.unit_mgr.units:
			var d = click_pos.distance_to(u["pos"] + Vector2(0, -14))
			if d < best_dist:
				best_dist = d
				best_pick = {"category": "worker", "ref": u}
				
	if hero_ref.enemy_mgr:
		for e in hero_ref.enemy_mgr.enemies:
			var d = click_pos.distance_to(e["pos"] + Vector2(0, -14))
			if d < best_dist:
				best_dist = d
				best_pick = {"category": "enemy", "ref": e}
				
	if world_ref.wildlife_mgr:
		for a in world_ref.wildlife_mgr.animals:
			var d = click_pos.distance_to(a["pos"] + Vector2(0, -10))
			if d < best_dist:
				best_dist = d
				best_pick = {"category": "animal", "ref": a}
				
	if world_ref.structure_mgr:
		for s in world_ref.structure_mgr.structures:
			for inh in s["inhabitants"]:
				var d = click_pos.distance_to(inh["pos"] + Vector2(0, -12))
				if d < best_dist:
					best_dist = d
					best_pick = {"category": "inhabitant", "ref": inh, "struct": s}
					
	return best_pick

static func is_valid(selected: Dictionary, hero_ref: Node2D, world_ref: Node2D) -> bool:
	var cat = selected.get("category", "")
	var ref = selected.get("ref")
	if ref == null:
		return false
	match cat:
		"hero": return is_instance_valid(ref)
		"worker": return hero_ref.unit_mgr and ref in hero_ref.unit_mgr.units
		"enemy": return hero_ref.enemy_mgr and ref in hero_ref.enemy_mgr.enemies
		"animal": return world_ref.wildlife_mgr and ref in world_ref.wildlife_mgr.animals
		"inhabitant":
			var s = selected.get("struct")
			return world_ref.structure_mgr and s in world_ref.structure_mgr.structures and ref in s["inhabitants"]
	return false
