extends TextureRect
## Full-bleed scenery. Keep the same crop in battle and on the result screen.
func _init() -> void:
	texture = preload("res://assets/ui/backgrounds/sunset_terrace.png")
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	mouse_filter = MOUSE_FILTER_IGNORE
