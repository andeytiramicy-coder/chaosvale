extends RefCounted

const PortraitScript = preload("res://2d/portrait_renderer.gd")
const ThemeHelper = preload("res://2d/hud_theme.gd")
const BuildIconScript = preload("res://2d/build_icon.gd")
const InfoHelper = preload("res://2d/unit_info_helper.gd")
const BaseDB = preload("res://2d/base_db.gd")

static func build_hud(owner: Control, hero_ref: Node2D, click_cb: Callable) -> Dictionary:
	var s = owner.get_viewport().get_visible_rect().size
	var pw = 716.0
	var ph = 158.0
	
	var hud = Panel.new()
	hud.size = Vector2(pw, ph)
	hud.position = Vector2((s.x - pw) * 0.5, s.y - ph - 8.0)
	hud.mouse_filter = Control.MOUSE_FILTER_STOP
	hud.add_theme_stylebox_override("panel", ThemeHelper.panel_style())
	owner.add_child(hud)
	
	# Полоска ОПЫТА над портретом
	var xp_bg = ColorRect.new()
	xp_bg.color = Color(0.14, 0.08, 0.22)
	xp_bg.position = Vector2(14, 10)
	xp_bg.size = Vector2(96, 6)
	hud.add_child(xp_bg)
	
	var xp_fill = ColorRect.new()
	xp_fill.color = Color(0.68, 0.32, 0.96)
	xp_fill.position = Vector2(14, 10)
	xp_fill.size = Vector2(0, 6)
	hud.add_child(xp_fill)
	
	# Портрет
	var portrait = Control.new()
	portrait.set_script(PortraitScript)
	portrait.position = Vector2(14, 18)
	portrait.size = Vector2(96, 86)
	hud.add_child(portrait)
	
	# Полоска ЗДОРОВЬЯ (HP)
	var hp_bg = ColorRect.new()
	hp_bg.color = Color(0.18, 0.04, 0.04)
	hp_bg.position = Vector2(14, 108)
	hp_bg.size = Vector2(96, 18)
	hud.add_child(hp_bg)
	
	var hp_fill = ColorRect.new()
	hp_fill.color = Color(0.18, 0.78, 0.24)
	hp_fill.position = Vector2(15, 109)
	hp_fill.size = Vector2(94, 16)
	hud.add_child(hp_fill)
	
	var hp_lbl = ThemeHelper.make_lbl(hud, Vector2(14, 108), 11, Color.WHITE)
	hp_lbl.size = Vector2(96, 18)
	hp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	# Полоска МАНЫ (MP) под HP
	var mp_bg = ColorRect.new()
	mp_bg.color = Color(0.04, 0.09, 0.24)
	mp_bg.position = Vector2(14, 129)
	mp_bg.size = Vector2(96, 18)
	hud.add_child(mp_bg)
	
	var mp_fill = ColorRect.new()
	mp_fill.color = Color(0.16, 0.48, 0.96)
	mp_fill.position = Vector2(15, 130)
	mp_fill.size = Vector2(94, 16)
	hud.add_child(mp_fill)
	
	var mp_lbl = ThemeHelper.make_lbl(hud, Vector2(14, 129), 11, Color.WHITE)
	mp_lbl.size = Vector2(96, 18)
	mp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	# Центральный блок статов
	var info_bg = Panel.new()
	info_bg.position = Vector2(120, 10)
	info_bg.size = Vector2(312, 138)
	info_bg.add_theme_stylebox_override("panel", ThemeHelper.inner_box_style())
	hud.add_child(info_bg)
	
	var title_lbl = ThemeHelper.make_lbl(hud, Vector2(130, 14), 15, Color.GOLD)
	var dmg_lbl = ThemeHelper.make_lbl(hud, Vector2(130, 38), 13, Color(1.0, 0.72, 0.45))
	var arm_lbl = ThemeHelper.make_lbl(hud, Vector2(280, 38), 13, Color(0.65, 0.85, 1.0))
	var spd_lbl = ThemeHelper.make_lbl(hud, Vector2(130, 58), 13, Color(0.65, 1.0, 0.75))
	var attr_lbl = ThemeHelper.make_lbl(hud, Vector2(280, 58), 13, Color(0.92, 0.82, 1.0))
	
	var desc_lbl = ThemeHelper.make_lbl(hud, Vector2(130, 82), 12, Color(0.82, 0.86, 0.92))
	desc_lbl.size = Vector2(292, 60)
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	
	var gx = 442.0
	var positions = [
		Vector2(gx, 12), Vector2(gx + 134, 12),
		Vector2(gx, 58), Vector2(gx + 134, 58),
		Vector2(gx, 104), Vector2(gx + 134, 104)
	]
	var buttons: Array[Button] = []
	var icons: Array[Control] = []
	for idx in range(6):
		var slot_num = idx + 1
		var btn = ThemeHelper.make_cmd_btn(hud, positions[idx], Vector2(128, 40), func(): click_cb.call(slot_num))
		var ic = Control.new()
		ic.set_script(BuildIconScript)
		btn.add_child(ic)
		buttons.append(btn)
		icons.append(ic)
		
	return {
		"hud": hud, "portrait": portrait,
		"xp_fill": xp_fill, "hp_fill": hp_fill, "hp_lbl": hp_lbl,
		"mp_fill": mp_fill, "mp_lbl": mp_lbl,
		"title": title_lbl, "dmg": dmg_lbl, "arm": arm_lbl,
		"spd": spd_lbl, "attr": attr_lbl, "desc": desc_lbl,
		"buttons": buttons, "icons": icons
	}

static func update_live_stats(ui: Dictionary, sel: Dictionary, hero_ref: Node2D):
	var cat = sel["category"]
	var data = InfoHelper.get_display_data(sel)
	ui["title"].text = data["title"]
	ui["title"].add_theme_color_override("font_color", data["title_col"])
	
	var ratio = clampf(data["hp"] / max(1.0, data["max_hp"]), 0.0, 1.0)
	ui["hp_fill"].size.x = 94.0 * ratio
	ui["hp_lbl"].text = "%d / %d" % [int(data["hp"]), int(data["max_hp"])]
	
	if cat == "hero" and hero_ref:
		ui["xp_fill"].size.x = 96.0 * clampf(float(hero_ref.xp) / max(1.0, float(hero_ref.max_xp)), 0.0, 1.0)
		ui["mp_fill"].size.x = 94.0 * clampf(hero_ref.mp / max(1.0, hero_ref.max_mp), 0.0, 1.0)
		ui["mp_lbl"].text = "%d / %d" % [int(hero_ref.mp), int(hero_ref.max_mp)]
		ui["dmg"].text = "Урон: %d" % int(hero_ref.attack_damage)
		ui["arm"].text = "Защита: %d" % hero_ref.armor
		ui["spd"].text = "Скорость: %d" % int(hero_ref.move_speed)
		ui["attr"].text = "Сил:%d Лов:%d Инт:%d" % [hero_ref.stats["str"], hero_ref.stats["agi"], hero_ref.stats["int"]]
		ui["desc"].text = "Опыт: %d/%d  |  Репутация: %d\nРывок тратит 15 маны и даёт неуязвимость." % [hero_ref.xp, hero_ref.max_xp, hero_ref.reputation]
	else:
		var ref = sel["ref"]
		var bag_cnt = (ref["bag"]["wood"] + ref["bag"]["stone"] + ref["bag"]["gold"]) if ref.has("bag") else 0
		var bag_cap = ref.get("bag_cap", 0)
		ui["xp_fill"].size.x = 96.0 * clampf(float(bag_cnt) / max(1.0, float(bag_cap)), 0.0, 1.0) if bag_cap > 0 else 0.0
		ui["mp_fill"].size.x = 94.0 if cat == "worker" else 0.0
		ui["mp_lbl"].text = "Рюкзак %d/%d" % [bag_cnt, bag_cap] if bag_cap > 0 else "—"
		ui["dmg"].text = "Урон: %d" % int(ref.get("damage", 0))
		ui["arm"].text = "Защита: %d" % int(ref.get("level", 1))
		ui["spd"].text = "Скорость: %d" % int(ref.get("speed", 0))
		ui["attr"].text = "Уровень: %d" % int(ref.get("level", 1))
		ui["desc"].text = data["ability"]

static func rebuild_buttons(ui: Dictionary, sel: Dictionary, hero_ref: Node2D, build_page: int):
	var cat = sel["category"]
	var data = InfoHelper.get_display_data(sel)
	var auto_on = hero_ref.auto_attack_enabled if hero_ref else true
	var btns = ui["buttons"]
	var ics = ui["icons"]
	
	for i in range(6):
		btns[i].visible = false
		btns[i].text = ""
		btns[i].tooltip_text = ""
		btns[i].add_theme_color_override("font_color", Color.WHITE)
		ics[i].visible = false
		
	if cat == "hero":
		_txt(btns[0], "Автоатака: ВКЛ" if auto_on else "Автоатака: ВЫКЛ", Color(0.55, 1.0, 0.55) if auto_on else Color(1.0, 0.55, 0.55))
		_txt(btns[1], "[S] Стоп", Color.WHITE)
		_txt(btns[2], "[Shift] Рывок (15М)", Color.CYAN)
		_txt(btns[3], "[F] Лассо", Color.WHITE)
		var pts = hero_ref.stats["points"]
		_txt(btns[5], "[C] Статы (+%d)" % pts if pts > 0 else "[C] Статы", Color.LIME_GREEN if pts > 0 else Color.WHITE)
	elif cat == "worker":
		if build_page == 0:
			_txt(btns[0], "Автоатака: ВКЛ" if auto_on else "Автоатака: ВЫКЛ", Color(0.55, 1.0, 0.55) if auto_on else Color(1.0, 0.55, 0.55))
			_txt(btns[1], "[S] Стоп", Color.WHITE)
			_txt(btns[2], "[B] Строить", Color.GOLD)
			_txt(btns[5], data["upgrade_text"], Color.WHITE)
		else:
			var list = BaseDB.PAGE_1 if build_page == 1 else BaseDB.PAGE_2
			for i in range(4):
				btns[i].visible = true
				btns[i].tooltip_text = BaseDB.BUILDINGS[list[i]]["tip"]
				ics[i].visible = true
				ics[i].setup(list[i])
			_txt(btns[4], "Постройки 2 ->" if build_page == 1 else "<- Постройки 1", Color.CYAN)
			_txt(btns[5], "<- Назад", Color.ORANGE)

static func _txt(btn: Button, text: String, col: Color):
	btn.visible = true
	btn.text = text
	btn.add_theme_color_override("font_color", col)
