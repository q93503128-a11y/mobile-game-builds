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

func reset() -> void:
	remaining = 0.0
	quiet_until = 0.0
	caption = ""
	priority = 0
	badge = {}
	next.clear()

func tick(delta: float) -> void:
	if remaining <= 0: return
	remaining -= delta
	if remaining <= 0: badge = {}

func mark(field: Node2D, skill: String, title: String, at: Vector2, image: String, sound: String, source := "", major := false) -> void:
	var arts: Node2D = field.arts
	if not skill in arts.cards or field.transitioning: return
	var level := 2 if major else 1
	if arts.clock < quiet_until and (level <= priority or remaining > 0.18): return
	if arts.clock < float(next.get(skill,0.0)): return
	next[skill] = arts.clock + (5.0 if major else 8.0)
	quiet_until = arts.clock + 2.55
	remaining = HOLD
	priority = level
	serial += 1
	caption = title
	var first: String = Armory.ITEMS[arts.weapon_item][0] if source.is_empty() else Deck.CARDS[source][0]
	var art: String = Armory.weapon_art(arts.weapon_item) if source.is_empty() else "abilities/" + source
	badge = {"serial":serial, "caption":title, "first":art, "second":"abilities/"+skill,
		"pair":first + " + " + Deck.CARDS[skill][0], "major":major}
	field.audio.play(sound)
	# The strike already owns its contact flash. Leave the silhouette visible.
	field.fx.flash(image,at,212 if major else 173,0.0,0.38 if major else 0.31)
