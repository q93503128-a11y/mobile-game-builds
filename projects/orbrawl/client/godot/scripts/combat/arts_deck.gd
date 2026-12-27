extends RefCounted
## Each row is [name, rules text, rank]. Rank is separate from the gear family.
const RANK := ["고급","희귀","에픽","전설"]
const PRIMARY := {"sword":["twin","echo"], "spear":["rear","cross"], "hammer":["wedge","double"],
	"bow":["branch","eyelet"], "dagger":["stitch","seam"], "staff":["calyx","bloom"]}
const AUX := ["turret","print","hoop","shuttle"]
const PATHS := {
	"turret":["salvo","latch","fort"], "print":["plate","fold","four"],
	"hoop":["teeth","split","spokes"], "shuttle":["silk","kick","festival"],
	"seed":["burr_pass","pod","garden"], "glaze":["gather","mend","kiln"]
}
const COMMON := ["atk_increase", "fairys_breath", "fountain_of_life","demon_recovery"]
const CARDS := {
	"twin":["쌍검","반대쪽에도 검이 생겨 한 바퀴에 두 번 벱니다.",0],
	"echo":["연환검","어느 쪽 검으로 베어도 검기가 한 칸 찹니다.",2],
	"rear":["회마창","긴 찌르기를 거둘 때 등 뒤도 찌릅니다.",0],
	"cross":["엇찌르기","뒤쪽 공격이 맞으면 다음 찌르기가 길어집니다.",2],
	"wedge":["쐐기","망치 파동이 남아 뒤늦게 닿은 적도 때립니다.",0],
	"double":["겹울림","파동이 안으로 접힐 때 닿으면 한 번 더 때립니다.",2],
	"branch":["갈래깃","깃이 없을 때 옆으로 화살을 한 발 더 쏩니다.",0],
	"eyelet":["바늘귀","한 번에 쏜 두 발이 같은 적을 맞히면 두 번째 화살이 관통합니다.",2],
	"stitch":["박음질","실밥이 한 바퀴 더 남아 이어 벨 기회가 늘어납니다.",0],
	"seam":["되박음질","실을 끊은 날로 새 실을 한 번 더 겁니다.",2],
	"calyx":["꽃받침","씨가 터진 자리를 지나는 씨탄이 커집니다.",0],
	"bloom":["겹꽃","커진 씨탄이 적에게 닿으면 두 번 터집니다.",2],
	"atk_increase":["날 벼리기","주무기의 직접 타격 피해가 25% 증가합니다.",0],
	"fairys_breath":["빠른 손","무기 회전과 찌르기, 발사가 10% 빨라집니다.",0],
	"fountain_of_life":["재정비","최대 체력이 15% 늘고 체력을 모두 회복합니다.",1],
	"demon_recovery":["흡혈","적 처치 시 10% 확률로 최대 체력의 5%를 회복합니다.",1],
	"turret":["매복 쇠뇌","벽에 튕길 때마다 그 자리에 쇠뇌를 놓고 두 발을 쏩니다.",0],
	"salvo":["일제 사격","특수 공격에 쇠뇌가 세 발을 쏩니다. 모두 맞으면 유성시가 적을 관통합니다.",1],
	"latch":["빗장","쇠뇌의 기본 화살이 맞으면 적 뒤로 파편이 퍼집니다.",2],
	"fort":["궁노대","쇠뇌를 옮길 때 떠난 자리에서도 한 발 쏩니다.",3],
	"print":["탁본","다른 벽에 닿으면 이전 벽에서 먹칼날이 날아옵니다.",0],
	"plate":["덧판","최근 두 곳에 찍힌 도장에서 먹칼날을 쏩니다.",1],
	"fold":["접어치기","먹칼날이 벽에 한 번 더 튕깁니다.",2],
	"four":["사방인","네 벽에 도장이 모이면 사방에서 먹칼날이 날아옵니다.",3],
	"hoop":["굴렁쇠","벽을 따라 구르며 모서리마다 바늘을 쏩니다.",0],
	"teeth":["톱니","굴렁쇠가 스친 적을 한 바퀴에 한 번씩 벱니다.",1],
	"split":["두 갈래","모서리에서 쏘는 바늘이 두 갈래로 나뉩니다.",2],
	"spokes":["바퀴살","한 바퀴 돌 때마다 네 모서리에서 바늘을 다시 쏩니다.",3],
	"shuttle":["제기","주무기로 제기를 띄웁니다. 돌아온 제기를 다시 칠 수 있습니다.",0],
	"silk":["비단술","제기가 더 오래 날고 더 넓은 범위를 스칩니다.",1],
	"kick":["발등치기","제기를 다시 차면 스쳤던 적에게 깃이 떨어집니다.",2],
	"festival":["백중놀이","두 번 받아치면 제기가 지난 길에 깃이 쏟아집니다.",3],
	"seed":["씨뿌리기","주무기로 씨를 심습니다. 한 번 더 맞거나 벽에 부딪히면 터집니다.",0],
	"burr_pass":["도꼬마리","씨가 붙은 적이 다른 적에 부딪히면 씨가 옮겨갑니다.",1],
	"pod":["꼬투리","씨가 벽에서 터지면 그 자리에 싹이 남습니다.",2],
	"garden":["꽃보라","씨가 터지면 다른 씨와 싹도 잇따라 폭발합니다.",3],
	"glaze":["유약","특수 공격을 쓸 때 보호막이 없으면 새로 생깁니다.",0],
	"gather":["조각 줍기","보호막이 깨진 뒤 처음 닿은 벽에 돌아오면 체력을 회복합니다.",1],
	"mend":["금이음","보호막이 깨진 뒤 벽에 두 번 닿으면 다시 생깁니다.",2],
	"kiln":["칠보","깨진 조각을 회수하면 벽에서 파편이 쏟아집니다.",3],
	"inkflower":["먹꽃","먹칼날로도 적에게 심은 씨를 터뜨릴 수 있습니다.",1],
	"drum":["북채","종이나 파동에 닿은 바늘이 강해지고 적을 관통합니다.",1],
	"meet":["마중","깃화살과 쇠뇌의 기본 화살로도 제기를 받아칩니다.",2],
	"glass":["유리비","조각 회복과 수선을 포기합니다. 보호막이 깨질 때 파편을 쏩니다.",3]
}
static func card(id: String) -> Dictionary:
	var data: Array = CARDS[id]
	var result := {"id":id,"name":data[0],"description":data[1],"icon":"abilities/"+id,"rank":data[2],"tag":RANK[data[2]]}
	match id:
		"atk_increase": result.damage = 1.25
		"fairys_breath": result.speed = 1.1
		"fountain_of_life":
			result.max_hp = 0.15
			result.full_heal = true
		"demon_recovery":
			result.kill_heal_chance = 0.1
			result.kill_heal_fraction = 0.05
	return result

# Only describe connections the player can actually make this run.
static func path_label(id: String) -> String:
	for chain in PRIMARY.values():
		if id in chain: return "주무기" if id == chain[0] else CARDS[chain[0]][0] + " 연계"
	for root in PATHS:
		if id in PATHS[root]: return CARDS[root][0] + " 연계"
	if id in AUX: return "보조 무기"
	return {"seed":"씨앗","glaze":"보호막","inkflower":"탁본 연계","drum":"굴렁쇠 연계",
		"meet":"제기 연계","glass":"유약 전환"}.get(id,"기본 강화")

static func pools(weapon: String, owned: Array, gear: Array, final_enemy: bool) -> Array:
	var weapon_pool := []
	var next := []
	var open := []
	for id in PRIMARY[weapon]:
		if id not in owned:
			weapon_pool.append(id)
			break
	var aux_count := 0
	for id in AUX:
		if id in owned:
			aux_count += 1
	for root in PATHS:
		if root not in owned:
			if root not in AUX or aux_count < 2:
				open.append(root)
			continue
		var path: Array = PATHS[root]
		for i in 2:
			if path[i] not in owned and not (root == "glaze" and "glass" in owned) and not (path[i] == "burr_pass" and final_enemy):
				next.append(path[i])
		if (path[0] in owned or path[1] in owned) and not (root == "glaze" and "glass" in owned):
			next.append(path[2])
	if "print" in owned and ("seed" in owned or "burr" in gear or "balsam" in gear):
		next.append("inkflower")
	if weapon == "hammer" and "hoop" in owned:
		next.append("drum")
	if "shuttle" in owned and (weapon == "bow" or "turret" in owned):
		next.append("meet")
	if ("gather" in owned or "mend" in owned) and "kiln" not in owned:
		next.append("glass")
	for id in owned:
		next.erase(id)
	for id in COMMON:
		if id not in owned and not (final_enemy and id == "demon_recovery"):
			open.append(id)
	return [weapon_pool, next, open]

static func deal(p: Array, letter: bool, passed: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var ids := []
	for pool in p:
		pool.shuffle()
		for value in passed:
			if value in pool:
				pool.erase(value)
				pool.append(value)
	if not p[0].is_empty():
		ids.append(p[0][0])
	var link: Array = p[1]
	if link.is_empty():
		var start: Array = p[2].filter(func(id): return id in PATHS)
		if start:
			link = start
	for value in link:
		if ids.size() >= (2 if letter else 1) + p[0].size():
			break
		ids.append(value)
	for id in p[2] + p[1] + COMMON.slice(0,3):
		if ids.size() == 3:
			break
		if id not in ids:
			ids.append(id)
	for id in ids:
		result.append(card(id))
	return result
