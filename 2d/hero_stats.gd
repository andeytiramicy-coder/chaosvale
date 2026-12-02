extends RefCounted

static func create_default() -> Dictionary:
	return {
		"str": 1,
		"agi": 1,
		"int": 1,
		"vit": 1,
		"points": 2
	}

static func recalculate(hero: CharacterBody2D):
	if not hero:
		return
	var s = hero.stats
	var sw_lvl = hero.gear.get("sword_lvl", 1)
	var ar_lvl = hero.gear.get("armor_lvl", 1)
	
	var prev_max_hp = hero.max_hp
	hero.max_hp = 95.0 + s["vit"] * 20.0 + (ar_lvl - 1) * 25.0
	if hero.max_hp > prev_max_hp:
		hero.hp += (hero.max_hp - prev_max_hp)
	hero.hp = min(hero.hp, hero.max_hp)
	
	var prev_max_mp = hero.max_mp
	hero.max_mp = 80.0 + s["int"] * 20.0
	if hero.max_mp > prev_max_mp:
		hero.mp += (hero.max_mp - prev_max_mp)
	hero.mp = min(hero.mp, hero.max_mp)
	
	hero.attack_damage = 16.0 + s["str"] * 5.0 + (sw_lvl - 1) * 8.0
	hero.move_speed = 255.0 + s["agi"] * 12.0
	hero.attack_cooldown_max = max(0.16, 0.38 - s["agi"] * 0.015)
	hero.armor = ar_lvl + int(s["agi"] / 3)
	hero.xp_mult = 1.0 + (s["int"] - 1) * 0.12
