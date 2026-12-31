extends RefCounted
## One profile, one active character. A trial never enters this model.
const IDS := ["rowan","rico","mano","areun","danhong","boreum"]
const TIERS := ["희귀","영웅","전설"]
const NAMES := ["로완","리코","마노","아른","단홍","보름"]
const TITLES := ["초록의 기사","물방울 슬라임","현무암 골렘","등불 유령","불씨룡","달버섯"]
const MOVES := ["맞받아치기","이중 바운드","돌팔매","사이걸음","도화선","달우산"]
const TINT := ["#ffb087","#57ffef","#ffcc5f","#d5b2ff","#ff9475","#ffec91"]
const EFFECTS := ["whip","jelly","crag","wisp","fuse","mooncap"]
const RULES := [
	"일반 무기나 화살 피해를 줄이고\n다음 공격을 앞당겨요.",
	"외벽 앞에 젤리막을 펼쳐\n같은 벽을 두 번 찍어요.",
	"직격으로 적을 멀리 밀어요.\n망치는 머리로 맞히세요.",
	"적 하나를 통과해요. 보스와 돌진 적은\n튕긴 뒤 잔상으로 베어요.",
	"적을 맞힌 자리에 불씨를 심고\n다음 벽에서 불길을 이어요.",
	"빈 갓을 밟으면 보호막을 얻어요.\n적이 밟거나 이미 막이 있으면 터져요."
]
const TRAITS := [
	["받는 밀림도 감소","반격 적중 시 교차 베기","반격이 빗나가면 한 번 더 기회"],
	["두 번째 벽에서 가속","왕복 끝에 물방울 폭발","탈출 후 직격하면 다른 벽에서 한 번 더"],
	["벽에 부딪히면 돌 파편","다른 적에게 밀림 전달","두 번째 적도 벽에서 파편 발동"],
	["통과 중 첫 타격 완화","통과 중 직격하면 잔상 베기","통과 직후까지 잔상 유지"],
	["불씨가 발밑을 태움","적을 꿰면 끝에서 폭발","잔불로도 두 번째 관통 시 양끝 폭발"],
	["갓이 더 오래 유지","보호막을 얻을 때도 폭발","갓이 시들 때도 폭발"]
]
const PAIRS := [
	"백로의 긴 찌르기를 한발 빨리",
	"새벽의 검으로 벽마다 검기 충전",
	"여진으로 밀어 벽에 충격파",
	"쪽가위의 반대 날로 엇갈려 베기",
	"기러기의 깃과 불길을 교차",
	"봉선화의 싹 사이에 달우산"
]
# Isolated tuning for the local chapter build. No payment or shop grants.
const PRICES := [50,30,30,60,90,120]
const RICO_GEMS := 900
const WEEKLY := [10,5,5]
const VERSION := 1
var active := "rowan"
var ranks := {"rowan":0}
var pieces := [0,0,0]
var cleared := -1
var claimed := -1

static func grade(id: String) -> int:
	return IDS.find(id) >> 1

static func perk(id: String, rank: int) -> String:
	match rank:
		0: return "영입 즉시 고유 능력 개방"
		1: return "전투 시작 시 매듭 하나 충전"
		4: return "12·24번째 방에서 매듭 하나 충전"
		_: return TRAITS[IDS.find(id)][[2,3,5].find(rank)]

static func week() -> int:
	# Monday, 00:00 UTC. Local preview, not a server entitlement.
	return floori((Time.get_unix_time_from_system()+259200.0)/604800.0)

func note_checkpoint() -> void:
	cleared = maxi(cleared,week())

func available() -> bool:
	return cleared == week() and claimed < cleared

func rank_of(id: String) -> int:
	return ranks.get(id,-1)

func change(action: String, id: String, expected: int, wallet: int) -> bool:
	if id not in IDS or expected != rank_of(id): return false
	var tier := grade(id)
	match action:
		"select":
			if expected < 0 or id == active: return false
			active = id
		"claim":
			if not available(): return false
			claimed = cleared
			pieces[tier] += WEEKLY[tier]
		"gems":
			if id != "rico" or expected >= 0 or wallet < RICO_GEMS: return false
			ranks[id] = 0
		"pieces":
			if expected >= 5 or pieces[tier] < PRICES[expected+1]: return false
			pieces[tier] -= PRICES[expected+1]
			ranks[id] = expected+1
		_: return false
	return true

func write(cfg: ConfigFile) -> void:
	cfg.set_value("cast","version",VERSION)
	cfg.set_value("cast","active",active)
	cfg.set_value("cast","stars",ranks.duplicate())
	cfg.set_value("cast","pool",pieces.duplicate())
	cfg.set_value("cast","cleared",cleared)
	cfg.set_value("cast","claimed",claimed)

func read(cfg: ConfigFile) -> void:
	var data = cfg.get_value("cast","stars",{})
	ranks = {"rowan":0}
	for id in IDS:
		if data is Dictionary and data.get(id) is int and data[id] >= 0:
			ranks[id] = mini(5,data[id])
	var selected = cfg.get_value("cast","active","rowan")
	active = selected if ranks.has(selected) else "rowan"
	var pool = cfg.get_value("cast","pool",[])
	pieces = [0,0,0]
	for i in pieces.size():
		if pool is Array and pool.size()>i and pool[i] is int: pieces[i] = maxi(0,pool[i])
	cleared = int(cfg.get_value("cast","cleared",-1))
	claimed = int(cfg.get_value("cast","claimed",-1))
