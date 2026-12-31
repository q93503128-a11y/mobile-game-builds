extends RefCounted
## Receipts for completed links, independent of damage/charge processing.
## Don't steal the headline from a rare payoff for a routine follow-up.
const Deck := preload("res://scripts/combat/arts_deck.gd")
const Armory := preload("res://scripts/combat/armory.gd")
const HOLD := 1.48
var serial := 0
var caption := ""
var remaining := 0.0
var quiet_until := 0.0
var priority := 0
var next := {}
var badge := {}
# The weapon rack has its own timer. Equipment must never delay a skill pick
# or displace the cast / skill banner (which controls the impact hold).
var gear_cue := {}
var gear_left := 0.0
var gear_serial := 0

func show_gear(arts: Node2D, id: String, detail: String) -> void:
	var count: int = arts.copies(id)
	if not count or not arts.active_room or arts.arena.transitioning: return
	# Ignore bursts of repeated hits. Leave enough time to read the first cue.
	if gear_left > 0.0 and (id == gear_cue.id or gear_left > 0.68): return
	gear_serial += 1
	gear_left = 1.30
	gear_cue = {"serial":gear_serial,"id":id,"count":count,"detail":detail}

func reset() -> void:
	gear_left = 0.0
	gear_cue = {}
	remaining = 0.0
	quiet_until = 0.0
	caption = ""
	priority = 0
	badge = {}
	next.clear()

func tick(delta: float) -> void:
	if gear_left > 0:
		gear_left -= delta
		if gear_left <= 0: gear_cue = {}
	if remaining <= 0: return
	remaining -= delta
	if remaining <= 0: badge = {}

func _reserve(arts: Node2D, key: String, title: String, major: bool) -> bool:
	var level := 2 if major else 1
	# Character links can use a vacant title after a normal skill, but never
	# cut off a visible receipt or the quiet period of a major combination.
	var pair := key == "pair"
	if arts.clock < quiet_until and not (pair and remaining<=0 and priority==1):
		if level <= priority or remaining > 0.18: return false
	if arts.clock < float(next.get(key,0.0)): return false
	next[key] = arts.clock + (5.0 if major or pair else 8.0)
	quiet_until = arts.clock + 2.55
	remaining = HOLD
	priority = level
	serial += 1
	caption = title
	return true

func pairing(field: Node2D, title: String) -> bool:
	if field.transitioning or not _reserve(field.arts,"pair",title,false): return false
	var id: String = field.arts.weapon_item
	var name: String = field.power.Cast.NAMES[field.power.index]
	badge = {"serial":serial, "caption":title, "first":"cast/"+field.power.kind,
		"second":"gear/"+id, "pair":name+" + "+Armory.ITEMS[id][0], "major":false}
	return true

func mark(field: Node2D, skill: String, title: String, at: Vector2, image: String, sound: String, source := "", major := false) -> void:
	var arts: Node2D = field.arts
	if not skill in arts.cards or field.transitioning: return
	if not _reserve(arts,skill,title,major): return
	var first: String = Armory.ITEMS[arts.weapon_item][0] if source.is_empty() else Deck.CARDS[source][0]
	var art: String = "gear/"+arts.weapon_item if source.is_empty() else "abilities/" + source
	badge = {"serial":serial, "caption":title, "first":art, "second":"abilities/"+skill,
		"pair":first + " + " + Deck.CARDS[skill][0], "major":major}
	field.audio.play(sound)
	# The strike already owns its contact flash. Leave the silhouette visible.
	field.fx.flash(image,at,212 if major else 173,0.0,0.38 if major else 0.31)
