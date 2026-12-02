extends Node2D

var anim_time = 0.0

func _process(delta):
	anim_time += delta * 5.0
	queue_redraw()

func _draw():
	draw_circle(Vector2.ZERO, 72.0, Color(0.32, 0.25, 0.16, 0.85))
	
	var t_pos = Vector2(-30, -14)
	draw_rect(Rect2(t_pos.x - 16, t_pos.y - 6, 48, 20), Color(0, 0, 0, 0.32))
	var tent_body = PackedVector2Array([
		t_pos + Vector2(-26, 10), t_pos + Vector2(0, -34), t_pos + Vector2(26, 10)
	])
	draw_colored_polygon(tent_body, Color.DARK_SLATE_BLUE)
	var tent_side = PackedVector2Array([
		t_pos + Vector2(0, -34), t_pos + Vector2(26, 10), t_pos + Vector2(5, 10)
	])
	draw_colored_polygon(tent_side, Color.SLATE_BLUE)
	draw_rect(Rect2(t_pos.x - 6, t_pos.y - 8, 12, 18), Color.BLACK)
	
	var f_pos = Vector2(6, 18)
	var flame = sin(anim_time * 2.5) * 1.5
	draw_rect(Rect2(f_pos.x - 14, f_pos.y - 2, 28, 6), Color.SADDLE_BROWN)
	draw_rect(Rect2(f_pos.x - 3, f_pos.y - 12, 6, 26), Color.SADDLE_BROWN)
	draw_circle(f_pos + Vector2(0, -3), 9.0 + flame, Color.ORANGE_RED)
	draw_circle(f_pos + Vector2(0, -5), 5.0, Color.YELLOW)
