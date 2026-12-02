extends RefCounted

const BUILDINGS: Dictionary = {
	# --- ДОМА ЛЮДЕЙ ---
	"town_hall": {
		"name": "Ратуша", "faction": "human", "w": 64.0, "h": 58.0, "roof": Color.ROYAL_BLUE,
		"desc": "Сердце деревни. Здесь хранится община и выдают жалование наемникам.",
		"action_text": "Собрать жалование (раз в день)", "action_id": "human_tax"
	},
	"barracks": {
		"name": "Казармы", "faction": "human", "w": 56.0, "h": 46.0, "roof": Color.CRIMSON,
		"desc": "Стойки с копьями и щитами. Можно сразу нанять бойца в отряд.",
		"action_text": "Нанять ополченца (4 Золота)", "action_id": "human_hire"
	},
	"tavern": {
		"name": "Таверна", "faction": "human", "w": 54.0, "h": 44.0, "roof": Color.DARK_ORANGE,
		"desc": "Теплый очаг, горячая похлебка и мягкие лавки для отдыха.",
		"action_text": "Отдохнуть и восстановить HP (1 Золото)", "action_id": "human_rest"
	},
	"human_forge": {
		"name": "Кузница", "faction": "human", "w": 52.0, "h": 44.0, "roof": Color.SLATE_GRAY,
		"desc": "Раскаленный горн и наковальня. Заточка оружия на +2 к урону.",
		"action_text": "Заточить меч +2 (3 Камня, 3 Золота)", "action_id": "human_forge"
	},
	# --- ДОМА ГОБЛИНОВ ---
	"goblin_chief_tent": {
		"name": "Шатер Вождя", "faction": "goblin", "w": 66.0, "h": 54.0, "roof": Color.DARK_RED,
		"desc": "Огромный шатер из шкур с черепами. В углу стоит сундук с награбленным.",
		"action_text": "Взломать сундук Вождя (+8 Золота)", "action_id": "goblin_loot_gold"
	},
	"goblin_armory": {
		"name": "Склад Трофеев", "faction": "goblin", "w": 52.0, "h": 42.0, "roof": Color.SADDLE_BROWN,
		"desc": "Гора ржавых клинков, бревен и горного камня.",
		"action_text": "Забрать стройматериалы (+5 Д, +4 Км)", "action_id": "goblin_loot_res"
	},
	"goblin_cookhouse": {
		"name": "Коптильня Орды", "faction": "goblin", "w": 50.0, "h": 40.0, "roof": Color.OLIVE_DRAB,
		"desc": "Над углями жарятся окорока. Отлично восстанавливает силы в походе.",
		"action_text": "Съесть жаркое (+60 HP)", "action_id": "goblin_eat"
	},
	# --- ДОМА МАГОВ ---
	"mage_spire": {
		"name": "Башня Архимага", "faction": "mage", "w": 58.0, "h": 72.0, "roof": Color.INDIGO,
		"desc": "Высокий шпиль с парящим кристаллом. Здесь делятся тайными знаниями.",
		"action_text": "Урок мудрости (+60 Опыта за 4 Золота)", "action_id": "mage_xp"
	},
	"alchemy_lab": {
		"name": "Алхимическая", "faction": "mage", "w": 52.0, "h": 44.0, "roof": Color.TEAL,
		"desc": "Кипящие колбы с целебными отварами.",
		"action_text": "Выпить эликсир жизни (Полное HP, 2 З)", "action_id": "mage_heal"
	},
	"rune_library": {
		"name": "Библиотека Рун", "faction": "mage", "w": 54.0, "h": 46.0, "roof": Color.MEDIUM_PURPLE,
		"desc": "Древние фолианты для зачарования оружия.",
		"action_text": "Руна Силы: +2 к Урону (5 Золота)", "action_id": "mage_enchant"
	}
}

const STRUCTURES: Dictionary = {
	"kingdom": {
		"title": "Деревня Королевства",
		"faction": "human",
		"hostile": false,
		"hp": 1200.0,
		"allowed_biomes": ["plains", "forest"],
		"min_dist": 20.0,
		"max_population": 10,
		"start_population": 6,
		"growth_rate": 1.2,
		"banner_colors": [Color.ROYAL_BLUE, Color.CRIMSON, Color.DARK_ORANGE],
		"names": ["Деревня Ясный Луг", "Поселение Озёрное", "Слобода Белый Камень"],
		"roles": ["farmer", "digger", "guard"],
		"buildings": [
			{"type": "town_hall", "offset": Vector2(0, -65)},
			{"type": "barracks", "offset": Vector2(-115, -45)},
			{"type": "tavern", "offset": Vector2(-110, 55)},
			{"type": "human_forge", "offset": Vector2(115, -45)}
		]
	},
	"goblin_stronghold": {
		"title": "Стойбище Гоблинов",
		"faction": "goblin",
		"hostile": true,
		"hp": 850.0,
		"loot_gold": 35,
		"loot_wood": 20,
		"loot_stone": 12,
		"allowed_biomes": ["swamp", "forest", "plains"],
		"min_dist": 24.0,
		"max_population": 12,
		"start_population": 6,
		"growth_rate": 1.5,
		"banner_colors": [Color.OLIVE_DRAB, Color.DARK_RED, Color.SADDLE_BROWN],
		"names": ["Стойбище Кривого Клыка", "Логово Гнилых Топей", "Клан Ржавого Топора"],
		"roles": ["scavenger", "digger", "brute_guard"],
		"buildings": [
			{"type": "goblin_chief_tent", "offset": Vector2(0, -65)},
			{"type": "goblin_armory", "offset": Vector2(-115, -35)},
			{"type": "goblin_cookhouse", "offset": Vector2(115, -35)}
		]
	},
	"mage_enclave": {
		"title": "Анклав Магов",
		"faction": "mage",
		"hostile": false,
		"hp": 900.0,
		"allowed_biomes": ["highlands", "forest", "swamp"],
		"min_dist": 26.0,
		"max_population": 7,
		"start_population": 5,
		"growth_rate": 0.9,
		"banner_colors": [Color.MEDIUM_PURPLE, Color.INDIGO, Color.DEEP_SKY_BLUE],
		"names": ["Башня Звёздного Пепла", "Обитель Тайных Рун", "Цитадель Лунного Кристалла"],
		"roles": ["alchemist", "scholar", "arcane_guard"],
		"buildings": [
			{"type": "mage_spire", "offset": Vector2(0, -65)},
			{"type": "alchemy_lab", "offset": Vector2(-115, -35)},
			{"type": "rune_library", "offset": Vector2(115, -35)}
		]
	}
}
