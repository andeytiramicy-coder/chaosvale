extends Control

const StatsHelper = preload("res://2d/hero_stats.gd")
const ThemeHelper = preload("res://2d/hud_theme.gd")

var hero_ref: CharacterBody2D
var panel: Panel
var pts_lbl: Label
var val_labels: Dictionary = {}
var plus_btns: Dictionary = {}

const STAT_LIST = [
	{"key": "str", "name": "Сила", "desc": "+5 к урону меча"},
	{"key": "agi", "name": "Ловкость", "desc": "+12 скорость, +защита"},
	{"key": "int", "name": "Интеллект", "desc": "+20 мана, +12% опыт"},
	{"key": "vit", "name": "Выносливость", "desc": "+20 HP и реген"}
]

func setup(hero: CharacterBody2D):
	hero_ref = hero
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	
	await get_tree().process_frame
	var s = get_viewport().get_visible_rect().size
	var pw = 360.0
	var ph = 290.0
	
	panel = Panel.new()
	panel.size = Vector2(pw, ph)
	panel.position = Vector2((s.x - pw) * 0.5, (s.y - ph) * 0.5 - 40.0)
	panel.add_theme_stylebox_override("panel", ThemeHelper.panel_style())
	add_child(panel)
	
	var title = ThemeHelper.make_lbl(panel, Vector2(16, 12), 16, Color.GOLD)
	title.text = "Характеристики Героя"
	
	var close_btn = ThemeHelper.make_cmd_btn(panel, Vector2(pw - 38, 10), Vector2(28, 26), func(): visible = false)
	close_btn.text = "X"
	
	pts_lbl = ThemeHelper.make_lbl(panel, Vector2(16, 40), 14, Color.LIME_GREEN)
	
	for i in range(STAT_LIST.size()):
		var item = STAT_LIST[i]
		var k = item["key"]
		var y = 74.0 + i * 48.0
		
		var name_l = ThemeHelper.make_lbl(panel, Vector2(16, y), 14, Color.WHITE)
		name_l.text = "%s (%s)" % [item["name"], item["desc"]]
		
		var v_lbl = ThemeHelper.make_lbl(panel, Vector2(pw - 86, y), 15, Color.CYAN)
		val_labels[k] = v_lbl
		
		var btn = ThemeHelper.make_cmd_btn(panel, Vector2(pw - 48, y - 4), Vector2(32, 28), func(): _add_stat(k))
		btn.text = "+"
		plus_btns[k] = btn

func toggle():
	visible = !visible
	if visible:
		_refresh()

func _add_stat(stat_key: String):
	if not hero_ref:
		return
	if hero_ref.stats.get("points", 0) <= 0:
		return
	hero_ref.stats["points"] -= 1
	hero_ref.stats[stat_key] = hero_ref.stats.get(stat_key, 1) + 1
	StatsHelper.recalculate(hero_ref)
	_refresh()

func _refresh():
	if not hero_ref:
		return
	var pts = hero_ref.stats.get("points", 0)
	pts_lbl.text = "Свободных очков: %d" % pts
	for item in STAT_LIST:
		var k = item["key"]
		val_labels[k].text = str(hero_ref.stats.get(k, 1))
		plus_btns[k].disabled = (pts <= 0)
