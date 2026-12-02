extends RefCounted

const Pop = preload("res://2d/world_population.gd")

# Прокручивает 1 игровой час для порции или всех 100 000 персонажей
static func simulate_hours(pop: Pop, hours: int = 1):
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	var total = Pop.POP_SIZE
	
	for _h in range(hours):
		# Обрабатываем 2500 случайных активных судеб за час (за 24 часа сна охватывается весь континент!)
		for _step in range(2500):
			var id = rng.randi_range(0, total - 1)
			if (pop.flags[id] & Pop.FLAG_ALIVE) == 0:
				continue
			_step_person(pop, id, rng)

static func _step_person(pop: Pop, id: int, rng: RandomNumberGenerator):
	# 1. Базовая физиология: голод растёт, настроение колеблется
	pop.hunger[id] = mini(100, pop.hunger[id] + rng.randi_range(2, 6))
	var mood_delta = rng.randi_range(-4, 3)
	if pop.disease[id] > 0:
		mood_delta -= 5
		if rng.randi_range(1, 100) <= 18:
			pop.disease[id] = 0 # Переболел и выжил
			pop.add_event(id, "Выкарабкался из тяжёлой лихорадки и стал крепче.")
		elif rng.randi_range(1, 1000) <= 15:
			pop.flags[id] &= ~Pop.FLAG_ALIVE
			pop.add_event(id, "Скончался от болезни.", true)
			return
	pop.mood[id] = clampi(pop.mood[id] + mood_delta, 0, 100)
	
	# 2. Внезапный срыв "1%" (усиливается при плохом настроении и нищете)
	var snap_chance = 10 # 1.0% в промилле (из 1000)
	if pop.mood[id] < 25: snap_chance += 25
	if pop.gold[id] <= 1: snap_chance += 15
	
	if rng.randi_range(1, 1000) <= snap_chance:
		_trigger_crisis_choice(pop, id, rng)
		return
		
	# 3. Обычный кризис голода и безденежья
	if pop.hunger[id] >= 75 and pop.gold[id] <= 2:
		_trigger_crisis_choice(pop, id, rng)
	elif pop.hunger[id] >= 65 and pop.gold[id] >= 3:
		pop.gold[id] -= 2
		pop.hunger[id] = maxi(0, pop.hunger[id] - 45)
		pop.mood[id] = mini(100, pop.mood[id] + 5)

static func _trigger_crisis_choice(pop: Pop, id: int, rng: RandomNumberGenerator):
	var roll = rng.randi_range(1, 1000)
	var name = pop.get_npc_name(id)
	
	# РЕДЧАЙШИЙ ШАНС 0.1% ("1 из 1000"): невероятный поворот судьбы!
	if roll == 1:
		pop.flags[id] |= Pop.FLAG_LEGEND
		if rng.randi_range(0, 1) == 0:
			pop.rank[id] = mini(5, pop.rank[id] + 2)
			pop.gold[id] += 500
			pop.mood[id] = 95
			pop.add_event(id, "На грани гибели нашёл в руинах древний клад и возвысился!", true)
		else:
			pop.species[id] = 2 # Переродился в Демона Разлома
			pop.flags[id] |= Pop.FLAG_MUTANT
			pop.trust_demons[id] = clampi(pop.trust_demons[id] + 80, -100, 100)
			pop.add_event(id, "В отчаянии вошёл в Разлом, выжил и переродился в Демона!", true)
		return
		
	# ВЗВЕШЕННЫЙ ВЫБОР ИЗ 4 ЖИЗНЕННЫХ ПУТЕЙ:
	# 1..480 (48%): Смириться и батрачить за еду
	if roll <= 480:
		pop.gold[id] += rng.randi_range(2, 6)
		pop.hunger[id] = maxi(10, pop.hunger[id] - 40)
		pop.mood[id] = maxi(5, pop.mood[id] - 4)
		if rng.randi_range(1, 100) <= 15:
			pop.add_event(id, "Надрывался на грязной работе за гроши, чтобы не умереть с голоду.")
			
	# 481..760 (28%): Ограбить / украсть (если неудачно — станет изгоем и возненавидит людей)
	elif roll <= 760:
		if rng.randi_range(1, 100) <= 55:
			pop.gold[id] += rng.randi_range(15, 45)
			pop.hunger[id] = 15
			pop.flags[id] |= Pop.FLAG_OUTLAW
			pop.add_event(id, "От голода пошёл на грабёж и обчистил богатый обоз.", true)
		else:
			pop.flags[id] |= Pop.FLAG_OUTLAW
			pop.mood[id] = 10
			pop.trust_humans[id] = clampi(pop.trust_humans[id] - 45, -100, 100)
			pop.add_event(id, "Пытался украсть хлеб — свои же избили и выгнали в пустошь.", true)
			
	# 761..940 (18%): Бросить всё и уйти в другой регион / к другой расе
	elif roll <= 940:
		pop.continent[id] = (pop.continent[id] + 1) % 4
		pop.hunger[id] = 35
		if pop.trust_orcs[id] > 10 and rng.randi_range(1, 100) <= 35:
			pop.species[id] = 1
			pop.flags[id] |= Pop.FLAG_MUTANT
			pop.add_event(id, "Ушёл в степи к оркам, прошёл испытание крови и стал одним из них.", true)
		else:
			pop.add_event(id, "Бросил старую жизнь и ушёл искать счастья в дальних землях.")
			
	# 941..1000 (6%): Заболеть или встретить неожиданную помощь от чужой расы
	else:
		if rng.randi_range(1, 100) <= 70:
			pop.disease[id] = 1
			pop.mood[id] = 15
			pop.add_event(id, "Слёг с болотной лихорадкой в сыром овраге.")
		else:
			# Редкое добро от демона или зверя меняет мировоззрение!
			pop.trust_demons[id] = clampi(pop.trust_demons[id] + 65, -100, 100)
			pop.trust_beasts[id] = clampi(pop.trust_beasts[id] + 50, -100, 100)
			pop.hunger[id] = 10
			pop.add_event(id, "Умирал в пустоши, но странствующий демон поделился с ним огнём и пищей.")
