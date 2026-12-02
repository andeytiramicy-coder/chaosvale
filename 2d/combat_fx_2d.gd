extends Node2D

var sparks: Array = []
var rings: Array = []
var popups: Array = []
var ghosts: Array = []

func spawn_hit(pos: Vector2, push_dir: Vector2, dmg: float, is_heavy: bool, killed: bool):
	var dir = push_dir.normalized() if push_dir.length() > 0.01 else Vector2.RIGHT
	var cnt = 16 if (is_heavy or killed) else 8
	for _i in range(cnt):
		var v = dir.rotated(randf_range(-0.85, 0.85)) * randf_range(95.0, 270.0 if is_heavy else 175.0)
		sparks.append({
			"pos": pos + Vector2(0, -10), "vel": v,
			"col": Color.GOLD if is_heavy else Color(1.0, 0.45, 0.15),
			"size": 4.2 if is_heavy else 2.8, "life": 0.36, "max_life": 0.36
		})
	if is_heavy or killed:
		rings.append({
			"pos": pos + Vector2(0, -8), "rad": 10.0,
			"max_rad": 66.0 if killed else 48.0,
			"col": Color.CRIMSON if killed else Color.GOLD,
			"life": 0.26, "max_life": 0.26
		})
	popups.append({
		"pos": pos + Vector2(randf_range(-8, 8), -34),
		"vel": Vector2(randf_range(-16, 16), -68.0),
		"text": ("%d!" % int(round(dmg))) if is_heavy else str(int(round(dmg))),
		"col": Color.GOLD if is_heavy else Color.WHITE,
		"scale": 1.35 if is_heavy else 1.0, "life": 0.62, "max_life": 0.62
	})
	queue_redraw()

func spawn_dash_ghost(pos: Vector2, facing: float):
	ghosts.append({"pos": pos, "facing": facing, "life": 0.22, "max_life": 0.22})
	queue_redraw()

func _process(delta: float):
	if sparks.is_empty() and rings.is_empty() and popups.is_empty() and ghosts.is_empty():
		return
	for i in range(sparks.size() - 1, -1, -1):
		sparks[i]["life"] -= delta
		sparks[i]["pos"] += sparks[i]["vel"] * delta
		sparks[i]["vel"] = sparks[i]["vel"].lerp(Vector2.ZERO, 7.0 * delta)
		if sparks[i]["life"] <= 0.0: sparks.remove_at(i)
	for i in range(rings.size() - 1, -1, -1):
		rings[i]["life"] -= delta
		var t = 1.0 - (rings[i]["life"] / rings[i]["max_life"])
		rings[i]["rad"] = lerpf(8.0, rings[i]["max_rad"], t)
		if rings[i]["life"] <= 0.0: rings.remove_at(i)
	for i in range(popups.size() - 1, -1, -1):
		popups[i]["life"] -= delta
		popups[i]["pos"] += popups[i]["vel"] * delta
		if popups[i]["life"] <= 0.0: popups.remove_at(i)
	for i in range(ghosts.size() - 1, -1, -1):
		ghosts[i]["life"] -= delta
		if ghosts[i]["life"] <= 0.0: ghosts.remove_at(i)
	queue_redraw()

func _draw():
	for g in ghosts:
		var a = clampf(g["life"] / g["max_life"], 0.0, 1.0) * 0.45
		var p = g["pos"]
		draw_circle(p + Vector2(0, -18), 13.0, Color(0.35, 0.85, 1.0, a))
		draw_rect(Rect2(p.x - 8, p.y - 26, 16, 22), Color(0.25, 0.65, 1.0, a))
	for r in rings:
		var a = clampf(r["life"] / r["max_life"], 0.0, 1.0)
		var c = r["col"]
		draw_arc(r["pos"], r["rad"], 0.0, TAU, 24, Color(c.r, c.g, c.b, a), 3.0 * a)
	for sp in sparks:
		var a = clampf(sp["life"] / sp["max_life"], 0.0, 1.0)
		var c = sp["col"]
		draw_line(sp["pos"] - sp["vel"].normalized() * 6.0 * a, sp["pos"], Color(c.r, c.g, c.b, a), sp["size"])
	var font = ThemeDB.fallback_font
	for pop in popups:
		var a = clampf(pop["life"] / pop["max_life"], 0.0, 1.0)
		var c = pop["col"]
		var sz = int(15 * pop["scale"])
		draw_string(font, pop["pos"] + Vector2(1, 1), pop["text"], HORIZONTAL_ALIGNMENT_CENTER, 80, sz, Color(0, 0, 0, a))
		draw_string(font, pop["pos"], pop["text"], HORIZONTAL_ALIGNMENT_CENTER, 80, sz, Color(c.r, c.g, c.b, a))
