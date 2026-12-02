extends Node2D

const Painter = preload("res://2d/model_painter.gd")

var hero_ref: CharacterBody2D

func _process(_delta):
	if hero_ref:
		queue_redraw()

func _draw():
	if not hero_ref:
		return
		
	var is_moving = hero_ref.velocity.length() > 10.0
	var spd_ratio = 1.0 if is_moving else 0.0
	var bob = abs(sin(hero_ref.walk_time)) * 3.0 if is_moving else sin(hero_ref.walk_time) * 0.8
	var leg_swing = sin(hero_ref.walk_time) * 5.5 if is_moving else 0.0
	var f = hero_ref.facing_dir
	var a_lvl = hero_ref.gear.get("armor_lvl", 1)
	var s_lvl = hero_ref.gear.get("sword_lvl", 1)
	
	# 1. Мягкая эллиптическая тень на земле
	draw_set_transform(Vector2(4, 4), 0.0, Vector2(1.0, 0.48))
	draw_circle(Vector2.ZERO, 16.0, Color(0, 0, 0, 0.34))
	draw_set_transform(Vector2(0, -bob), 0.0, Vector2(f, 1.0))
	
	# 2. Развевающийся королевский плащ за спиной
	Painter.draw_cape(self, hero_ref.walk_time, spd_ratio, Color(0.68, 0.10, 0.14))
	
	# 3. Дальняя и ближняя ноги в сапогах
	var boot_col = Color(0.30, 0.33, 0.40) if a_lvl >= 2 else Color(0.36, 0.22, 0.11)
	Painter.draw_boot_leg(self, Vector2(-3, -9), Vector2(-4 - leg_swing * 1.1, -2), boot_col)
	Painter.draw_boot_leg(self, Vector2(3, -9), Vector2(4 + leg_swing * 1.1, -2), boot_col.lightened(0.08))
	
	# 4. Кираса рыцаря с золотой отделкой
	var plate_col = Color(0.48, 0.54, 0.64) if a_lvl >= 2 else Color(0.22, 0.36, 0.68)
	Painter.draw_armor_torso(self, 9.5, 7.5, -24.0, -9.0, plate_col, Color.GOLD)
	
	# Наплечник
	draw_circle(Vector2(-2, -22), 5.5, plate_col.lightened(0.15))
	draw_arc(Vector2(-2, -22), 5.5, 0, TAU, 16, Color(0.08, 0.07, 0.09), 1.5)
	
	# 5. Рыцарский шлем с забралом и алым плюмажем
	draw_circle(Vector2(0, -31), 8.2, Color(0.08, 0.07, 0.09))
	draw_circle(Vector2(0, -31), 7.0, Color(0.62, 0.66, 0.74))
	draw_rect(Rect2(1, -33, 6, 3.5), Color(0.12, 0.12, 0.16))
	draw_line(Vector2(2, -31.5), Vector2(6, -31.5), Color.GOLD, 1.2)
	var plume_wave = sin(hero_ref.walk_time * 1.3) * 2.0
	draw_colored_polygon(PackedVector2Array([
		Vector2(-2, -38), Vector2(-11, -36 + plume_wave), Vector2(-8, -31 + plume_wave)
	]), Color.CRIMSON)
	
	# 6. Щит с королевским крестом на левой руке
	draw_circle(Vector2(-7, -15), 7.5, Color(0.08, 0.07, 0.09))
	draw_circle(Vector2(-7, -15), 6.2, Color(0.18, 0.34, 0.66))
	draw_arc(Vector2(-7, -15), 6.2, 0, TAU, 16, Color.GOLD, 1.6)
	draw_line(Vector2(-7, -19), Vector2(-7, -11), Color.GOLD, 1.8)
	draw_line(Vector2(-11, -15), Vector2(-3, -15), Color.GOLD, 1.8)
	
	# 7. Правая рука со стальным мечом (анимация удара)
	var swing_ang = 0.0
	var is_swinging = (hero_ref.attack_timer > 0.0)
	if is_swinging:
		var t = clampf(1.0 - (hero_ref.attack_timer / 0.32), 0.0, 1.0)
		swing_ang = lerpf(-1.15, 1.45, t)
	else:
		swing_ang = -0.35 + sin(hero_ref.walk_time) * 0.08
		
	draw_set_transform(Vector2(7 * f, -17 - bob), swing_ang * f, Vector2(f, 1.0))
	Painter.draw_knight_sword(self, s_lvl, is_swinging)
	
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	
	if hero_ref.hp < hero_ref.max_hp:
		draw_rect(Rect2(-18, -48, 36, 5), Color(0.15, 0.02, 0.02))
		draw_rect(Rect2(-17, -47, 34.0 * clampf(hero_ref.hp / hero_ref.max_hp, 0.0, 1.0), 3), Color.LIME_GREEN)
