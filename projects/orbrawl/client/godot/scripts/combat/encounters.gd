extends RefCounted
## Only encounters eligible on the first chapter. One roll at a safe threshold.
const TABLE := {
	3:["armory","forge"],6:["pot","tower"],10:["pharmacy","repair"],
	12:["letter"],15:["doors","lights","kite"],21:["top","forge","repair"]
}
const DECK := preload("res://scripts/combat/arts_deck.gd")
var met := []
var bonus := 0
var title := ""
var icon := ""
var quote := ""
var options: Array[Dictionary] = []
var next_court := ""
var recommendation := false

func _option(id: String, name: String, desc: String, symbol: String, card := "") -> void:
	options.append({"id":id,"name":name,"description":desc,"icon":symbol,"card":card,
		"event":title,"art":icon,"quote":quote,"rank":1 if options.is_empty() else 3,"tag":"선택"})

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
	met.append(encounter)
	options.clear()
	match encounter:
		"armory":
			title = "노을 무기고"
			icon = "twin"
			quote = "무기 하나를 골라. 약도 조금 챙겨 줄게."
			for key in [pools[0][0],links.pick_random()]:
				var card := DECK.card(key)
				_option("learn",card.name,card.description,card.icon,key)
		"forge":
			title = "뒤집힌 모루"
			icon = "hammer"
			quote = "다음 세 방, 첫 수를 볼까? 두 번째를 볼까?"
			_option("first","첫 수","방마다 첫 공격의 폭과 사거리를 늘립니다.","fury")
			_option("second","두 번째 수","처음 빗나간 뒤 다음 동작이 빨라지고 날과 탄이 넓어집니다.","wind")
		"pot":
			title = "달항아리 배달"
			icon = "parcel"
			quote = "두 문만 지나면 돼. 금이 가도 가져와."
			_option("safe","선불 받기","7·8방에서 첫 피해를 각각 줄입니다.","gear/frost")
			_option("pot","배달 맡기","7·8방에 표시한 벽을 적이 치면 금이 가요. 9~12방에 온달은 종, 조각달은 파편막을 줍니다.","parcel")
		"tower":
			title = "바람 종루"
			icon = "bell"
			quote = "두 방 동안 처음 튕긴 벽에 종이 걸려."
			_option("early","당겨 울리기","적이 그 벽을 치거나 쇠뇌 일반탄이 맞으면 즉시 울립니다.","shooter")
			_option("late","기다리기","다른 벽에 닿으면 더 넓게 울립니다.","bell")
		"letter":
			title = "제비꽃 우편소"
			icon = "letter"
			quote = "답장은 다음 문 너머로 보내 줄게."
			_option("heal","약 받기","체력을 회복합니다. 가득 찼다면 다음 방 첫 피해를 줄입니다.","vital")
			_option("letter","추천장 부치기","다음 레벨업에 연계 후보를 두 장까지 우선 제시합니다.","letter")
		"repair":
			title = "금실 수선방"
			icon = "gear/spool"
			quote = "두 방 동안 풀린 실밥도 깨진 조각도 맡겨 둬."
			_option("repair","이어 붙이기","다음 벽에서 조각을 회수합니다. 단검은 실이 한 바퀴 더 남습니다.","moon")
			_option("thread","풀어 쓰기","처음 막이 깨지거나 실을 끊을 때 금실이 튑니다.","dagger")
		"doors":
			title = "쌍둥이 문"
			icon = "door"
			quote = "다음 방에는 세 명이 기다리고 있어."
			_option("lane","긴 복도","위아래 벽이 가깝습니다. 망치와 벽 장치에 유리합니다.","hammer")
			_option("open","네모 마당","네 벽이 모두 열린 뜰에서 사방인과 원거리 공격을 노립니다.","ink")
		"lights":
			title = "꺼져 가는 등불"
			icon = "lantern"
			quote = "불이 꺼지기 전에 한 번만 스치면 돼."
			_option("lights","불씨 옮기기","둘을 켜면 두 방 동안 첫 특수기가 넓어져요. 하나면 첫 타격이 강해져요.","fury")
			_option("lampsafe","바로 밝히기","다음 방에서 첫 피해를 줄입니다.","gear/keeper")
		"kite":
			title = "꼬리 끊긴 연"
			icon = "paper_kite"
			quote = "저 연이 바람을 한 번 더 탔으면 좋겠어."
			_option("kite","줄 잇기","맞히면 두 방 동안 첫 탄이 커져요. 놓치면 첫 피해가 줄어요.","shuttle")
			_option("safe","꼬리 나누기","다음 방의 첫 피해를 줄입니다.","gear/wind")
		"top":
			title = "도깨비 팽이"
			icon = "top"
			var extra := DECK.card((pools[0]+pools[1]+pools[2]).pick_random())
			quote = "첫 타격 강화, 첫 피해 경감, 또는 " + extra.name
			_option("spin","팽이 돌리기","세 면 중 하나가 나옵니다. 한 번만 돌릴 수 있어요.","top",extra.id)
			_option("pass","그대로 지나가기","팽이를 남겨 두고 마지막 세 방으로 갑니다.","door")
		_:
			title = "물총새 약방" if encounter == "pharmacy" else "길가의 약병"
			icon = "vital"
			quote = "지금 마실래? 병째 들고 갈래?"
			_option("drink","지금 마시기","체력을 회복합니다. 가득 차면 다음 방에 보호막을 두릅니다.","vital")
			_option("bottle","병째 챙기기","두 방 안에 처음 직접 타격하면 유리 조각이 퍼집니다.","gear/gilt")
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
	return reward

# Post-room rest has a separate budget from in-room life steal.
func _rest(arts: Node2D, fraction: float) -> void:
	arts.healing_left = arts.hero.max_hp * fraction
	arts.hero.restore_health_fraction(fraction)
