extends Node2D

var hero_ref: CharacterBody2D
var draw_sword_anim: float = 0.0

func setup(hero: CharacterBody2D):
	hero_ref = hero
	z_index = -5
	global_position = Vector2(10, 6)
	hero_ref.global_position = Vector2(16, 0)
	hero_ref.facing_dir = 1.0
	hero_ref.is_talking = true
	
	hero_ref.resources = {"wood": 1000, "stone": 1000, "gold": 1000, "cows": 0, "lasso": 50}
	hero_ref._refresh_ui()
	if hero_ref.unit_mgr:
		hero_ref.unit_mgr.spawn_worker.call_deferred(Vector2(45, 25))
	
	if hero_ref.world:
		hero_ref.world.spawn_loot.call_deferred("gold", 2, Vector2(95, -24))
		hero_ref.world.spawn_loot.call_deferred("tree", 2, Vector2(135, 32))
		hero_ref.world.spawn_loot.call_deferred("gold", 3, Vector2(185, -18))
		
	await get_tree().process_frame
	await get_tree().process_frame
	if hero_ref and hero_ref.ui_mgr:
		hero_ref.ui_mgr.start_dialogue([
			{"who": "Рыцарь-Претендент (Берег Крушения)", "portrait": "hero", "text": "«Кхм... Голова раскалывается. Шторм разбил наш корабль в щепки об эти рифы...»"},
			{"who": "Рыцарь-Претендент (Берег Крушения)", "portrait": "hero", "text": "«Ни команды, ни припасов... Хорошо хоть клинок остался при мне. Пора вставать!»"},
			{"who": "Рыцарь-Претендент (Берег Крушения)", "portrait": "hero", "btn": "Достать меч! [Пробел]", "text": "«Соберу выброшенное на берег золото и доберусь до ближайшего поселения.»"}
		], _on_intro_finished)

func _on_intro_finished():
	draw_sword_anim = 0.65
	if hero_ref:
		hero_ref.attack_timer = 0.45

func _process(delta: float):
	if draw_sword_anim > 0.0:
		draw_sword_anim -= delta
		queue_redraw()

func _draw():
	draw_circle(Vector2(6, 4), 48.0, Color(0.72, 0.62, 0.42, 0.55))
	draw_set_transform(Vector2(-24, -14), -0.4, Vector2.ONE)
	draw_rect(Rect2(-34, -16, 52, 32), Color(0.35, 0.19, 0.08))
	draw_rect(Rect2(-30, -12, 44, 24), Color(0.20, 0.11, 0.04))
	draw_line(Vector2(-15, -14), Vector2(-15, 14), Color.SADDLE_BROWN, 3.0)
	draw_line(Vector2(2, -14), Vector2(2, 14), Color.SADDLE_BROWN, 3.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	
	draw_line(Vector2(-42, 24), Vector2(24, 38), Color.BURLYWOOD, 4.5)
	draw_colored_polygon(PackedVector2Array([Vector2(-32, 26), Vector2(8, 34), Vector2(-12, 52)]), Color(0.92, 0.90, 0.84, 0.88))
	draw_circle(Vector2(34, -22), 9.0, Color.SADDLE_BROWN)
	draw_rect(Rect2(-12, 18, 22, 6), Color.PERU)
	
	if draw_sword_anim > 0.0 and hero_ref:
		var p = hero_ref.global_position - global_position + Vector2(18, -16)
		var r = (0.65 - draw_sword_anim) * 75.0
		draw_arc(p, r, -0.8, 0.8, 16, Color(1.0, 0.9, 0.3, draw_sword_anim * 1.5), 3.0)
