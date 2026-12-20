extends RefCounted

# Enemy and reward values below are QA fixtures for the three-encounter slice,
# not approved ORBRAWL economy or combat balance.
const ENCOUNTERS: Array[Dictionary] = [
	{
		"title": "첫 대결",
		"kind": "room",
		"enemies": [
			{"name": "잿불 검사", "weapon": "sword", "hp": 64.0, "attack": 30.0, "defense": 6.0, "radius": 34.0, "speed": 196.0, "xp": 8, "color": "#dc7898"}
		],
		"reward": {"gold": 100, "gems": 0, "parts": 0}
	},
	{
		"title": "연속 난투",
		"kind": "room",
		"enemies": [
			{"name": "황혼 창병", "weapon": "spear", "hp": 68.0, "attack": 32.0, "defense": 6.0, "radius": 32.0, "speed": 208.0, "xp": 6, "color": "#db8f67"},
			{"name": "숲의 궁수", "weapon": "bow", "hp": 62.0, "attack": 30.0, "defense": 5.0, "radius": 32.0, "speed": 202.0, "xp": 7, "color": "#a883d6"}
		],
		"reward": {"gold": 150, "gems": 3, "parts": 0}
	},
	{
		"title": "회랑의 수호자",
		"kind": "boss",
		"enemies": [
			{"name": "회랑의 수호자", "weapon": "hammer", "hp": 165.0, "attack": 40.0, "defense": 12.0, "radius": 47.0, "speed": 174.0, "xp": 24, "color": "#d68c48", "boss": true}
		],
		"reward": {"gold": 260, "gems": 12, "parts": 8}
	}
]

# Only active in the current chapter. No gear or inventory mutation.
const TWIN := {"id": "twin", "name": "쌍검", "description": "검이 하나 더 생겨\n양쪽에서 적을 벱니다."}
const TURRET := {"id": "turret", "name": "매복 쇠뇌", "description": "벽에 튕긴 자리에 쇠뇌를 놓고\n화살 두 발을 쏩니다."}
const ECHO := {"id": "echo", "name": "연환검", "description": "쌍검으로 적을 벨 때마다\n검기가 한 칸 차오릅니다."}
const SALVO := {"id": "salvo", "name": "일제 사격", "description": "검기가 나갈 때 쇠뇌가\n화살 세 발을 더 쏩니다."}
const SKILLS: Array[Dictionary] = [
	{"id": "atk_increase", "name": "날 벼리기", "description": "공격력이 25% 증가합니다.", "damage": 1.25},
	{"id": "fairys_breath", "name": "쾌속 회전", "description": "검이 10% 더 빨리 회전합니다.", "speed": 1.10},
	{"id": "fountain_of_life", "name": "재정비", "description": "최대 체력이 15% 늘고\n체력이 가득 찹니다.", "max_hp": 0.15, "full_heal": true},
	{"id": "demon_recovery", "name": "흡혈", "description": "적을 쓰러뜨리면 10% 확률로\n최대 체력의 5%를 회복합니다.", "kill_heal_chance": 0.10, "kill_heal_fraction": 0.05}
]

# The three-encounter demo payout below is a QA fixture. It is not mapped from
# Archero 2's ten-room checkpoint rewards, which cannot be scaled to three rooms.
const CHAPTER_REWARD := {"gold": 400, "gems": 20, "parts": 0}

static func encounters() -> Array[Dictionary]:
	return ENCOUNTERS.duplicate(true)

static func skill_choices(owned: Array = [], final_enemy: bool = false) -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	if not owned.has("twin"):
		options.append(TWIN)
	elif not owned.has("echo"):
		options.append(ECHO)
	if not owned.has("turret"):
		options.append(TURRET)
	elif not owned.has("salvo"):
		options.append(SALVO)
	var pool := SKILLS.filter(func(s: Dictionary) -> bool:
		return not owned.has(s.id) and not (final_enemy and s.id == "demon_recovery"))
	pool.shuffle()
	while options.size() < 3 and not pool.is_empty():
		options.append(pool.pop_back())
	return options.duplicate(true)

static func weapon_info(weapon_id: String) -> Dictionary:
	match weapon_id:
		"sword": return {"name": "새벽의 검", "detail": "넓은 회전 궤적 · 균형형 연속 타격"}
		"spear": return {"name": "긴 창", "detail": "먼 거리까지 뻗는 짧고 강한 찌르기"}
		"hammer": return {"name": "수호자의 망치", "detail": "느린 회전 · 높은 피해와 강한 밀쳐내기"}
		"bow": return {"name": "회랑의 활", "detail": "조준 후 직선 화살을 발사"}
		_: return {"name": "기본 무기", "detail": "회전 공격"}
