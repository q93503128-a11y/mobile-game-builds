extends RefCounted
## Only encounters eligible on the first chapter. One roll at a safe threshold.
const TABLE := {
	3:["armory","forge"],6:["pot","tower"],10:["pharmacy","repair"],
	12:["letter"],15:["doors","lights","kite"],21:["top","forge","repair"]
}
const DECK := preload("res://scripts/combat/arts_deck.gd")
var met := []
var journal: Array[Dictionary] = []
var bonus := 0
var title := ""
var icon := ""
var quote := ""
var options: Array[Dictionary] = []
var next_court := ""
var recommendation := false

func _option(id: String, name: String, desc: String, symbol: String, card := "") -> void:
	var rank := int(DECK.CARDS[card][2]) if id == "learn" else 1
	options.append({"id":id,"name":name,"description":desc,"icon":symbol,"card":card,
		"event":title,"art":icon,"quote":quote,"rank":rank,"tag":DECK.RANK[rank] if id == "learn" else ""})

func prepare(room: int, arts: Node2D, pools: Array) -> bool:
	if not TABLE.has(room): return false
	var list: Array = TABLE[room].duplicate()
	for id in met: list.erase(id)
	var links: Array = (pools[1]+pools[2]).filter(func(id): return id in DECK.AUX or id in DECK.PATHS.turret + DECK.PATHS.print + DECK.PATHS.hoop + DECK.PATHS.shuttle)
	if not pools[0] or not links or bonus >= 2: list.erase("armory")
	if bonus >= 2: list.erase("top")
	if arts.weapon not in ["bow","staff"] and not arts.has("turret"): list.erase("kite")
	var shards: bool = arts.has("china") or (arts.has("mend") or arts.has("gather")) and (arts.has("glaze") or arts.has("keeper") or arts.has("frost"))
	if arts.weapon != "dagger" and (arts.has("glass") or not shards): list.erase("repair")
	var encounter: String = list.pick_random() if list else "wayside"
	icon = "events/" + ("pharmacy" if encounter == "wayside" else encounter)
	met.append(encounter)
	options.clear()
	match encounter:
		"armory":
			title = "노을 무기고"
			quote = "하나를 고르면 체력도 4% 회복합니다."
			for key in [pools[0][0],links.pick_random()]:
				var card := DECK.card(key)
				_option("learn",card.name,card.description,card.icon,key)
		"forge":
			title = "뒤집힌 모루"
			quote = "다음 세 방에서 쓸 기술을 고르세요."
			_option("first","첫 수","방마다 첫 공격의 폭과 사거리를 늘립니다.","abilities/atk_increase")
			_option("second","두 번째 수","처음 빗나가면 바로 다음 공격이 빨라지고 범위가 넓어집니다.","abilities/fairys_breath")
		"pot":
			title = "달항아리 배달"
			quote = "항아리를 지킬까요, 먼저 보상을 받을까요?"
			_option("safe","선불 받기","7번과 8번 방에서 첫 피해를 55%씩 줄입니다.","abilities/glaze")
			_option("pot","배달 맡기","두 방 동안 표시된 벽에 적이 닿으면 금이 갑니다. 이후 종이나 파편 보호막을 얻습니다.","events/pot")
		"tower":
			title = "바람 종루"
			quote = "두 방 동안 처음 닿은 벽에 종이 걸립니다."
			_option("early","당겨 울리기","적이 그 벽을 치거나 쇠뇌 일반탄이 맞으면 즉시 울립니다.","abilities/turret")
			_option("late","기다리기","내가 다른 벽에 닿으면 종이 더 넓게 울립니다.","abilities/double")
		"letter":
			title = "제비꽃 우편소"
			quote = "후반전에 앞서 선물 하나를 받으세요."
			_option("heal","약 받기","체력 14% 회복. 이미 가득 찼다면 다음 방 첫 피해가 55% 줄어듭니다.","events/pharmacy")
			_option("letter","추천장 부치기","다음 레벨업에 연계 스킬이 최대 두 개까지 먼저 나옵니다.","events/letter")
		"repair":
			title = "금실 수선방"
			quote = "다음 두 방에서 금실을 어떻게 쓸까요?"
			_option("repair","이어 붙이기","다음 벽에서 조각을 회수합니다. 단검은 실이 한 바퀴 더 남습니다.","abilities/mend")
			_option("thread","풀어 쓰기","처음 막이 깨지거나 실을 끊을 때 금실이 튑니다.","events/repair")
		"doors":
			title = "쌍둥이 문"
			quote = "다음 전투의 지형을 고르세요."
			_option("lane","긴 복도","위아래 벽이 가깝습니다. 망치와 벽 장치에 유리합니다.","abilities/wedge")
			_option("open","네모 마당","네 벽이 같은 거리입니다. 원거리 공격에 유리합니다.","abilities/four")
		"lights":
			title = "꺼져 가는 등불"
			quote = "다음 방의 등불을 스쳐 불을 옮기세요."
			_option("lights","불씨 옮기기","두 개를 켜면 두 방 동안 첫 특수 공격이 넓어집니다. 하나만 켜면 다음 방 첫 타격이 강해집니다.","events/lights")
			_option("lampsafe","바로 밝히기","다음 방에서 첫 피해를 줄입니다.","abilities/glaze")
		"kite":
			title = "꼬리 끊긴 연"
			quote = "다음 방에서 날아가는 연을 맞혀 보세요."
			_option("kite","줄 잇기","맞히면 두 방 동안 첫 탄이 커집니다. 놓치면 다음 방 첫 피해가 줄어듭니다.","events/kite")
			_option("safe","꼬리 나누기","다음 방의 첫 피해를 줄입니다.","abilities/glaze")
		"top":
			title = "도깨비 팽이"
			var extra := DECK.card((pools[0]+pools[1]+pools[2]).pick_random())
			quote = "첫 타격 강화, 첫 피해 경감, 또는 " + extra.name
			_option("spin","팽이 돌리기","위의 세 가지 중 하나를 얻습니다. 한 번만 돌릴 수 있습니다.","events/top",extra.id)
			_option("pass","그대로 지나가기","팽이를 남겨 두고 마지막 세 방으로 갑니다.","events/doors")
		_:
			title = "물총새 약방" if encounter == "pharmacy" else "길가의 약병"
			quote = "약을 마실까요, 병째 가져갈까요?"
			_option("drink","지금 마시기","체력 14% 회복. 이미 가득 찼다면 다음 방에 보호막을 얻습니다.","events/pharmacy")
			_option("bottle","병째 챙기기","두 방 안에 처음 직접 타격하면 유리 조각이 퍼집니다.","events/bottle")
	return true

func resolve(option: Dictionary, arts: Node2D) -> String:
	var action: String = option.id
	var room: int = arts.room
	var reward := ""
	if action == "spin":
		action = ["strong","safe","learn"].pick_random()
		arts.flags.report = {"strong":"첫 타격 강화","safe":"첫 피해 경감","learn":DECK.CARDS[option.card][0]}[action]
	match action:
		"pass": pass
		"learn":
			reward = option.card
			bonus += 1
			if option.id != "spin": _rest(arts,0.04)
		"first","second": arts.grant(action,room+3)
		"heal","drink":
			if arts.hero.hp < arts.hero.max_hp: _rest(arts,0.14)
			else: arts.grant("safe" if action=="heal" else "ward",room+1)
		"letter": recommendation = true
		"pot":
			arts.flags.pot = false
			arts.grant("pot",room+2)
		"safe": arts.grant("safe",room+(2 if room==6 else 1))
		"lane","open": next_court = action
		"lights","kite","lampsafe","strong": arts.grant(action,room+1)
		_: arts.grant(action,room+2)
	var summary: String = option.description
	var duration: String = ""
	if action in ["first","second"]: duration = "세 방 동안 "
	if action in ["early","late","thread","repair"]: duration = "두 방 동안 "
	if duration: summary = duration + summary
	match action:
		"strong": summary = "다음 방에서 첫 타격의 피해가 48% 증가합니다."
		"safe" when option.id == "spin": summary = "다음 방 첫 피해가 55% 줄어듭니다."
		"learn": summary = DECK.CARDS[reward][1]
	var label: String = arts.flags.report if option.id == "spin" else option.name
	journal.append({"name":label, "tag":"%d번 방 · %s" % [room, title],
		"description":summary, "icon":option.art, "rank":3})
	return reward

# Post-room rest has a separate budget from in-room life steal.
func _rest(arts: Node2D, fraction: float) -> void:
	arts.healing_left = arts.hero.max_hp * fraction
	arts.hero.restore_health_fraction(fraction)
