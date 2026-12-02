extends Node2D

var camp_mgr: Node2D
var world_ref: Node2D

func _process(_delta):
	if camp_mgr and not camp_mgr.camps.is_empty():
		queue_redraw()

func _draw():
	if not camp_mgr or not world_ref:
		return
		
	for cell in camp_mgr.camps.keys():
		var camp = camp_mgr.camps[cell]
		var c = Vector2(cell.x * world_ref.tile_size + 16, cell.y * world_ref.tile_size + 16)
		
		if camp["type"] == "small":
			draw_circle(c, 28.0, Color(0.26, 0.20, 0.14, 0.9))
			draw_rect(Rect2(c.x - 10, c.y - 6, 38, 16), Color(0, 0, 0, 0.38))
			_draw_tent(c, 1.05)
			draw_circle(c + Vector2(-18, 12), 5.5, Color(1.3, 0.4, 0.1))
			draw_circle(c + Vector2(-18, 12), 2.5, Color(1.5, 1.4, 0.4))
			_draw_hp_bar(c + Vector2(0, -40), 42.0, camp["hp"], camp["max_hp"], Color.ORANGE)
		else:
			draw_circle(c, 54.0, Color(0.24, 0.17, 0.11, 0.92))
			_draw_tent(c + Vector2(-24, -10), 1.15)
			_draw_tent(c + Vector2(22, -4), 1.4)
			draw_rect(Rect2(c.x - 3, c.y - 48, 6, 50), Color(0.2, 0.2, 0.22))
			draw_rect(Rect2(c.x + 3, c.y - 46, 20, 13), Color.CRIMSON)
			draw_circle(c + Vector2(0, 18), 9.5, Color(1.4, 0.4, 0.1))
			draw_circle(c + Vector2(0, 18), 5.0, Color(1.6, 1.5, 0.5))
			_draw_hp_bar(c + Vector2(0, -58), 70.0, camp["hp"], camp["max_hp"], Color.CRIMSON)

func _draw_tent(pos: Vector2, sc: float):
	var p1 = pos + Vector2(-21, 7) * sc
	var p2 = pos + Vector2(0, -27) * sc
	var p3 = pos + Vector2(21, 7) * sc
	draw_colored_polygon(PackedVector2Array([p1, p2, p3]), Color.SADDLE_BROWN)
	draw_colored_polygon(PackedVector2Array([p2, p3, pos + Vector2(4, 7) * sc]), Color.PERU)
	draw_polyline(PackedVector2Array([p1, p2, p3, p1]), Color(0.18, 0.1, 0.05), 2.0)
	draw_rect(Rect2(pos.x - 4 * sc, pos.y - 5 * sc, 8 * sc, 11 * sc), Color.BLACK)

func _draw_hp_bar(pos: Vector2, w: float, hp: float, max_hp: float, col: Color):
	draw_rect(Rect2(pos.x - w / 2.0 - 1, pos.y - 1, w + 2, 7), Color.BLACK)
	draw_rect(Rect2(pos.x - w / 2.0, pos.y, w, 5), Color.DARK_RED)
	draw_rect(Rect2(pos.x - w / 2.0, pos.y, w * clamp(hp / max_hp, 0.0, 1.0), 5), col)
