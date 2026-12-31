extends RefCounted
## Shared art and geometry for the field and its overlay. World distances are
## independent of phone aspect ratio. Only the camera framing changes.
const EDGE := 624.0
const SHATTER := preload("res://assets/combat/shatter.svg")
const GLOW := preload("res://assets/combat/glow.svg")
const WAKE := preload("res://assets/combat/wake.svg")
const ROOT := "res://assets/combat/"
const Backdrop := preload("res://scripts/ui/backdrop.gd")
const FONT := preload("res://assets/fonts/NotoSansKR-Variable.ttf")
const INK := Color("#0c1027")
const GOLD := Color("#ffdf79")
const CYAN := Color("#77f4ff")

static func typeface() -> FontVariation:
	var face := FontVariation.new()
	face.base_font = FONT
	face.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 900}
	return face

# CanvasItem draw commands keep only a RID. Keep each shared sprite alive until
# the renderer has consumed the draw list, including room-only effects.
const FACES := ["knight","duelist","ranger","lancer","sentinel","warden"]
static var sprites := {}

static func sprite(id: String) -> Texture2D:
	if not sprites.has(id):
		if id in FACES:
			sprites[id] = load(ROOT + "portraits/" + id + ".png")
		elif id.get_slice("/",0) in ["cast","abilities","burst","events","weapons"]:
			sprites[id] = load(ROOT + id + ".png")
		else:
			sprites[id] = load(ROOT + id + ".svg")
	return sprites[id]

static func face_id(weapon: String) -> String:
	match weapon:
		"hammer": return "warden"
		"spear": return "lancer"
		"bow": return "ranger"
		_: return "duelist"

static func safe_rect(view: Vector2) -> Rect2:
	var rect := Rect2(Vector2.ZERO, view)
	if OS.has_feature("mobile"):
		var safe := Rect2(DisplayServer.get_display_safe_area())
		var ratio := view / Vector2(DisplayServer.window_get_size())
		if safe.has_area():
			rect = rect.intersection(Rect2(safe.position * ratio, safe.size * ratio))
	return rect

static func zoom(rect: Rect2) -> float:
	return minf(rect.size.x / 720.0, rect.size.y / 1240.0)

static func center(rect: Rect2) -> Vector2:
	return rect.get_center() + Vector2(0, 4 * zoom(rect))
