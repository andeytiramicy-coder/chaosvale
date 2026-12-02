extends Node2D

var drops = []
var hero_ref: Node2D
var _had_drops: bool = false

func spawn_drop(type: String, amount: int, pos: Vector2):
	var pieces = min(amount, 8)
	var per_piece = int(ceil(float(amount) / float(pieces)))
	var left = amount
	
	for i in range(pieces):
		if left <= 0:
			break
		var val = min(per_piece, left)
		left -= val
		var angle = randf() * TAU
		var speed = randf_range(65.0, 155.0)
		drops.append({
			"type": type,
			"amount": val,
			"pos": pos,
			"vel": Vector2(cos(angle), sin(angle)) * speed,
			"z": 14.0,
			"vz": randf_range(120.0, 190.0),
			"age": 0.0
		})

func _process(delta: float):
	if drops.is_empty():
		if _had_drops:
			_had_drops = false
			queue_redraw()
		return
		
	_had_drops = true
	
	for i in range(drops.size() - 1, -1, -1):
		var d = drops[i]
		d["age"] += delta
		
		if d["z"] > 0.0 or d["vz"] > 0.0:
			d["pos"] += d["vel"] * delta
			d["vel"] = d["vel"].lerp(Vector2.ZERO, 6.0 * delta)
			d["z"] += d["vz"] * delta
			d["vz"] -= 520.0 * delta
			if d["z"] <= 0.0:
				d["z"] = 0.0
				if abs(d["vz"]) > 45.0:
					d["vz"] = -d["vz"] * 0.45
				else:
					d["vz"] = 0.0
					
		if hero_ref and d["age"] > 0.35:
			var dist = d["pos"].distance_to(hero_ref.global_position)
			if dist < 120.0:
				var pull_dir = (hero_ref.global_position - d["pos"]).normalized()
				d["pos"] += pull_dir * 350.0 * delta
				if dist < 24.0:
					hero_ref.collect_resource(d["type"], d["amount"])
					drops.remove_at(i)
					continue
					
		if hero_ref and d["pos"].distance_to(hero_ref.global_position) > 1200.0:
			drops.remove_at(i)
			
	queue_redraw()

func _draw():
	for d in drops:
		var p = d["pos"]
		var height_offset = Vector2(0, -d["z"] - abs(sin(d["age"] * 4.0)) * 2.0)
		var drop_pos = p + height_offset
		
		draw_circle(p + Vector2(2, 3), 5.5, Color(0, 0, 0, 0.35))
		
		if d["type"] == "gold":
			draw_circle(drop_pos, 6.0, Color(0.55, 0.35, 0.05))
			draw_circle(drop_pos, 4.8, Color(1.4, 1.15, 0.2))
			draw_circle(drop_pos + Vector2(-1.5, -1.5), 1.8, Color(1.6, 1.6, 1.2))
		elif d["type"] == "tree":
			draw_rect(Rect2(drop_pos.x - 8, drop_pos.y - 4, 16, 8), Color(0.25, 0.14, 0.06))
			draw_rect(Rect2(drop_pos.x - 7, drop_pos.y - 3, 14, 6), Color.SADDLE_BROWN)
			draw_circle(drop_pos + Vector2(6, 0), 3.0, Color.BURLYWOOD)
		elif d["type"] == "stone":
			draw_circle(drop_pos, 6.0, Color(0.22, 0.24, 0.28))
			draw_circle(drop_pos, 4.8, Color.GRAY)
			draw_circle(drop_pos + Vector2(-1.5, -1.5), 2.0, Color.LIGHT_GRAY)
