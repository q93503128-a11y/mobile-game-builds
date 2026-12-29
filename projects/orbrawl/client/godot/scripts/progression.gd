extends "res://scripts/combat/armory.gd"
## Persistent inventory. Only item keys cross into the combat effect system.
## These tuning values are local playtest settings, never store prices.
const VERSION := 1
const STEPS := ["에픽", "에픽 +1", "에픽 +2", "전설", "전설 +1", "전설 +2", "전설 +3"]
const LEGEND := 3
const ATTRIBUTES := ["attack", "defense", "max_hp"]
const TRAIN := Vector3i(2, 1, 10)
const BASE := {
	"weapon": Vector3i(8,0,0), "armor": Vector3i(0,0,40),
	"ring": Vector3i(2,1,0), "charm": Vector3i(0,1,10)
}
const STEP := {
	"weapon": Vector3i(2,0,0), "armor": Vector3i(0,0,10),
	"ring": Vector3i(1,1,0), "charm": Vector3i(0,1,5)
}
const GOALS := [3, 6, 9, 12]
const BOXES := ["reward_chest_purple", "reward_chest_gold"]
const LIMIT := 20

var equipped := {}
var pieces := {}
var worn := {}
var levels := {}
var trained := {}
var boxes := [5, 0]
var serial := 0
var revision := 0

func _init() -> void:
	for slot in SLOTS: levels[slot] = 0
	for key in ATTRIBUTES: trained[key] = 0
	worn.weapon = _give("dawn")
	_give("dawn")
	_sync()

func _give(id: String, step := 0) -> int:
	serial += 1
	pieces[serial] = {"id":id, "step":step}
	return serial

func _sync() -> void:
	equipped.clear()
	for slot in SLOTS:
		if worn.has(slot): equipped[slot] = pieces[worn[slot]].id
	revision += 1

func write(cfg: ConfigFile) -> void:
	cfg.set_value("equipment", "version", VERSION)
	cfg.set_value("equipment", "pieces", pieces.duplicate(true))
	cfg.set_value("equipment", "worn", worn.duplicate())
	cfg.set_value("equipment", "levels", levels.duplicate())
	cfg.set_value("equipment", "boxes", boxes.duplicate())
	cfg.set_value("equipment", "serial", serial)
	cfg.set_value("growth", "trained", trained.duplicate())

func read(cfg: ConfigFile) -> void:
	if not cfg.has_section_key("equipment", "pieces"): return
	var stored: Dictionary = cfg.get_value("equipment", "pieces")
	var slots: Dictionary = cfg.get_value("equipment", "worn", {})
	var saved_levels: Dictionary = cfg.get_value("equipment", "levels", {})
	var stats: Dictionary = cfg.get_value("growth", "trained", {})
	serial = maxi(0, int(cfg.get_value("equipment", "serial", 0)))
	pieces.clear()
	worn.clear()
	for uid in stored:
		var row = stored[uid]
		if uid is int and uid > 0 and row is Dictionary and ITEMS.has(row.get("id")):
			pieces[uid] = {"id":row.id, "step":clampi(int(row.get("step",0)),0,STEPS.size()-1)}
			serial = maxi(serial, uid)
	for slot in SLOTS:
		levels[slot] = clampi(int(saved_levels.get(slot,0)),0,LIMIT)
		var uid = slots.get(slot)
		if fits(slot,uid) and uid not in worn.values(): worn[slot] = uid
	if not worn.has("weapon"):
		for uid in pieces:
			if fits("weapon",uid):
				worn.weapon = uid
				break
		if not worn.has("weapon"): worn.weapon = _give("dawn")
	for key in ATTRIBUTES: trained[key] = clampi(int(stats.get(key,0)),0,LIMIT)
	var saved: Array = cfg.get_value("equipment", "boxes", [])
	for i in boxes.size(): boxes[i] = maxi(0,int(saved[i])) if i < saved.size() else 0
	_sync()

func fits(slot: String, uid: Variant) -> bool:
	return slot in SLOTS and pieces.has(uid) and kind(pieces[uid].id) == slot.get_slice("_",0)

func describe(uid: int) -> Dictionary:
	var piece: Dictionary = pieces[uid]
	var entry := item(piece.id)
	entry.uid = uid
	entry.step = piece.step
	entry.rarity = "전설" if piece.step >= LEGEND else "영웅"
	entry.grade = STEPS[piece.step]
	entry.slot = worn.find_key(uid)
	return entry

func catalog() -> Dictionary:
	var slots := {}
	var inventory := []
	for slot in SLOTS:
		if slot in worn:
			slots[slot] = describe(worn[slot])
			inventory.append(slots[slot])
	var ids := pieces.keys()
	ids.reverse()
	for uid in ids:
		if uid not in worn.values(): inventory.append(describe(uid))
	return {"slots":slots, "inventory":inventory}

func contribution(uid: int, level: int, rank := -1) -> Vector3i:
	if not pieces.has(uid): return Vector3i.ZERO
	var piece: Dictionary = pieces[uid]
	var group := kind(piece.id)
	if rank < 0: rank = piece.step
	var value: Vector3i = BASE[group] + STEP[group] * (level + rank)
	# Legend unlocks a second copy of the base line, separate from slot levels.
	if rank >= LEGEND: value += BASE[group]
	return value

func bonus() -> Vector3i:
	# Old profiles include the starting sword in their recorded attack.
	var result: Vector3i = -BASE.weapon
	for slot in worn: result += contribution(worn[slot],levels[slot])
	for i in ATTRIBUTES.size(): result[i] += trained[ATTRIBUTES[i]] * TRAIN[i]
	return result

func total_training() -> int:
	return trained.attack + trained.defense + trained.max_hp

func grant_checkpoints(count: int) -> void:
	boxes[0] += clampi(count,0,2)
	if count >= 3: boxes[1] += 1
	revision += 1

func family(id: String) -> int:
	return int(ITEMS[id][2])

func price(key: String) -> Vector2i:
	if trained.has(key): return Vector2i(300 * (1 + trained[key]),0)
	return Vector2i(150 * (1 + levels[key]), 2 + levels[key])

# Each recipe is reversible. No equipped material, different item or other
# family can be selected. Promoting to legend takes a second epic +2.
func ingredient(step: int) -> int:
	if step == LEGEND - 1: return LEGEND - 1
	return LEGEND if step >= LEGEND else 0

func material(uid: int) -> int:
	var target: Dictionary = pieces[uid]
	if target.step >= STEPS.size()-1: return 0
	for other in pieces:
		if other == uid or other in worn.values(): continue
		var row: Dictionary = pieces[other]
		if target.id == row.id and row.step == ingredient(target.step): return other
	return 0

# Returns an invalid cost on rejection. The profile commits inventory and
# wallet together, with the cost recomputed here instead of trusting a label.
func apply(action: String, key: String, uid: int, wallet: Vector2i) -> Vector2i:
	var reject := Vector2i(-1,-1)
	var cost := Vector2i.ZERO
	match action:
		"choose":
			if key not in ITEMS: return reject
			var box := family(key)
			if boxes[box] < 1: return reject
			boxes[box] -= 1
			_give(key)
		"equip":
			if not fits(key,uid) or uid in worn.values(): return reject
			worn[key] = uid
		"remove":
			if key == "weapon" or worn.get(key) != uid: return reject
			worn.erase(key)
		"upgrade", "train":
			var training := action == "train"
			var target := trained if training else levels
			if not target.has(key) or target[key] >= LIMIT: return reject
			if not training and worn.get(key) != uid: return reject
			cost = price(key)
			if wallet.x < cost.x or wallet.y < cost.y: return reject
			target[key] += 1
			if training and total_training() in GOALS:
				boxes[int(total_training()==GOALS.back())] += 1
		"fuse":
			if not pieces.has(uid): return reject
			var other := material(uid)
			if other == 0: return reject
			pieces.erase(other)
			pieces[uid].step += 1
		"split":
			if not pieces.has(uid) or pieces[uid].step <= 0: return reject
			pieces[uid].step -= 1
			_give(pieces[uid].id, ingredient(pieces[uid].step))
		_:
			return reject
	_sync()
	return cost
