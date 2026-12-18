extends RefCounted

# Enemy and reward values below are QA fixtures for the three-encounter slice,
# not approved ORBRAWL economy or combat balance.
const ENCOUNTERS: Array[Dictionary] = [
	{
		"title": "첫 대결",
		"kind": "room",
		"enemies": [
			{"name": "수련 상대", "weapon": "sword", "hp": 64.0, "attack": 30.0, "defense": 6.0, "radius": 30.0, "speed": 196.0, "xp": 8, "color": "#dc7898"}
		],
		"reward": {"gold": 100, "gems": 0, "parts": 0}
	},
	{
		"title": "연속 난투",
		"kind": "room",
		"enemies": [
			{"name": "긴 창의 공", "weapon": "spear", "hp": 68.0, "attack": 32.0, "defense": 6.0, "radius": 25.0, "speed": 208.0, "xp": 6, "color": "#db8f67"},
			{"name": "화살의 공", "weapon": "bow", "hp": 62.0, "attack": 30.0, "defense": 5.0, "radius": 25.0, "speed": 202.0, "xp": 7, "color": "#a883d6"}
		],
		"reward": {"gold": 150, "gems": 3, "parts": 0}
	},
	{
		"title": "회랑의 수호자",
		"kind": "boss",
		"enemies": [
			{"name": "회랑의 수호자", "weapon": "hammer", "hp": 165.0, "attack": 40.0, "defense": 12.0, "radius": 42.0, "speed": 174.0, "xp": 24, "color": "#d68c48", "boss": true}
		],
		"reward": {"gold": 260, "gems": 12, "parts": 8}
	}
]

const SKILLS: Array[Dictionary] = [
	{"id": "atk_increase", "name": "공격력 강화", "description": "공격력이 25% 증가합니다.", "damage": 1.25},
	{"id": "fairys_breath", "name": "바람의 숨결", "description": "무기 공격 속도가 10% 증가합니다.", "speed": 1.10},
	{"id": "fountain_of_life", "name": "생명의 샘", "description": "최대 생명력이 15% 증가하고 전부 회복합니다.", "max_hp": 0.15, "full_heal": true},
	{"id": "demon_recovery", "name": "처치 회복", "description": "적 처치 시 10% 확률로 최대 생명력의 5%를 회복합니다.", "kill_heal_chance": 0.10, "kill_heal_fraction": 0.05}
]

# The three-encounter demo payout below is a QA fixture. It is not mapped from
# Archero 2's ten-room checkpoint rewards, which cannot be scaled to three rooms.
const CHAPTER_REWARD := {"gold": 400, "gems": 20, "parts": 0}

static func encounters() -> Array[Dictionary]:
	return ENCOUNTERS.duplicate(true)

static func skill_choices() -> Array[Dictionary]:
	var pool := SKILLS.duplicate(true)
	pool.shuffle()
	var selected: Array[Dictionary] = []
	for i in range(mini(pool.size(), 3)):
		selected.append(pool[i])
	return selected

static func weapon_info(weapon_id: String) -> Dictionary:
	match weapon_id:
		"sword": return {"name": "새벽의 검", "detail": "넓은 회전 궤적 · 균형형 연속 타격"}
		"spear": return {"name": "긴 창", "detail": "먼 거리까지 뻗는 짧고 강한 찌르기"}
		"hammer": return {"name": "수호자의 망치", "detail": "느린 회전 · 높은 피해와 강한 밀쳐내기"}
		"bow": return {"name": "회랑의 활", "detail": "조준 후 직선 화살을 발사"}
		_: return {"name": "기본 무기", "detail": "회전 공격"}
