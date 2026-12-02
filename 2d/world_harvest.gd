extends RefCounted

static func try_harvest(world: Node2D, hit_pos: Vector2, has_axe: bool, has_pickaxe: bool, drop_physical: bool = true, hit_dir: float = 1.0) -> Dictionary:
	var ts = world.tile_size
	var cx = int(floor(hit_pos.x / ts))
	var cy = int(floor(hit_pos.y / ts))
	var bonus = world.hero.gather_bonus if world.hero else 0
	
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			var cell = Vector2i(cx + dx, cy + dy)
			if not world.world_objects.has(cell):
				continue
			var obj = world.world_objects[cell]
			var is_wood = (obj in ["tree", "pine", "cactus"])
			var is_mineral = (obj in ["gold", "stone"])
			if (is_wood and not has_axe) or (is_mineral and not has_pickaxe):
				continue
				
			var drop_pos = Vector2(cell.x * ts + 16, cell.y * ts + 16)
			var max_hits = 4 if is_mineral else 3
			if not world.object_hp.has(cell):
				world.object_hp[cell] = max_hits
				
			world.object_hp[cell] -= 1
			if world.harvest_fx:
				world.harvest_fx.on_hit(cell, drop_pos, obj, hit_dir)
			if world.obj_visuals:
				world.obj_visuals.queue_redraw()
				
			if world.object_hp[cell] > 0:
				return {"status": "hit"}
				
			var res = {}
			if is_wood:
				res = {"status": "done", "type": "wood", "amount": (1 if obj == "cactus" else 2) + bonus}
				if drop_physical: world.spawn_loot("tree", res["amount"], drop_pos)
			elif obj == "gold":
				res = {"status": "done", "type": "gold", "amount": 2 + bonus}
				if drop_physical: world.spawn_loot("gold", res["amount"], drop_pos)
			elif obj == "stone":
				res = {"status": "done", "type": "stone", "amount": 2 + bonus}
				if drop_physical: world.spawn_loot("stone", res["amount"], drop_pos)
				
			if world.harvest_fx:
				world.harvest_fx.on_felled(drop_pos, obj, hit_dir)
			world.world_objects.erase(cell)
			world.object_hp.erase(cell)
			if world.obj_visuals:
				world.obj_visuals.queue_redraw()
			return res
	return {}
