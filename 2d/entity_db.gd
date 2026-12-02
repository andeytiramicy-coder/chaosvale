extends RefCounted

# --- 1. ЮНИТЫ ИГРОКА И ГЕРОЙ ---
const UNITS: Dictionary = {
	"hero": {
		"name": "Рыцарь-Претендент",
		"ability": "Рывок (Shift) и круговой удар мечом по площади."
	},
	"worker": {
		"name": "Ополченец-Рабочий",
		"hp": 100.0,
		"damage": 25.0,
		"speed": 195.0,
		"ability": "Авто-добыча дерева/руды и осадный удар по лагерям врагов."
	}
}

# --- 2. КЛАСС ТОРГОВЦЕВ И NPC ---
const MERCHANTS: Dictionary = {
	"tool_merchant": {
		"name": "Торговец Бартоломью",
		"role": "tools",
		"greeting": "Бери инструмент или лассо, чтобы ловить скот!",
		"items": ["axe", "pickaxe", "lasso"]
	},
	"blacksmith": {
		"name": "Кузнец Борис",
		"role": "gear",
		"greeting": "Заточу клинок и выкую латы из горного камня.",
		"items": ["sword_upgrade", "armor_upgrade"]
	},
	"recruiter": {
		"name": "Сотник Вальдемар",
		"role": "army",
		"greeting": "Нужны рабочие руки или меткие лучники на вышки?",
		"items": ["worker", "archer", "swordsman"]
	}
}

# --- 3. ДИКАЯ ФАУНА И СКОТ ---
const ANIMALS: Dictionary = {
	"hare": {
		"name": "Дикий Заяц",
		"hp": 25.0,
		"speed": 155.0,
		"damage": 0.0,
		"behavior": "flee",
		"ability": "Чуткий слух: мгновенно убегает от хищников и людей.",
		"loot_type": "gold",
		"loot_amount": 1
	},
	"fox": {
		"name": "Лесная Лиса",
		"hp": 45.0,
		"speed": 135.0,
		"damage": 10.0,
		"behavior": "hunt_small",
		"ability": "Охотник: выслеживает зайцев в лесу, избегает людей.",
		"loot_type": "gold",
		"loot_amount": 2
	},
	"wolf": {
		"name": "Серый Волк",
		"hp": 85.0,
		"speed": 150.0,
		"damage": 12.0,
		"aggro_range": 210.0,
		"behavior": "predator",
		"ability": "Хищник: атакует любого, кто зайдет на его территорию.",
		"loot_type": "gold",
		"loot_amount": 3
	},
	"cow": {
		"name": "Луговая Корова",
		"hp": 70.0,
		"speed": 165.0,
		"damage": 0.0,
		"behavior": "livestock",
		"ability": "Приручение: ловится на Лассо и пасется у твоего костра.",
		"loot_type": "gold",
		"loot_amount": 2
	}
}

# --- 4. ВРАГИ И МОНСТРЫ ---
const MONSTERS: Dictionary = {
	"goblin": {
		"name": "Гоблин-разбойник",
		"hp": 90.0,
		"speed": 130.0,
		"damage": 15.0,
		"aggro_range": 230.0,
		"ability": "Патруль: охраняет лагерь и поднимает тревогу при виде врага.",
		"loot_gold": 2
	},
	"orc": {
		"name": "Орк-громила",
		"hp": 240.0,
		"speed": 95.0,
		"damage": 28.0,
		"aggro_range": 250.0,
		"ability": "Тяжелая секира: огромный запас здоровья и сокрушительный удар.",
		"loot_gold": 6
	},
	"ghoul": {
		"name": "Вурдалак",
		"hp": 110.0,
		"speed": 175.0,
		"damage": 18.0,
		"aggro_range": 270.0,
		"ability": "Стремительный рывок: очень быстро догоняет цель когтями.",
		"loot_gold": 4
	},
	"murloc": {
		"name": "Береговой Морлок",
		"hp": 125.0,
		"speed": 140.0,
		"damage": 16.0,
		"aggro_range": 240.0,
		"ability": "Амфибия: устраивает засады на песчаных пляжах у воды.",
		"loot_gold": 4
	}
}
