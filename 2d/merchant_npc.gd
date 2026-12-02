extends Node2D

var hero_ref: Node2D
var dialog_ui: Node2D

var anim_time = 0.0
var facing_dir = -1.0
var is_talking = false

func _process(delta):
	anim_time += delta * 4.0
	if hero_ref:
		facing_dir = 1.0 if hero_ref.global_position.x > global_position.x else -1.0
		var dist = global_position.distance_to(hero_ref.global_position)
		if dist < 85.0 and not is_talking:
			is_talking = true
			if dialog_ui:
				dialog_ui.open_dialog()
		elif dist >= 105.0 and is_talking:
			is_talking = false
			if dialog_ui:
				dialog_ui.close_dialog()
				
	queue_redraw()

func _draw():
	var bob = abs(sin(anim_time)) * 2.0
	draw_set_transform(Vector2(5, 4), 0.0, Vector2(1.0, 0.5))
	draw_circle(Vector2.ZERO, 15.0, Color(0, 0, 0, 0.3))
	draw_set_transform(Vector2(0, -bob), 0.0, Vector2(facing_dir, 1.0))
	
	draw_rect(Rect2(-8, -22, 16, 20), Color.DARK_GOLDENROD)
	draw_rect(Rect2(-9, -22, 18, 5), Color.GOLDENROD)
	draw_circle(Vector2(0, -28), 7.0, Color.PEACH_PUFF)
	draw_rect(Rect2(-12, -34, 24, 3), Color.SADDLE_BROWN)
	draw_rect(Rect2(-7, -40, 14, 6), Color.SADDLE_BROWN)
	
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_circle(Vector2(0, -50 - bob), 5.5, Color.GOLD)
	draw_arc(Vector2(0, -50 - bob), 5.5, 0, TAU, 12, Color.SADDLE_BROWN, 1.5)
