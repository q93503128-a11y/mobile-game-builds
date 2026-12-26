extends RefCounted

# Three stable payout IDs. The save file and currencies predate the longer run.
const MILESTONES: Array[Dictionary] = [
	{"room":3, "title":"첫 관문", "kind":"room", "reward":{"gold":100, "gems":0, "parts":0}},
	{"room":12, "title":"쌍둥이 문", "kind":"boss", "reward":{"gold":150, "gems":3, "parts":0}},
	{"room":24, "title":"수호자", "kind":"boss", "reward":{"gold":260, "gems":12, "parts":8}}
]
# Room title, formation, total HP budget, EXP, court. The two bosses have separate HP.
const ROOMS := [
	["첫 대결","s",45,7,""], ["연속 난투","pb",126,9,""], ["등 뒤의 틈","g",100,10,""],
	["빈 활터","b",112,13,""], ["엇갈린 칼날","ss",178,27,""], ["돌기둥","p",148,15,"post"],
	["종지기","e",280,25,""], ["양쪽의 시위","bb",180,21,"crossfire"], ["방패와 창","gp",230,26,""],
	["엄호 사격","sb",250,21,""], ["좁은 회랑","sp",255,35,"lane"], ["두 짝 문지기","GG",590,41,""],
	["바람 뜰","bs",300,29,""], ["돌무더기","ps",310,69,"stones"], ["돌파","r",313,34,""],
	["삼각 포위","ssp",395,44,""], ["맞은편 궁수","bb",285,43,"crossfire"], ["철퇴","h",343,55,""],
	["두 번째 종","eb",586,67,""], ["기둥 사이","pp",394,44,"stones"], ["맞바람","ss",413,53,""],
	["마지막 호위","gsp",506,61,""], ["긴 사선","bp",471,38,""], ["회랑의 수호자","H",1080,60,""]
]
const UNITS := {
	"s":["잿불 검사","sword",196,30,34], "b":["숲의 궁수","bow",208,30,32],
	"g":["방패병","sword",179,30,38], "p":["황혼 창병","spear",202,32,32],
	"r":["돌격대장","spear",193,43,43], "h":["철퇴병","hammer",167,36,43],
	"e":["종지기","hammer",172,34,45], "G":["문지기","sword",182,36,43],
	"H":["수호자","hammer",174,45,51]
}

static func encounters() -> Array[Dictionary]:
	return MILESTONES.duplicate(true)

static func rooms() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for row in ROOMS:
		var enemies := []
		var count: int = row[1].length()
		for i in count:
			var tag: String = row[1][i]
			var unit: Array = UNITS[tag]
			var boss := tag in ["G","H"]
			enemies.append({"name":unit[0],"weapon":unit[1],"speed":unit[2],"attack":unit[3],"radius":unit[4],
				"hp":float(row[2])/count,"defense":12 if boss else 6,
				"xp":floori(float(row[3])/count)+(1 if i<row[3]%count else 0),
				"boss":boss, "guard":tag in ["g","G"], "elite":tag=="e","reverse":i==1, "rush":tag=="r"})
		result.append({"title":row[0],"enemies":enemies,"shape":row[4]})
	return result
