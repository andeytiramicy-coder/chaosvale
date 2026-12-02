extends Control

var kind: String = ""

func setup(b_kind: String, _c_text: String = ""):
	kind = b_kind
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2.ZERO
	size = Vector2(128, 38)
	queue_redraw()

func _draw():
	if kind == "": return
	var cx = size.x * 0.5
	var cy = size.y * 0.5
	
	match kind:
		"fence":
			draw_rect(Rect2(cx - 18, cy - 5, 36, 4), Color(0.65, 0.42, 0.18))
			draw_rect(Rect2(cx - 18, cy + 3, 36, 4), Color(0.55, 0.34, 0.14))
			for px in [-13.0, 0.0, 13.0]:
				draw_rect(Rect2(cx + px - 2.5, cy - 11, 5, 22), Color(0.78, 0.52, 0.24))
		"camp":
			draw_line(Vector2(cx - 14, cy + 10), Vector2(cx + 14, cy + 3), Color.SADDLE_BROWN, 3.5)
			draw_line(Vector2(cx - 14, cy + 3), Vector2(cx + 14, cy + 10), Color.SADDLE_BROWN, 3.5)
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 9, cy + 6), Vector2(cx, cy - 13), Vector2(cx + 9, cy + 6)]), Color.ORANGE_RED)
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 4.5, cy + 6), Vector2(cx, cy - 6), Vector2(cx + 4.5, cy + 6)]), Color.YELLOW)
		"tower":
			draw_rect(Rect2(cx - 10, cy - 6, 20, 18), Color.LIGHT_SLATE_GRAY)
			draw_rect(Rect2(cx - 13, cy - 10, 26, 5), Color.SLATE_GRAY)
			draw_rect(Rect2(cx - 2.5, cy - 1, 5, 7), Color(0.12, 0.14, 0.18))
		"forge":
			draw_rect(Rect2(cx - 16, cy - 4, 32, 16), Color(0.32, 0.28, 0.28))
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 20, cy - 4), Vector2(cx, cy - 14), Vector2(cx + 20, cy - 4)]), Color(0.75, 0.22, 0.14))
			draw_circle(Vector2(cx - 7, cy + 5), 5.0, Color.ORANGE)
			draw_rect(Rect2(cx + 3, cy + 3, 10, 5), Color.LIGHT_GRAY)
		"house":
			draw_rect(Rect2(cx - 14, cy - 3, 28, 15), Color.BURLYWOOD)
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 18, cy - 3), Vector2(cx, cy - 14), Vector2(cx + 18, cy - 3)]), Color.ROYAL_BLUE)
			draw_rect(Rect2(cx - 3, cy + 3, 6, 9), Color.SADDLE_BROWN)
		"tavern":
			draw_rect(Rect2(cx - 18, cy - 3, 36, 15), Color(0.68, 0.45, 0.24))
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 21, cy - 3), Vector2(cx, cy - 14), Vector2(cx + 21, cy - 3)]), Color.DARK_ORANGE)
			draw_circle(Vector2(cx + 9, cy - 11), 4.0, Color.GOLD)
		"barracks":
			draw_rect(Rect2(cx - 18, cy - 4, 36, 16), Color.SLATE_GRAY)
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 21, cy - 4), Vector2(cx, cy - 14), Vector2(cx + 21, cy - 4)]), Color.CRIMSON)
			draw_line(Vector2(cx - 6, cy + 10), Vector2(cx + 6, cy - 2), Color.WHITE, 2.0)
			draw_line(Vector2(cx + 6, cy + 10), Vector2(cx - 6, cy - 2), Color.WHITE, 2.0)
		"castle":
			draw_rect(Rect2(cx - 20, cy - 4, 40, 16), Color.LIGHT_SLATE_GRAY)
			draw_rect(Rect2(cx - 24, cy - 11, 9, 23), Color.SLATE_GRAY)
			draw_rect(Rect2(cx + 15, cy - 11, 9, 23), Color.SLATE_GRAY)
			draw_rect(Rect2(cx - 5, cy + 2, 10, 10), Color(0.22, 0.12, 0.05))
			draw_line(Vector2(cx, cy - 4), Vector2(cx, cy - 15), Color.GOLD, 2.0)
