extends RefCounted

const BUILDINGS: Dictionary = {
	"fence": {
		"name": "Забор", "cost": {"wood": 1, "stone": 0, "gold": 0},
		"hp": 140.0, "build_speed": 0.45, "size": Vector2(32, 24),
		"tip": "Забор — 1 Дерево\nДеревянный частокол для защиты периметра."
	},
	"camp": {
		"name": "Костёр", "cost": {"wood": 2, "stone": 0, "gold": 1},
		"hp": 240.0, "build_speed": 0.38, "size": Vector2(36, 26),
		"tip": "Костёр — 2 Дерева, 1 Золото\nСогревает и лечит союзников рядом."
	},
	"tower": {
		"name": "Вышка", "cost": {"wood": 3, "stone": 0, "gold": 2},
		"hp": 340.0, "build_speed": 0.28, "size": Vector2(36, 54),
		"tip": "Вышка — 3 Дерева, 2 Золота\nАвтоматически обстреливает врагов."
	},
	"forge": {
		"name": "Кузница", "cost": {"wood": 4, "stone": 4, "gold": 2},
		"hp": 420.0, "build_speed": 0.24, "size": Vector2(54, 44),
		"tip": "Кузница — 4 Дерева, 4 Камня, 2 Золота\nЗаточка меча и укрепление брони."
	},
	"house": {
		"name": "Жилой дом", "cost": {"wood": 4, "stone": 2, "gold": 0},
		"hp": 320.0, "build_speed": 0.28, "size": Vector2(48, 44),
		"tip": "Жилой дом — 4 Дерева, 2 Камня\nДаёт +3 места в вашем отряде."
	},
	"tavern": {
		"name": "Харчевня", "cost": {"wood": 5, "stone": 3, "gold": 3},
		"hp": 380.0, "build_speed": 0.22, "size": Vector2(58, 48),
		"tip": "Харчевня — 5 Дерева, 3 Камня, 3 Золота\nПриносит +1 Золото каждые 15 сек и лечит отряд."
	},
	"barracks": {
		"name": "Казарма", "cost": {"wood": 6, "stone": 4, "gold": 4},
		"hp": 500.0, "build_speed": 0.20, "size": Vector2(64, 52),
		"tip": "Казарма — 6 Дерева, 4 Камня, 4 Золота\nТренировочный плац для найма солдат."
	},
	"castle": {
		"name": "Замок", "cost": {"wood": 12, "stone": 10, "gold": 10},
		"hp": 1500.0, "build_speed": 0.11, "size": Vector2(92, 82),
		"tip": "Замок (3 этапа) — 12 Дерева, 10 Камня, 10 Золота\nГлавная твердыня вашего Королевства!"
	}
}

const PAGE_1 = ["fence", "camp", "tower", "forge"]
const PAGE_2 = ["house", "tavern", "barracks", "castle"]
