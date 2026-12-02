extends RefCounted

const Pop = preload("res://2d/world_population.gd")

const JOBS = [
	"лесоруб", "кузнец", "охотник", "рыбак", "рудокоп",
	"пастух", "травник", "бывший стражник", "погонщик обоза", "плотник"
]

const DREAMS = [
	"накопить 100 золотых и открыть свою лавку в порту",
	"найти древний артефакт в пустошах и уйти на покой",
	"собрать отряд и выжечь логово разбойников на тракте",
	"уплыть на Вольные Острова подальше от Разлома",
	"выковать клинок, который пробьёт чешую демона",
	"построить каменный дом у реки и зажить спокойно"
]

static func build_conversation(pop: Pop, id: int, hero: Node2D) -> Array:
	var npc_name = pop.get_npc_name(id)
	var job = JOBS[abs(hash(id * 31)) % JOBS.size()]
	var is_lost = (pop.flags[id] & Pop.FLAG_AMNESIAC) != 0
	var is_legend = (pop.flags[id] & Pop.FLAG_LEGEND) != 0
	var is_outlaw = (pop.flags[id] & Pop.FLAG_OUTLAW) != 0
	
	var tag = "Потерянный [Клеймо]" if is_lost else ("Легенда" if is_legend else job.capitalize())
	var title = "%s — %s" % [npc_name, tag]
	var col = Color.GOLD if is_lost else (Color.CYAN if is_legend else (Color.ORANGE_RED if is_outlaw else Color.WHITE))
	
	var greet = _make_greeting(pop, id, job, is_lost, is_legend, is_outlaw)
	var bio = _make_bio_speech(pop, id, job)
	var view = _make_worldview_speech(pop, id)
	var rumor = _make_rumor_speech(pop, id)
	
	# Реально работающие ветки выбора в диалоге!
	return [
		{
			"who": title,
			"portrait": "native" if pop.species[id] != 0 else "hero",
			"col": col,
			"text": greet,
			"choices": [
				{"label": "О твоей жизни", "cb": func(): _open_branch(hero, title, col, bio, view, rumor)},
				{"label": "О расах и мире", "cb": func(): _open_branch(hero, title, col, view, bio, rumor)},
				{"label": "Что нового?", "cb": func(): _open_branch(hero, title, col, rumor, bio, "")}
			]
		}
	]

static func _open_branch(hero: Node2D, title: String, col: Color, main_txt: String, sub_txt: String, extra_txt: String):
	if not hero or not hero.ui_mgr: return
	var follow: Array = []
	if extra_txt != "":
		follow.append({
			"who": title, "portrait": "native", "col": col, "text": main_txt,
			"choices": [
				{"label": "А ещё?", "cb": func(): _open_branch(hero, title, col, sub_txt, extra_txt, "")},
				{"label": "Бывай!", "cb": func(): pass}
			]
		})
	elif sub_txt != "":
		follow.append({
			"who": title, "portrait": "native", "col": col, "text": main_txt,
			"choices": [
				{"label": "Понятно. Ещё вопрос", "cb": func(): _open_branch(hero, title, col, sub_txt, "", "")},
				{"label": "Бывай!", "cb": func(): pass}
			]
		})
	else:
		follow.append({"who": title, "portrait": "native", "col": col, "btn": "Бывай! [Пробел]", "text": main_txt})
	hero.ui_mgr.start_dialogue.call_deferred(follow)

static func _make_greeting(pop: Pop, id: int, job: String, is_lost: bool, is_legend: bool, is_outlaw: bool) -> String:
	if is_lost:
		return "«Стой... Это же клеймо на твоём запястье! Я очнулся на камнях без единого воспоминания. Думал, я один такой на всём континенте...»"
	if is_legend:
		return "«Я вырвался из самой бездны, когда никто не давал мне и шанса. Говори, путник, пока я в духе.»"
	if is_outlaw:
		return "«Тише, не ори... Меня тут стража ищет за старые дела. Если не сдашь — перекинемся парой слов.»"
	if pop.mood[id] < 30:
		return "«Чего надо? Я %s, в кармане пусто, спину ломит. Говори по делу.»" % job
	var opens = [
		"«Здравствуй, путник. Я %s. Редко к нам забредают чужаки.»" % job,
		"«Приветствую. Если не за поборами пришёл — присаживайся, потолкуем.»",
		"«Осторожнее на дорогах, друг. Нынче спокойных мест почти не осталось.»"
	]
	return opens[abs(hash(id * 19)) % opens.size()]

static func _make_bio_speech(pop: Pop, id: int, job: String) -> String:
	var hist: Array = pop.chronicles.get(id, [])
	var dream = DREAMS[abs(hash(id * 7)) % DREAMS.size()]
	var base_s = "«Я %s, за душой %d зол. Мечтаю %s." % [job, pop.gold[id], dream]
	if hist.is_empty():
		return base_s + " Пока живу тихо и стараюсь не лезть на рожон.»"
	return "%s Из важного: %s»" % [base_s, hist[hist.size() - 1]]

static func _make_worldview_speech(pop: Pop, id: int) -> String:
	if pop.trust_demons[id] > 10:
		return "«Все орут, что демоны — зло. А меня из обвала вытащил именно рогатый из Разлома, когда свои бросили. Суди по делам, а не по рогам.»"
	if pop.trust_humans[id] < -15 and pop.trust_beasts[id] > 20:
		return "«Людям верить нельзя — свои же продадут за медяк. В лесу среди волков и лисиц честнее: зверь кусает прямо, без улыбки.»"
	if pop.trust_orcs[id] > 15:
		return "«У орков в степи жёсткие законы, но слово они держат крепче иных баронов.»"
	if pop.trust_humans[id] < -20:
		return "«Гнилой народ пошёл. Каждый норовит ближнего обобрать.»"
	var views = [
		"«На востоке Разлом дышит пеплом, а в лесах волки рыщут. Держи клинок наготове.»",
		"«Говорят, шаманы в степи и алтари Разлома могут изменить саму кровь человека... Но я бы не лез.»",
		"«Людям нужно золото, оркам — битва, а демонам — души. Выбирай, с кем тебе по пути.»"
	]
	return views[abs(hash(id * 23)) % views.size()]

static func _make_rumor_speech(pop: Pop, id: int) -> String:
	if pop.world_rumors.is_empty():
		return "«Вчера видели волчью стаю у опушки, а за холмами разбили лагерь разбойники.»"
	var r = pop.world_rumors[abs(hash(id * 41)) % pop.world_rumors.size()]
	return "«Слышал? Говорят, %s — %s»" % [r["name"], r["text"]]
