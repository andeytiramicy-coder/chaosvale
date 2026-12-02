extends Node2D

const Baker = preload("res://2d/sprite_baker.gd")

var world_ref: Node2D

func _draw():
	if not world_ref or not world_ref.hero:
		return
		
	var cam_center = world_ref.hero.global_position
	var max_dx = 1450.0
	var max_dy = 950.0
	var ts = world_ref.tile_size
	var fx = world_ref.harvest_fx
	
	var m_tex = Baker.get_tex("mountain")
	for cell in world_ref.mountain_peaks.keys():
		var p = Vector2(cell.x * ts + 16, cell.y * ts + 16)
		if abs(p.x - cam_center.x) > max_dx or abs(p.y - cam_center.y) > max_dy:
			continue
		if m_tex:
			draw_texture(m_tex, p - Vector2(32, 48))
			
	for cell in world_ref.world_objects.keys():
		var p = Vector2(cell.x * ts + 16, cell.y * ts + 16)
		if abs(p.x - cam_center.x) > max_dx or abs(p.y - cam_center.y) > max_dy:
			continue
		var obj = world_ref.world_objects[cell]
		var tex = Baker.get_tex(obj)
		var shake = fx.get_shake_offset(cell) if fx else Vector2.ZERO
		if tex:
			draw_texture(tex, p + shake - Vector2(32, 48))
			
		# Если узел сейчас рубят/копают — показываем полоску его прочности!
		if world_ref.object_hp.has(cell):
			var cur = float(world_ref.object_hp[cell])
			var max_h = 4.0 if (obj in ["gold", "stone"]) else 3.0
			draw_rect(Rect2(p.x - 14, p.y - 46, 28, 4), Color.BLACK)
			draw_rect(Rect2(p.x - 13, p.y - 45, 26.0 * clampf(cur / max_h, 0.0, 1.0), 2), Color.GOLD)
