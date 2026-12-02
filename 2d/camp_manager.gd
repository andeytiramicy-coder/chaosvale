extends Node2D

const CampVisualsScript = preload("res://2d/camp_visuals.gd")

var camps = {} # Ключ: Vector2i(wx, wy), Значение: {"type": "small"/"big", "hp": float, "max_hp": float, "timer": float}
var world_ref: Node2D
var visuals: Node2D

func setup(world: Node2D):
	world_ref = world
	visuals = Node2D.new()
	visuals.set_script(CampVisualsScript)
	visuals.camp_mgr = self
	visuals.world_ref = world_ref
	visuals.z_index = -2
	add_child(visuals)

func try_spawn_in_cell(cell: Vector2i, h: float, dist_from_start: float) -> bool:
	if camps.size() >= 4 or dist_from_start <= 18.0:
		return false
	if h >= -0.05 and h < 0.35 and randf() < 0.003:
		if randf() < 0.3:
			camps[cell] = {"type": "big", "hp": 450.0, "max_hp": 450.0, "timer": 5.0}
		else:
			camps[cell] = {"type": "small", "hp": 150.0, "max_hp": 150.0, "timer": 5.0}
		if visuals: visuals.queue_redraw()
		return true
	return false

func has_camp(cell: Vector2i) -> bool:
	return camps.has(cell)

func is_near_any_camp(cell: Vector2i) -> bool:
	for c in camps.keys():
		if abs(c.x - cell.x) <= 2 and abs(c.y - cell.y) <= 2:
			return true
	return false

func damage_camps_at(hit_center: Vector2, damage: float, owner_hero: Node2D) -> bool:
	var hit_any = false
	for cell in camps.keys():
		var camp_pos = Vector2(cell.x * world_ref.tile_size + 16, cell.y * world_ref.tile_size + 16)
		var is_big = camps[cell]["type"] == "big"
		var camp_rad = 120.0 if is_big else 95.0
		if camp_pos.distance_to(hit_center) <= camp_rad:
			camps[cell]["hp"] -= damage
			hit_any = true
			if camps[cell]["hp"] <= 0.0:
				camps.erase(cell)
				# Высыпаем фонтан монет и бревен прямо на место разрушенного лагеря!
				if world_ref and world_ref.has_method("spawn_loot"):
					world_ref.spawn_loot("gold", 25 if is_big else 8, camp_pos)
					world_ref.spawn_loot("tree", 15 if is_big else 4, camp_pos)
				elif owner_hero:
					owner_hero.collect_resource("gold", 25 if is_big else 8)
					owner_hero.collect_resource("wood", 15 if is_big else 4)
			if visuals: visuals.queue_redraw()
	return hit_any

func remove_camp(cell: Vector2i):
	if camps.erase(cell) and visuals:
		visuals.queue_redraw()
