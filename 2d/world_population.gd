extends RefCounted

const POP_SIZE: int = 100000
const CONTINENT_COUNT: int = 5
const LOST_PER_CONTINENT: int = 10

const FLAG_ALIVE: int = 1
const FLAG_AMNESIAC: int = 2
const FLAG_OUTLAW: int = 4
const FLAG_MUTANT: int = 8
const FLAG_LEGEND: int = 16

const CONTINENT_NAMES = [
	"Западный Предел (Берег Изгнанников)",
	"Пепельные Степи Орков",
	"Осколки Разлома",
	"Вольные Острова",
	"Северный Ледяной Кряж"
]

var world_seed: int = 1337
var continent: PackedByteArray
var species: PackedByteArray
var rank: PackedByteArray
var hunger: PackedByteArray
var mood: PackedByteArray
var disease: PackedByteArray
var flags: PackedByteArray
var gold: PackedInt32Array

var trust_humans: PackedInt32Array
var trust_orcs: PackedInt32Array
var trust_demons: PackedInt32Array
var trust_beasts: PackedInt32Array

var chronicles: Dictionary = {}
var world_rumors: Array = []

# Словарь по континентам: cont_idx -> Array[int] (строго 10 ID на континент!)
var lost_by_continent: Dictionary = {}
# Какие из "Потерянных" уже размещены в конкретных деревнях (чтобы не дублировались!)
var spawned_lost_ids: Dictionary = {}

const FIRST_NAMES = ["Мартин", "Бруно", "Олаф", "Ганс", "Томас", "Эрик", "Вальтер", "Роланд", "Гектор", "Кай", "Торн", "Драго", "Зул", "Морган", "Стефан", "Людвиг"]
const NICKNAMES = ["Кривой", "Тихий", "Серый", "Бывалый", "Рыжий", "Хромой", "Угрюмый", "Везунчик", "Горелый", "Волк", "Кузнец", "Бродяга", "Шрам", "Кость"]

func _init(seed_val: int = 0):
	world_seed = seed_val if seed_val != 0 else randi()
	_allocate_and_seed()

func _allocate_and_seed():
	continent.resize(POP_SIZE)
	species.resize(POP_SIZE)
	rank.resize(POP_SIZE)
	hunger.resize(POP_SIZE)
	mood.resize(POP_SIZE)
	disease.resize(POP_SIZE)
	flags.resize(POP_SIZE)
	gold.resize(POP_SIZE)
	trust_humans.resize(POP_SIZE)
	trust_orcs.resize(POP_SIZE)
	trust_demons.resize(POP_SIZE)
	trust_beasts.resize(POP_SIZE)
	
	var rng = RandomNumberGenerator.new()
	rng.seed = world_seed
	
	for i in range(POP_SIZE):
		var c_idx = i % CONTINENT_COUNT
		continent[i] = c_idx
		var sp_roll = rng.randi_range(1, 100)
		species[i] = 0 if sp_roll <= 68 else (1 if sp_roll <= 90 else 2)
		
		var rk_roll = rng.randi_range(1, 1000)
		rank[i] = 1 if rk_roll <= 760 else (2 if rk_roll <= 940 else (3 if rk_roll <= 990 else (4 if rk_roll <= 998 else 5)))
		
		hunger[i] = rng.randi_range(10, 55)
		mood[i] = rng.randi_range(35, 85)
		disease[i] = 0
		flags[i] = FLAG_ALIVE
		gold[i] = rng.randi_range(2, 35) * rank[i]
		
		trust_humans[i] = rng.randi_range(-15, 45) if species[i] == 0 else rng.randi_range(-70, -10)
		trust_orcs[i] = rng.randi_range(20, 70) if species[i] == 1 else rng.randi_range(-65, -10)
		trust_demons[i] = rng.randi_range(30, 80) if species[i] == 2 else rng.randi_range(-95, -40)
		trust_beasts[i] = rng.randi_range(-20, 40)
		
	# Генерируем строго по 10 уникальных "Потерянных" на каждый из 5 континентов
	lost_by_continent.clear()
	for c in range(CONTINENT_COUNT):
		var arr: Array[int] = []
		while arr.size() < LOST_PER_CONTINENT:
			var cand = rng.randi_range(20, POP_SIZE - 1)
			if continent[cand] == c and not (cand in arr):
				arr.append(cand)
				flags[cand] |= FLAG_AMNESIAC
				species[cand] = 0
				rank[cand] = 1
				gold[cand] = 3
				add_event(cand, "Очнулся на берегу континента «%s» без памяти." % CONTINENT_NAMES[c])
		lost_by_continent[c] = arr

func claim_unspawned_lost_on_continent(c_idx: int) -> int:
	var list: Array = lost_by_continent.get(c_idx, [])
	for lid in list:
		if not spawned_lost_ids.has(lid):
			spawned_lost_ids[lid] = true
			return lid
	return -1

func get_npc_name(id: int) -> String:
	var n1 = FIRST_NAMES[abs(hash(world_seed + id)) % FIRST_NAMES.size()]
	var n2 = NICKNAMES[abs(hash(world_seed + id * 17)) % NICKNAMES.size()]
	return "%s %s" % [n1, n2]

func get_rank_title(id: int) -> String:
	if (flags[id] & FLAG_OUTLAW) != 0:
		return "Беглый разбойник"
	match rank[id]:
		1: return "Батрак / Бродяга"
		2: return "Ремесленник / Воин"
		3: return "Капитан / Атаман"
		4: return "Барон / Вождь клана"
		5: return "Владыка Континента"
	return "Житель"

func get_species_name(id: int) -> String:
	match species[id]:
		0: return "Человек"
		1: return "Орк"
		2: return "Демон Разлома"
		3: return "Мутант Пепла"
	return "Неизвестный"

func add_event(id: int, text: String, add_rumor: bool = false):
	if not chronicles.has(id):
		chronicles[id] = []
	var arr: Array = chronicles[id]
	arr.append(text)
	if arr.size() > 6:
		arr.pop_front()
	if add_rumor:
		world_rumors.append({"id": id, "name": get_npc_name(id), "cont": continent[id], "text": text})
		if world_rumors.size() > 40:
			world_rumors.pop_front()
