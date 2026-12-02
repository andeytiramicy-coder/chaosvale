extends Node2D

var world_ref: Node2D
var shakes: Dictionary = {}   # Vector2i -> float (таймер тряски узла при ударе)
var particles: Array = []     # Щепки дерева и каменные/золотые искры
var falling_trees: Array = [] # Падающие срубленные деревья

func on_hit(cell: Vector2i, pos: Vector2, obj_type: String, hit_dir: float):
	shakes[cell] = 0.28
	var col = Color(0.65, 0.42, 0.18)
	if obj_type == "stone": col = Color(0.75, 0.78, 0.85)
	elif obj_type == "gold": col = Color(1.0, 0.85, 0.15)
	elif obj_type == "cactus": col = Color(0.28, 0.65, 0.22)
	
	# Высекаем 6 щепок / искр в сторону удара
	for _i in range(6):
		particles.append({
			"pos": pos + Vector2(randf_range(-6, 6), randf_range(-16, -4)),
			"vel": Vector2(hit_dir * randf_range(35.0, 95.0) + randf_range(-25, 25), randf_range(-85.0, -35.0)),
			"col": col,
			"life": randf_range(0.28, 0.48),
			"max_life": 0.48
		})
	queue_redraw()

func on_felled(pos: Vector2, obj_type: String, fall_dir: float):
	if obj_type in ["tree", "pine", "cactus"]:
		falling_trees.append({
			"pos": pos,
			"type": obj_type,
			"dir": fall_dir if abs(fall_dir) > 0.1 else 1.0,
			"t": 0.0
		})
	queue_redraw()

func get_shake_offset(cell: Vector2i) -> Vector2:
	if not shakes.has(cell):
		return Vector2.ZERO
	var t = shakes[cell]
	return Vector2(sin(t * 75.0) * 4.5 * (t / 0.28), 0.0)

func _process(delta: float):
	var dirty = false
	for cell in shakes.keys():
		shakes[cell] -= delta
		dirty = true
		if shakes[cell] <= 0.0:
			shakes.erase(cell)
			
	for i in range(particles.size() - 1, -1, -1):
		var pt = particles[i]
		pt["life"] -= delta
		pt["vel"].y += 240.0 * delta
		pt["pos"] += pt["vel"] * delta
		dirty = true
		if pt["life"] <= 0.0:
			particles.remove_at(i)
			
	for i in range(falling_trees.size() - 1, -1, -1):
		var ft = falling_trees[i]
		ft["t"] += delta * 2.4
		dirty = true
		if ft["t"] >= 1.0:
			falling_trees.remove_at(i)
			
	if dirty:
		if world_ref and world_ref.obj_visuals:
			world_ref.obj_visuals.queue_redraw()
		queue_redraw()

func _draw():
	# 1. Падающие срубленные деревья
	for ft in falling_trees:
		var t = ft["t"]
		var ang = t * 1.45 * ft["dir"]
		var alpha = clampf(1.3 - t, 0.0, 1.0)
		draw_set_transform(ft["pos"], ang, Vector2.ONE)
		draw_rect(Rect2(-4, -36, 8, 36), Color(0.35, 0.20, 0.08, alpha))
		if ft["type"] == "pine":
			draw_colored_polygon(PackedVector2Array([Vector2(-18, -14), Vector2(0, -48), Vector2(18, -14)]), Color(0.10, 0.30, 0.14, alpha))
		else:
			draw_circle(Vector2(0, -34), 17.0, Color(0.16, 0.44, 0.14, alpha))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		
	# 2. Щепки и искры при ударе топором/киркой
	for pt in particles:
		var a = clampf(pt["life"] / pt["max_life"], 0.0, 1.0)
		var c = pt["col"]
		draw_rect(Rect2(pt["pos"] - Vector2(2, 2), Vector2(4, 4)), Color(c.r, c.g, c.b, a))
