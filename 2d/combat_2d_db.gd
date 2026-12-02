extends RefCounted

const COMBO_WINDOW: float = 0.80

const STEPS: Array[Dictionary] = [
	{
		"step": 1,
		"dmg_mult": 1.0,
		"blade_len": 56.0,
		"arc_rad": 1.55,       # Выпад справа налево (~89°)
		"swing_sign": 1.0,
		"knockback": 240.0,
		"stun": 0.22,
		"duration": 0.26,
		"active_from": 0.20,
		"active_to": 0.72,
		"shake": 2.5,
		"color": Color(0.55, 0.88, 1.0)
	},
	{
		"step": 2,
		"dmg_mult": 1.20,
		"blade_len": 62.0,
		"arc_rad": 1.85,       # Обратный перехват (~106°)
		"swing_sign": -1.0,
		"knockback": 310.0,
		"stun": 0.28,
		"duration": 0.28,
		"active_from": 0.18,
		"active_to": 0.75,
		"shake": 3.5,
		"color": Color(0.45, 1.0, 0.82)
	},
	{
		"step": 3,
		"dmg_mult": 1.80,      # Финишер: круговой вихрь на 360°
		"blade_len": 74.0,
		"arc_rad": TAU,
		"swing_sign": 1.0,
		"knockback": 520.0,
		"stun": 0.50,
		"duration": 0.36,
		"active_from": 0.24,
		"active_to": 0.82,
		"shake": 8.0,
		"color": Color(1.0, 0.80, 0.22)
	}
]
