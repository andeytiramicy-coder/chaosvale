extends RefCounted

static func get_display_data(sel: Dictionary) -> Dictionary:
	var cat = sel.get("category", "hero")
	var ref = sel.get("ref")
	var out = {
		"title": "Неизвестно",
		"title_col": Color.WHITE,
		"stats": "",
		"ability": "",
		"hp": 100.0,
		"max_hp": 100.0,
		"upgrade_text": ""
	}
	if ref == null:
		return out
		
	if cat == "hero":
		out["title"] = "Рыцарь-Претендент (Ур.%d)" % ref.level
		out["title_col"] = Color.GOLD
		out["stats"] = "Урон: %d | Защита: %d | Скор: %d" % [int(ref.attack_damage), ref.armor, int(ref.move_speed)]
		out["ability"] = "Сил:%d Лов:%d Инт:%d Вын:%d | Репутация: %d" % [ref.stats["str"], ref.stats["agi"], ref.stats["int"], ref.stats["vit"], ref.reputation]
		out["hp"] = ref.hp
		out["max_hp"] = ref.max_hp
		
	elif cat == "worker" and ref is Dictionary:
		out["title"] = "%s — Инженер (Ур.%d)" % [ref.get("name", "Инженер"), ref.get("level", 1)]
		out["title_col"] = Color.LIGHT_SKY_BLUE
		out["stats"] = "Урон: %d | Скор: %d" % [int(ref.get("damage", 14)), int(ref.get("speed", 160))]
		out["ability"] = "Добывает ресурсы и возводит здания. Выдели и нажми [B] для стройки."
		out["hp"] = ref.get("hp", 100.0)
		out["max_hp"] = ref.get("max_hp", 100.0)
		out["upgrade_text"] = "Улучшить (%d З)" % (ref.get("level", 1) * 4)
		
	elif cat == "enemy" and ref is Dictionary:
		out["title"] = "Враг: %s" % str(ref.get("type", "Монстр")).capitalize()
		out["title_col"] = Color.ORANGE_RED
		out["stats"] = "Урон: %d | Скорость: %d" % [int(ref.get("damage", 12)), int(ref.get("speed", 120))]
		out["ability"] = "Агрессивный монстр пустошей."
		out["hp"] = ref.get("hp", 50.0)
		out["max_hp"] = ref.get("max_hp", 50.0)
		
	elif cat == "animal" and ref is Dictionary:
		out["title"] = "Зверь: %s" % str(ref.get("type", "Зверь")).capitalize()
		out["title_col"] = Color.PALE_GREEN
		out["stats"] = "Скорость: %d" % int(ref.get("speed", 130))
		out["ability"] = "Дикое животное. Можно поймать лассо [F]."
		out["hp"] = ref.get("hp", 40.0)
		out["max_hp"] = ref.get("max_hp", 40.0)
		
	elif cat == "inhabitant" and ref is Dictionary:
		var is_hostile = ref.get("hostile", false)
		var st = sel.get("struct", {})
		var fac_name = ref.get("faction", st.get("name", "Поселение") if st is Dictionary else "Поселение")
		out["title"] = "%s (%s)" % [ref.get("title", "Житель"), ref.get("role", "villager")]
		out["title_col"] = Color.ORANGE_RED if is_hostile else Color.GOLD
		out["stats"] = "Урон: %d | Фракция: %s (Ур.%d)" % [int(ref.get("damage", 10)), fac_name, int(ref.get("level", 1))]
		out["ability"] = "Подойди ближе и нажми [E], чтобы поговорить и узнать его историю жизни."
		out["hp"] = ref.get("hp", 80.0)
		out["max_hp"] = ref.get("max_hp", 80.0)
		
	return out
