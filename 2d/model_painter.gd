extends RefCounted

# Рисует чёткую ногу в сапоге с подошвой, голенищем и контуром (без округлых "сосисок")
static func draw_boot_leg(canvas: Node2D, hip: Vector2, foot: Vector2, col: Color, outline: Color = Color(0.08, 0.07, 0.09)):
	var dir = (foot - hip).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2.DOWN
	var perp = Vector2(-dir.y, dir.x) * 2.4
	
	# Штанина / понож
	var leg_pts = PackedVector2Array([
		hip - perp, hip + perp,
		foot + perp * 0.9, foot - perp * 0.9
	])
	canvas.draw_colored_polygon(leg_pts, col)
	canvas.draw_polyline(leg_pts, outline, 1.4, true)
	
	# Ступня сапога, смотрящая вперёд (+X)
	var boot = PackedVector2Array([
		foot + Vector2(-2.5, -2.5),
		foot + Vector2(2.2, -2.5),
		foot + Vector2(5.2, 0.5),
		foot + Vector2(5.2, 2.5),
		foot + Vector2(-2.5, 2.5)
	])
	canvas.draw_colored_polygon(boot, col.darkened(0.18))
	canvas.draw_polyline(boot, outline, 1.4, true)

static func draw_armor_torso(canvas: Node2D, top_w: float, bot_w: float, top_y: float, bot_y: float, base_col: Color, trim_col: Color):
	var outline = Color(0.08, 0.07, 0.09)
	var pts_out = PackedVector2Array([
		Vector2(-top_w - 1.5, top_y - 1.5), Vector2(top_w + 1.5, top_y - 1.5),
		Vector2(bot_w + 1.5, bot_y + 1.5), Vector2(-bot_w - 1.5, bot_y + 1.5)
	])
	canvas.draw_colored_polygon(pts_out, outline)
	
	var pts = PackedVector2Array([
		Vector2(-top_w, top_y), Vector2(top_w, top_y),
		Vector2(bot_w, bot_y), Vector2(-bot_w, bot_y)
	])
	canvas.draw_colored_polygon(pts, base_col)
	
	var shade_pts = PackedVector2Array([
		Vector2(0, top_y), Vector2(top_w, top_y),
		Vector2(bot_w, bot_y), Vector2(0, bot_y)
	])
	canvas.draw_colored_polygon(shade_pts, base_col.darkened(0.18))
	canvas.draw_line(Vector2(-top_w + 2, top_y + 2), Vector2(top_w - 2, top_y + 2), trim_col, 2.2)
	canvas.draw_rect(Rect2(-bot_w, bot_y - 3.5, bot_w * 2.0, 3.5), trim_col)

static func draw_cape(canvas: Node2D, walk_phase: float, speed_ratio: float, col: Color):
	var flutter = sin(walk_phase * 1.4) * (3.0 + speed_ratio * 4.5)
	var pts = PackedVector2Array([
		Vector2(-4, -23),
		Vector2(-13 - speed_ratio * 4.0, -4 + flutter),
		Vector2(-2, -3 + flutter * 0.5)
	])
	canvas.draw_colored_polygon(pts, col.darkened(0.22))
	canvas.draw_polyline(pts, Color(0.08, 0.06, 0.10), 1.5, true)

static func draw_knight_sword(canvas: Node2D, lvl: int, is_swinging: bool):
	var blade_len = 22.0 + min(lvl - 1, 4) * 2.5
	var blade_col = Color(0.82, 0.86, 0.92) if lvl < 3 else Color(0.55, 0.90, 1.0)
	if lvl >= 5: blade_col = Color(1.0, 0.82, 0.30)
	
	canvas.draw_line(Vector2(-5, 0), Vector2(2, 0), Color(0.28, 0.14, 0.06), 3.5)
	canvas.draw_circle(Vector2(-6, 0), 2.5, Color.GOLD)
	canvas.draw_line(Vector2(2, -6), Vector2(2, 6), Color.GOLD, 3.0)
	
	var blade = PackedVector2Array([
		Vector2(3, -3.2), Vector2(3 + blade_len, -2.2),
		Vector2(8 + blade_len, 0),
		Vector2(3 + blade_len, 2.2), Vector2(3, 3.2)
	])
	canvas.draw_colored_polygon(blade, blade_col)
	canvas.draw_polyline(blade, Color(0.1, 0.12, 0.18), 1.3, true)
	canvas.draw_line(Vector2(4, -1.0), Vector2(5 + blade_len, 0), Color.WHITE, 1.4)
	
	if is_swinging:
		canvas.draw_arc(Vector2(0, 0), blade_len + 10.0, -0.7, 0.7, 14, Color(blade_col.r, blade_col.g, blade_col.b, 0.55), 4.0)
