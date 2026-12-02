extends RefCounted

const DB = preload("res://2d/entity_db.gd")
const BaseDB = preload("res://2d/base_db.gd")

static func perform_attack(attacker_pos: Vector2, facing_dir: float, damage: float, radius: float, world: Node2D, enemy_mgr: Node2D, owner_hero: Node2D) -> bool:
	var hit_center = attacker_pos + Vector2(facing_dir * 35.0, -10.0)
	var hit_something = false
	
	if enemy_mgr:
		for i in range(enemy_mgr.enemies.size() - 1, -1, -1):
			var e = enemy_mgr.enemies[i]
			if e["pos"].distance_to(hit_center) <= radius:
				e["hp"] -= damage
				e["pos"] += (e["pos"] - attacker_pos).normalized() * 40.0
				hit_something = true
				if e["hp"] <= 0.0:
					var drop_pos = e["pos"]
					var gold_reward = e.get("loot_gold", 2)
					enemy_mgr.enemies.remove_at(i)
					if owner_hero and owner_hero.has_method("gain_xp"):
						owner_hero.gain_xp(gold_reward * 12)
					if world and world.structure_mgr and world.structure_mgr.contractor_ui:
						world.structure_mgr.contractor_ui.on_enemy_killed()
					if world and world.has_method("spawn_loot"):
						world.spawn_loot("gold", gold_reward, drop_pos)
						
	if world and world.wildlife_mgr:
		var w_list = world.wildlife_mgr.animals
		for i in range(w_list.size() - 1, -1, -1):
			var a = w_list[i]
			if a["pos"].distance_to(hit_center) <= radius:
				a["hp"] -= damage
				a["pos"] += (a["pos"] - attacker_pos).normalized() * 35.0
				hit_something = true
				if a["hp"] <= 0.0:
					var drop_pos = a["pos"]
					var a_data = DB.ANIMALS.get(a["type"], {"loot_type": "gold", "loot_amount": 1})
					w_list.remove_at(i)
					if owner_hero and owner_hero.has_method("gain_xp"):
						owner_hero.gain_xp(10)
					if world.has_method("spawn_loot"):
						world.spawn_loot(a_data["loot_type"], a_data["loot_amount"], drop_pos)
						
	if world and world.camp_mgr:
		if world.camp_mgr.damage_camps_at(hit_center, damage, owner_hero):
			hit_something = true
			
	if world and world.structure_mgr:
		if world.structure_mgr.damage_structures_at(hit_center, damage):
			hit_something = true
				
	return hit_something

static func perform_harvest(harvester_pos: Vector2, facing_dir: float, has_axe: bool, has_pickaxe: bool, world: Node2D) -> bool:
	if not has_axe and not has_pickaxe:
		return false
	var hit_center = harvester_pos + Vector2(facing_dir * 35.0, -10.0)
	if world and world.has_method("try_harvest"):
		return not world.try_harvest(hit_center, has_axe, has_pickaxe, true).is_empty()
	return false

static func try_build(build_type: String, pos: Vector2, owner_hero: Node2D, base_mgr: Node2D) -> bool:
	if not owner_hero or not base_mgr or not BaseDB.BUILDINGS.has(build_type):
		return false
	var cost = BaseDB.BUILDINGS[build_type]["cost"]
	if owner_hero.resources["wood"] < cost["wood"] or owner_hero.resources["stone"] < cost["stone"] or owner_hero.resources["gold"] < cost["gold"]:
		return false
	owner_hero.collect_resource("tree", -cost["wood"])
	owner_hero.collect_resource("stone", -cost["stone"])
	owner_hero.collect_resource("gold", -cost["gold"])
	base_mgr.build_structure(build_type, pos, false)
	return true
