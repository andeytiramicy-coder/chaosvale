extends Control

var category: String = ""
var target_ref = null
var struct_ref = null
var anim_t: float = 0.0

func set_target(cat: String, ref, st = null):
	category = cat
	target_ref = ref
	struct_ref = st
	queue_redraw()

func _process(delta: float):
	if target_ref != null:
		anim_t += delta * 4.0
		queue_redraw()

func _draw():
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.07, 0.11))
	draw_rect(Rect2(Vector2(2, 2), size - Vector2(4, 4)), Color(0.10, 0.15, 0.24))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.75, 0.58, 0.22), false, 2.0)
	
	if target_ref == null:
		return
		
	var cx = size.x * 0.5
	var cy = size.y * 0.62 + sin(anim_t) * 2.0
	var out = Color(0.07, 0.06, 0.09)
	
	match category:
		"hero":
			# Королевский плащ, кираса, рыцарский шлем с забралом и плюмажем
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 32, cy + 32), Vector2(cx - 24, cy - 8), Vector2(cx + 24, cy - 8), Vector2(cx + 32, cy + 32)]), Color(0.65, 0.10, 0.14))
			draw_rect(Rect2(cx - 23, cy - 3, 46, 36), out)
			draw_rect(Rect2(cx - 21, cy - 1, 42, 33), Color(0.45, 0.52, 0.64))
			draw_line(Vector2(cx - 21, cy + 2), Vector2(cx + 21, cy + 2), Color.GOLD, 3.0)
			# Шлем
			draw_circle(Vector2(cx, cy - 22), 18.0, out)
			draw_circle(Vector2(cx, cy - 22), 16.0, Color(0.62, 0.66, 0.74))
			draw_rect(Rect2(cx - 11, cy - 25, 22, 6), Color(0.12, 0.12, 0.16))
			draw_line(Vector2(cx - 10, cy - 22), Vector2(cx + 10, cy - 22), Color.GOLD, 1.5)
			draw_colored_polygon(PackedVector2Array([Vector2(cx - 4, cy - 38), Vector2(cx - 18, cy - 46), Vector2(cx + 6, cy - 42)]), Color.CRIMSON)
		"worker":
			var lvl = target_ref.get("level", 1)
			draw_rect(Rect2(cx - 23, cy - 3, 46, 36), out)
			draw_rect(Rect2(cx - 21, cy - 1, 42, 33), Color(0.18, 0.50, 0.26) if lvl >= 2 else Color(0.22, 0.44, 0.58))
			draw_rect(Rect2(cx - 12, cy + 4, 24, 28), Color(0.55, 0.34, 0.15))
			draw_circle(Vector2(cx, cy - 21), 16.5, out)
			draw_circle(Vector2(cx, cy - 21), 14.5, Color.PEACH_PUFF)
			draw_circle(Vector2(cx - 5, cy - 23), 2.5, out)
			draw_circle(Vector2(cx + 5, cy - 23), 2.5, out)
			var h_col = Color.GOLD if lvl >= 3 else Color(0.88, 0.65, 0.18)
			draw_arc(Vector2(cx, cy - 25), 15.5, PI, TAU, 18, out, 9.0)
			draw_arc(Vector2(cx, cy - 25), 15.0, PI, TAU, 18, h_col, 6.5)
			draw_rect(Rect2(cx - 18, cy - 26, 36, 4.5), h_col.darkened(0.15))
		"enemy":
			var m_type = target_ref.get("type", "goblin")
			draw_rect(Rect2(cx - 22, cy - 2, 44, 34), Color(0.35, 0.18, 0.12))
			var skin = Color.YELLOW_GREEN if m_type == "goblin" else (Color.OLIVE_DRAB if m_type == "orc" else (Color.LIGHT_STEEL_BLUE if m_type == "skeleton" else Color.MEDIUM_TURQUOISE))
			draw_circle(Vector2(cx, cy - 20), 17.5, out)
			draw_circle(Vector2(cx, cy - 20), 15.5, skin)
			draw_circle(Vector2(cx - 6, cy - 22), 3.0, Color.RED)
			draw_circle(Vector2(cx + 6, cy - 22), 3.0, Color.RED)
		"animal":
			var a_type = target_ref.get("type", "hare")
			var fur = Color.WHITE if a_type == "cow" else (Color.DARK_ORANGE if a_type == "fox" else (Color.DIM_GRAY if a_type == "wolf" else Color.LIGHT_GRAY))
			draw_circle(Vector2(cx, cy - 12), 19.0, out)
			draw_circle(Vector2(cx, cy - 12), 17.0, fur)
			draw_circle(Vector2(cx - 6, cy - 15), 2.5, out)
			draw_circle(Vector2(cx + 6, cy - 15), 2.5, out)
		"inhabitant":
			var f_col = struct_ref.get("banner_color", Color.GOLD) if struct_ref else Color.GOLD
			draw_rect(Rect2(cx - 21, cy - 2, 42, 34), f_col)
			draw_circle(Vector2(cx, cy - 20), 16.0, out)
			draw_circle(Vector2(cx, cy - 20), 14.0, Color.PEACH_PUFF)
