extends RefCounted
## Each row is [name, rules text, icon, rank]. Rank is separate from the gear family.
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
	"twin":["쌍검","반대편에도 검이 생겨 양쪽 날로 벱니다.","twin",0],
	"echo":["연환검","양쪽 날이 적을 벨 때마다 검기를 한 칸 충전합니다.","chain",2],
	"rear":["회마창","긴 찌르기를 거두며 뒤쪽 적도 찌릅니다.","spear",0],
	"cross":["엇찌르기","뒤를 맞히면 다음 정면 찌르기도 길어집니다.","gear/heron",2],
	"wedge":["쐐기","망치 파동의 테두리가 남아 뒤늦게 온 적을 때립니다.","hammer",0],
	"double":["겹울림","파동이 접히며 첫 파동을 피한 적을 노립니다.","bell",2],
	"branch":["갈래깃","깃이 없을 때 짧은 곁화살 한 발을 더 쏩니다.","bow",0],
	"eyelet":["바늘귀","두 화살이 같은 적을 맞히면 두 번째가 관통합니다.","gear/goose",2],
	"stitch":["박음질","실밥과 바늘이 한 바퀴 더 남습니다.","dagger",0],
	"seam":["되박음질","실을 끊은 날로 새 실을 한 번 더 겁니다.","gear/tailor",2],
	"calyx":["꽃받침","씨가 터진 자리를 지난 씨탄이 커집니다.","seed",0],
	"bloom":["겹꽃","커진 씨탄이 안팎으로 두 번 피어납니다.","gear/balsam",2],
	"atk_increase":["날 벼리기","주무기 직접 공격의 위력이 25% 증가합니다.","fury",0],
	"fairys_breath":["빠른 손","회전·찌르기·발사가 10% 빨라집니다.","wind",0],
	"fountain_of_life":["재정비","최대 체력이 15% 늘고 가득 회복합니다.","vital",1],
	"demon_recovery":["흡혈","처치 시 10% 확률로 최대 체력의 5%를 회복합니다.","siphon",1],
	"turret":["매복 쇠뇌","벽에 튕기면 쇠뇌가 두 발을 쏩니다. 금과 종을 먼저 노립니다.","shooter",0],
	"salvo":["일제 사격","주무기 특수 공격 때 쇠뇌가 적에게 세 발 더 쏩니다.","salvo",1],
	"latch":["빗장","일반 쇠뇌 화살이 적에게 막히면 뒤로 파편을 쏩니다.","quarrel",2],
	"fort":["궁노대","쇠뇌가 이동하면 이전 자리에서도 한 발 쏩니다.","mount",3],
	"print":["탁본","다른 벽을 치면 이전 벽에서 반사각을 따라 먹칼날이 나갑니다.","ink",0],
	"plate":["덧판","최근 도장 두 곳에서 한 번씩 더 발사합니다.","gear/seal",1],
	"fold":["접어치기","먹칼날이 첫 벽에서 한 번 더 튕깁니다.","echo",2],
	"four":["사방인","네 벽에 도장이 모이면 네 곳이 한꺼번에 쏩니다.","ink",3],
	"hoop":["굴렁쇠","벽을 따라 구르며 모서리에서 바늘을 쏩니다.","hoop",0],
	"teeth":["톱니","테두리에 닿은 적을 한 바퀴에 한 번씩 긁습니다.","gear/whet",1],
	"split":["두 갈래","모서리마다 바늘이 양쪽으로 갈라집니다.","salvo",2],
	"spokes":["바퀴살","한 바퀴 돌면 지나온 모서리에서 다시 쏩니다.","hoop",3],
	"shuttle":["제기","직접타로 제기를 띄웁니다. 벽에서 돌아올 때 다시 쳐 올립니다.","shuttle",0],
	"silk":["비단술","제기가 오래 날고 더 넓게 적을 스칩니다.","gear/spool",1],
	"kick":["발등치기","제기를 다시 차면 지나친 적들에게 깃이 떨어집니다.","gear/wind",2],
	"festival":["백중놀이","두 번 차올리면 지나온 세 길에 깃이 쏟아집니다.","shuttle",3],
	"seed":["씨뿌리기","직접타로 씨를 심고 다음 타격이나 벽 충돌에 터뜨립니다.","seed",0],
	"burr_pass":["도꼬마리","씨가 붙은 적이 다른 공에 닿으면 씨를 옮깁니다.","gear/burr",1],
	"pod":["꼬투리","벽에서 터진 씨가 싹을 남깁니다.","gear/pouch",2],
	"garden":["꽃보라","씨가 열리면 다른 씨와 싹도 차례로 피어납니다.","petal",3],
	"glaze":["유약","특수 공격 때 보호막이 비어 있으면 막을 얻습니다.","moon",0],
	"gather":["조각 줍기","막이 깨진 뒤 처음 친 벽에 다시 오면 체력을 회복합니다.","vital",1],
	"mend":["금이음","막이 깨진 뒤 두 번째 벽 접촉에 다시 막을 두릅니다.","gear/china",2],
	"kiln":["칠보","조각을 회수하면 벽에서 안쪽으로 파편이 퍼집니다.","moon",3],
	"inkflower":["먹꽃","탁본의 먹칼날로도 적에게 붙은 씨를 터뜨립니다.","ink",1],
	"drum":["북채","굴렁쇠 바늘로 금이나 종을 일찍 울릴 수 있습니다.","bell",1],
	"meet":["마중","깃화살과 쇠뇌 일반탄으로도 제기를 쳐 올립니다.","arrow",2],
	"glass":["유리비","막 생성은 유지합니다. 조각 수선·회복 대신 막이 깨질 때 파편을 쏩니다.","gear/gilt",3]
}
static func card(id: String) -> Dictionary:
	var data: Array = CARDS[id]
	var result := {"id":id,"name":data[0],"description":data[1],"icon":data[2],"rank":data[3],"tag":RANK[data[3]]}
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
