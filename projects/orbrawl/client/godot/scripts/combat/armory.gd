extends RefCounted
## The chapter loan rack lives in the lobby. Only a snapshot enters the arena.
const SLOTS := ["weapon", "armor", "ring_1", "ring_2", "charm_1", "charm_2"]
const STATS := {"weapon":"ATK", "armor":"HP", "ring":"ATK + DEF", "charm":"HP + DEF"}
# All loans have their first intrinsic effect. S denotes a family, not a rank.
const ITEMS := {
	"dawn":["새벽의 검","sword",false,"일반 화살을 쳐내고 적중하면 검기를 충전합니다."],
	"mirror":["물그림자","sword",true,"빗나간 검기가 첫 벽에서 발사 지점으로 돌아옵니다."],
	"heron":["백로","spear",false,"짧은 찌르기가 맞으면 다음 긴 창이 더 뻗습니다."],
	"marlin":["돛새치","spear",true,"긴 찌르기 때 창촉을 날립니다. 첫 적을 맞히면 멈춥니다."],
	"fault":["여진","hammer",false,"망치에 밀린 적이 외벽을 치면 금이 터집니다."],
	"vesper":["저녁종","hammer",true,"망치가 닿은 자리에 종을 남겨 파동을 일으킵니다."],
	"shears":["쪽가위","dagger",false,"반대쪽 날이 같은 적의 실을 끊고 날 끝을 넓힙니다."],
	"tailor":["재단사","dagger",true,"다른 적도 이어 베어 두 접점 사이를 자릅니다."],
	"hall":["회랑의 활","bow",false,"맞힌 자리에 깃을 남겨 다음 사격과 함께 쏩니다."],
	"goose":["기러기","bow",true,"빗나간 화살이 벽에 깃을 남겨 다음에 함께 쏩니다."],
	"balsam":["봉선화","staff",false,"적에게 씨를 심고 벽에 맞은 씨탄은 싹을 남깁니다."],
	"magpie":["까치밥","staff",true,"새가 씨를 물고 날아가 벽에서 꽃잎을 흩뿌립니다."],
	"frost":["첫눈 흉갑","armor",false,"첫 얼음막이 깨지면 얼음 파편을 쏩니다."],
	"keeper":["종지기 갑주","armor",false,"막이 비었을 때 주무기 특수 공격으로 막을 만듭니다."],
	"mail":["사슬옷","armor",false,"피격 후 다음 직접 피해를 줄입니다."],
	"china":["백자갑","armor",true,"깨진 막의 조각이 붙은 벽을 치면 막을 수선합니다."],
	"shell":["허물","armor",true,"한 판에 한 번 부활하고 빈 갑옷으로 조준을 유인합니다."],
	"hive":["벌집 갑주","armor",true,"피격 방향에 벌을 쏩니다. 벽에서 다시 준비합니다."],
	"whet":["숫돌 반지","ring",false,"회전 무기의 매 회전 첫 타격이 강해집니다."],
	"eye":["바늘눈","ring",false,"기본 화살과 창끝이 두꺼워집니다."],
	"knot":["붉은 매듭","ring",false,"단검 실밥과 여진의 벽 도달 시간이 늘어납니다."],
	"reverb":["메아리 고리","ring",false,"망치 파동과 단검 절단면이 넓어집니다."],
	"seal":["낙관","ring",true,"벽을 친 뒤 먹점을 찍습니다. 직접타와 먹칼날로 터뜨립니다."],
	"burr":["까끄라기","ring",true,"직접타로 씨를 심고 다음 직접타에 터뜨립니다."],
	"gilt":["금가락지","ring",true,"막이 깨지면 다음 직접타에서 금박이 퍼집니다."],
	"crescent":["반달 고리","ring",true,"주무기가 빗나가면 다음 동작이 빨라집니다."],
	"wind":["바람깃","charm",false,"활과 쇠뇌의 화살이 빨라집니다."],
	"amber":["호박 구슬","charm",false,"새로 생기는 보호막이 두꺼워집니다."],
	"silver":["은방울","charm",false,"주무기 특수 공격이 적중하면 체력을 회복합니다."],
	"spool":["실타래","charm",false,"제기와 단검의 실밥이 조금 더 오래 남습니다."],
	"heart":["심장석","charm",true,"넘친 회복을 모아 다음 직접타에서 막으로 바꿉니다."],
	"brass":["황동 풍경","charm",true,"금이나 종이 울리면 마지막 외벽에서 파동이 따라갑니다."],
	"lantern":["주마등","charm",true,"다른 벽을 치면 앞 벽의 잔상이 공격합니다. 직접타로 충전합니다."],
	"pouch":["씨주머니","charm",true,"직접타를 맞고 죽은 적의 자리에 싹이 남습니다."]
}
const WEAPONS := ["sword","spear","hammer","dagger","bow","staff"]
var equipped := {"weapon":"dawn"}

static func kind(id: String) -> String:
	var group: String = ITEMS[id][1]
	return "weapon" if group in WEAPONS else group

static func weapon_art(id: String) -> String:
	return "relic_" + id if ITEMS[id][2] else ITEMS[id][1]

static func item(id: String) -> Dictionary:
	var row: Array = ITEMS[id]
	var group := kind(id)
	return {"id":id, "kind":group, "name":row[0], "rare":row[2], "rarity":"영웅",
		"stats":STATS[group], "effect":row[3], "icon":"res://assets/combat/gear/" + id + ".svg"}

func catalog() -> Dictionary:
	var slots := {}
	for slot in equipped:
		slots[slot] = item(equipped[slot])
	return {"slots":slots, "inventory":ITEMS.keys().map(item)}

func equip(slot: String, id: String) -> void:
	if slot not in SLOTS or not ITEMS.has(id) or slot.get_slice("_",0) != kind(id):
		return
	var previous = equipped.find_key(id)
	if previous != null:
		equipped.erase(previous)
	if slot != previous or slot == "weapon":
		equipped[slot] = id
