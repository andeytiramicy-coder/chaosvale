extends Node2D

var hero: CharacterBody2D
var world: Node2D
var step_cfg: Dictionary = {}
var aim_angle: float = 0.0
var elapsed: float = 0.0
var hit_targets: Array = []   # Защита от двойного урона за один взмах
var trail_pts: Array = []
var hit_buildings: bool = false

func setup(hero_node: CharacterBody2D, world_node: Node2D, aim_dir: Vector2, cfg: Dictionary):
	hero = hero_node
	world = world_node
	step_cfg = cfg
	aim_angle = aim_dir.angle()

func _physics_process(delta: float):
	if not is_instance_valid(hero):
		queue_free()
		return

	elapsed += delta
	var dur: float = step_cfg["duration"]
	var t = clampf(elapsed / dur, 0.0, 1.0)
	var eased = t * t * (3.0 - 2.0 * t)

	var sign_dir: float = step_cfg["swing_sign"]
	var arc: float = step_cfg["arc_rad"]
	var cur_ang = lerpf(aim_angle - arc * 0.5 * sign_dir, aim_angle + arc * 0.5 * sign_dir, eased)

	var dir = Vector2.from_angle(cur_ang)
	var hilt = hero.global_position + Vector2(0, -10) + dir * 12.0
	var tip = hilt + dir * step_cfg["blade_len"]

	trail_pts.append({"hilt": hilt, "tip": tip})
	if trail_pts.size() > 8:
		trail_pts.pop_front()

	# Регистрация попадания ТОЛЬКО в активной фазе взмаха (не на замахе и не на возврате)
	if t >= step_cfg["active_from"] and t <= step_cfg["active_to"]:
		_check_hits(hilt, tip, cur_ang)

	queue_redraw()
	if t >= 1.0:
		queue_free()

func _check_hits(hilt: Vector2, tip: Vector2, cur_ang: float):
	var is_finisher = (step_cfg["step"] == 3)
	var dmg = hero.attack_damage * step_cfg["dmg_mult"] * randf_range(0.92, 1.12)

	if hero.enemy_mgr:
		for i in range(hero.enemy_mgr.enemies.size() - 1, -1, -1):
			var e = hero.enemy_mgr.enemies[i]
			if e in hit_targets:
				continue
			var rad = 18.0 if e.get("type") == "orc" else 13.0
			if _seg_dist(e["pos"] + Vector2(0, -10), hilt, tip) <= rad + 4.0:
				hit_targets.append(e)
				var push = (e["pos"] - hero.global_position).normalized()
				if push == Vector2.ZERO: push = Vector2.from_angle(cur_ang)
				e["hp"] -= dmg
				if e.has("vel"):
					e["vel"] = push * step_cfg["knockback"]
					e["stun"] = step_cfg["stun"]
					e["hurt_flash"] = 0.14
				else:
					e["pos"] += push * 40.0
				var killed = e["hp"] <= 0.0
				if world and world.combat_fx:
					world.combat_fx.spawn_hit(e["pos"], push, dmg, is_finisher, killed)
				if hero.cam_ctrl:
					hero.cam_ctrl.add_shake(step_cfg["shake"])

	if not hit_buildings and world:
		hit_buildings = true
		if world.camp_mgr: world.camp_mgr.damage_camps_at(tip, dmg, hero)
		if world.structure_mgr: world.structure_mgr.damage_structures_at(tip, dmg)

func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab = b - a
	var l2 = ab.length_squared()
	if l2 < 0.0001: return p.distance_to(a)
	return p.distance_to(a + ab * clampf((p - a).dot(ab) / l2, 0.0, 1.0))

func _draw():
	if trail_pts.size() < 2: return
	var col: Color = step_cfg["color"]
	for i in range(1, trail_pts.size()):
		var a = float(i) / float(trail_pts.size())
		var p0 = trail_pts[i - 1]
		var p1 = trail_pts[i]
		draw_colored_polygon(PackedVector2Array([p0["hilt"], p0["tip"], p1["tip"], p1["hilt"]]), Color(col.r, col.g, col.b, a * 0.35))
		draw_line(p0["tip"], p1["tip"], Color(1, 1, 1, a * 0.9), 3.0)
