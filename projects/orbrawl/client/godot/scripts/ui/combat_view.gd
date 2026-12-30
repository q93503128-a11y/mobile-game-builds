extends Control
## Combat-only view. Anchored to the same safe area and canvas as the arena.
const Cast := preload("res://scripts/roster.gd")
const Art := preload("res://scripts/combat/duel_art.gd")
const Sound := preload("res://scripts/combat/duel_audio.gd")
const Run := preload("res://scripts/run_director.gd")
const KIT := "res://assets/ui/atlas_rpg/"
const CURRENCY := "res://assets/home/capybara_review/icons/currency_"
const SOFT := Color("#d2d8ff")
const WARM := Color("#ff9985")
const Armory := preload("res://scripts/combat/armory.gd")
const Deck := preload("res://scripts/combat/arts_deck.gd")
const ACCENT := [Color("#87ffbc"),Art.CYAN,Color("#e3a8ff"),Art.GOLD]

var page := Control.new()
var host: Control
var ui_font := Art.typeface()
var refs := {}
var stage := 0
var mode: String
var half := 0.0
var expanded := false
var snapshot := {}
var options: Array
var account: Node
var room_count := 0
var reading := false
var category := -1
var inspected := -1
var entries: Array[Dictionary] = []
var chain_pop: Tween

func mount(parent_ui: Control, view_mode: String) -> void:
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	host = parent_ui
	mode = view_mode
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE if mode == "field" else MOUSE_FILTER_STOP
	if mode != "field":
		if mode == "result":
			var sky := Art.Backdrop.new()
			sky.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
			add_child(sky)
		var veil := ColorRect.new()
		veil.color = Color("#0d0b2bca") if mode != "result" else Color("#19134099")
		veil.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		add_child(veil)
	page.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(page)
	_layout()
	resized.connect(_layout)

func _layout() -> void:
	var rect := Art.safe_rect(size)
	if not rect.has_area():
		return
	var factor := Art.zoom(rect)
	half = rect.size.y / (2 * factor)
	page.position = Art.center(rect) - Vector2(360 * factor, 0)
	page.scale = Vector2.ONE * factor
	expanded = half > 714
	refs.clear()
	for child in page.get_children():
		page.remove_child(child)
		child.queue_free()
	if reading or mode == "pause":
		_book()
		return
	match mode:
		"field": _hud()
		"pick": _pick()
		"result": _result()
		"abandon": _abandon()

func _place(node: Control, box: Rect2, parent: Control) -> void:
	node.position = box.position
	node.size = box.size
	node.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(node)

func _tex(key: String) -> Texture2D:
	if key.begins_with("@"):
		return load(KIT + key.substr(1) + ".svg")
	if key.begins_with("$"):
		return load(CURRENCY + key.substr(1) + ".png")
	return Art.sprite(key)

func _icon(key: String, box: Rect2, into: Control = page) -> TextureRect:
	var img := TextureRect.new()
	img.texture = _tex(key)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_place(img, box, into)
	return img

func _surface(key: String, box: Rect2, edge: int = 28, into: Control = page) -> NinePatchRect:
	var panel := NinePatchRect.new()
	panel.texture = _tex(key)
	for side in 4:
		panel.set_patch_margin(side, edge)
	_place(panel, box, into)
	return panel

func _label(caption: String, box: Rect2, pixels: int, tint := Color.WHITE, into: Control = page, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := Label.new()
	label.horizontal_alignment = align
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font", ui_font)
	label.add_theme_font_size_override("font_size", pixels)
	label.add_theme_color_override("font_color", tint)
	label.add_theme_color_override("font_outline_color", Art.INK)
	label.add_theme_constant_override("outline_size", maxi(5, roundi(pixels * 0.18)))
	label.add_theme_constant_override("line_spacing", -4)
	_place(label, box, into)
	label.text = caption
	return label

func _action(caption: String, box: Rect2, handler: Callable, style: String) -> Button:
	var button := Button.new()
	button.flat = true
	button.accessibility_name = caption
	for state in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_place(button, box, page)
	button.mouse_filter = MOUSE_FILTER_STOP
	button.pivot_offset = box.size * 0.5
	if style == "pause":
		_icon("pause", Rect2(6, 6, 80, 80), button)
	elif style == "choice":
		_icon("choice", Rect2(Vector2.ZERO, box.size), button)
	elif style != "tile":
		_surface("@" + style, Rect2(Vector2.ZERO, box.size), 27, button)
		if style.begins_with("key_"):
			_label(caption, Rect2(Vector2(0,-6), box.size), 30 if box.size.x < 300 else 34, Color.WHITE, button)
	button.button_down.connect(func() -> void: button.scale = Vector2.ONE * 0.96)
	button.button_up.connect(func() -> void: button.scale = Vector2.ONE)
	if handler.is_valid():
		button.pressed.connect(handler)
	else:
		button.disabled = true
		button.modulate = Color("#aaaaca")
	return button

func _meter(box: Rect2, key: String) -> TextureProgressBar:
	_surface("@track", box, 12)
	var bar := TextureProgressBar.new()
	bar.texture_progress = _tex(key)
	bar.max_value = 1
	bar.step = 0.0
	bar.nine_patch_stretch = true
	_place(bar, box.grow(-6), page)
	return bar

func _clock(seconds: int) -> String:
	return "%02d:%02d" % [floori(seconds / 60.0), seconds % 60]

func _hud() -> void:
	if snapshot.is_empty():
		return
	stage = snapshot.stage_index
	var extra := half - 620.0
	var top := -half + 8 + extra * 0.17
	refs.banner = _icon("banner", Rect2(145, top, 430, 94))
	refs.room_name = _label("1-%s   %s" % [stage, snapshot.stage_title], Rect2(172, top + 6, 376, 62), 28 if stage >= 10 or snapshot.boss else 32, Art.GOLD)
	refs.link = _icon("link_banner",Rect2(125,top,470,98))
	refs.link.pivot_offset = Vector2(235,49)
	refs.link.visible = false
	refs.link_id = -1
	refs.first = _icon("dormant",Rect2(22,17,62,62),refs.link)
	refs.second = _icon("dormant",Rect2(386,17,62,62),refs.link)
	refs.link_name = _label("",Rect2(116,5,238,50),35,Art.GOLD,refs.link)
	refs.link_pair = _label("",Rect2(98,46,274,39),24,Color.WHITE,refs.link)
	refs.timer = _label("", Rect2(10, top + 15, 134, 58), 32)
	refs.pause = _action("일시정지", Rect2(609, top, 92, 92), host.pause_requested.emit, "pause")
	var y := top + 100 + extra * 0.22
	_icon("plaque", Rect2(16, y, 688, 116))
	var index := Cast.IDS.find(snapshot.get("character","rowan"))
	refs.halo = _icon("glow",Rect2(7,y-10,136,136))
	refs.halo.modulate = Color(Cast.TINT[index])
	refs.portrait = _icon("cast/"+Cast.IDS[index],Rect2(30,y+13,90,90))
	refs.portrait.pivot_offset = Vector2(45,45)
	refs.action = _icon("burst/"+Cast.EFFECTS[index],Rect2(248,y+2,76,48))
	refs.action.visible = false
	refs.casts = snapshot.get("casts",0)
	var who: String = Cast.NAMES[index] + (" 체험" if snapshot.get("trial",false) else " %d성" % snapshot.get("stars",0))
	_label(who,Rect2(115,y+12,132,40),26,Color(Cast.TINT[index]))
	refs.knots = []
	for n in 2: refs.knots.append(_icon("charge",Rect2(248+n*38,y+13,36,36)))
	refs.life = _meter(Rect2(115, y + 51, 213, 40), "blue")
	refs.hp = _label("", Rect2(115, y + 44, 213, 50), 26)
	_icon("twin", Rect2(332, y + 28, 56, 56))
	refs.enemy_icon = _icon("duelist", Rect2(0, 0, 90, 90))
	refs.partner = _icon("ranger", Rect2(620, y + 44, 65, 65))
	refs.enemy_origin = Vector2(599, y + 13)
	refs.enemy = _label("", Rect2(396, y + 15, 206, 38), 26, WARM)
	refs.enemy_life = _meter(Rect2(392, y + 51, 211, 40), "coral")
	refs.enemy_hp = _label("", Rect2(392, y + 44, 211, 50), 26)
	if expanded:
		var line := (y + 116 - 405) * 0.5
		_surface("@track", Rect2(47, line - 8, 626, 16), 7)
		for i in snapshot.stage_count:
			var x: float = 57 + 607.0 * i / maxf(1, snapshot.stage_count - 1)
			var boss_room: bool = i + 1 in [12,24]
			var size_px := 42 if boss_room else (31 if i+1 == stage else 20)
			var key := ("sentinel" if i==11 else "warden") if boss_room else ("@tick" if i+1 < stage else "charge")
			var gem := _icon(key, Rect2(x-size_px*0.5,line-size_px*0.5,size_px,size_px))
			if i + 1 > stage: gem.modulate = Color(0.49,0.48,0.73)
			if i + 1 == stage: gem.modulate = Art.GOLD
	y = 362 + extra * 0.19
	refs.level = _label("", Rect2(15, y, 112, 55), 32, Art.GOLD)
	refs.exp = _meter(Rect2(130, y + 7, 558, 42), "jade")
	refs.xp = _label("", Rect2(130, y + 1, 558, 52), 26)
	y += 63 + extra * 0.12
	var pad := extra * 0.125
	y += pad
	_icon("rack", Rect2(22, y, 676, 164))
	refs.flare = _icon("glow", Rect2(40, y + 8, 144, 144))
	refs.weapon_pic = _icon(snapshot.weapon_art, Rect2(58, y + 24, 111, 111))
	refs.source = _icon("dormant",Rect2(58,y+27,105,105))
	refs.source.pivot_offset = refs.source.size*0.5
	refs.source_count = _label("",Rect2(101,y+84,69,50),30,Art.GOLD)
	refs.source_serial = -1
	refs.blade = _label("검기", Rect2(167, y + 15, 207, 55), 32, Art.CYAN)
	refs.charges = []
	if snapshot.weapon != "sword":
		refs.armor = _label("", Rect2(154,y+74,244,52),26,SOFT)
	for i in (snapshot.charge_max if snapshot.weapon == "sword" else 0):
		refs.charges.append(_icon("charge", Rect2(178 + i * 64, y + 74, 57, 57)))
	refs.chain = _label("",Rect2(404,y+12,264,72),42,Art.GOLD)
	refs.damage = _label("",Rect2(402,y+83,272,54),27,Color.WHITE)
	refs.skills = []
	for i in 2:
		var x := 429 + i * 133
		var socket := _icon("skill_rim", Rect2(x, y + 10, 100, 100))
		var img := _icon("dormant", Rect2(x + 10, y + 20, 80, 80))
		var caption := _label("", Rect2(x - 16, y + 105, 132, 40), 27, SOFT)
		refs.skills.append({"frame": socket, "image": img, "caption": caption})
	if expanded:
		refs.hint = _label("", Rect2(22, (y + 165 + half) / 2 - 44, 676, 80), 27, SOFT)
		refs.hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	refresh(snapshot)

func _show_link(badge: Dictionary) -> void:
	refs.room_name.visible = badge.is_empty()
	refs.banner.visible = badge.is_empty()
	refs.link.visible = not badge.is_empty()
	if badge.is_empty() or refs.link_id == badge.serial: return
	refs.link_id = badge.serial
	refs.first.texture = _tex(badge.first)
	refs.second.texture = _tex(badge.second)
	refs.link_name.text = badge.caption
	refs.link_pair.text = badge.pair
	refs.link_name.add_theme_color_override("font_color", Art.GOLD if badge.major else Art.CYAN)
	refs.link.scale = Vector2(0.80,0.92)
	var pop: Tween = refs.link.create_tween()
	pop.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS if snapshot.state==Run.RunState.IMPACT_BEAT else Tween.TWEEN_PAUSE_STOP)
	pop.tween_property(refs.link,"scale",Vector2.ONE,0.19).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _weapon_rack(data: Dictionary) -> void:
	var cue: Dictionary = data.get("gear_cue",{})
	var lit := not cue.is_empty()
	if refs.source.visible and not lit:
		refs.blade.add_theme_color_override("font_color",Art.CYAN)
	refs.source.visible = lit
	refs.source_count.visible = lit and cue.count > 1
	refs.weapon_pic.visible = not lit
	if not lit:
		refs.blade.text = _signature(data) if data.pulse > 0 else data.weapon_name
		return
	if refs.source_serial == cue.serial: return
	refs.source_serial = cue.serial
	refs.source.texture = Art.sprite("gear/" + cue.id)
	refs.source_count.text = "×%d" % cue.count
	refs.blade.text = "검기 회귀" if cue.id == "mirror" else Armory.ITEMS[cue.id][0]
	refs.blade.add_theme_color_override("font_color",Art.GOLD)
	var arrival: Tween = refs.source.create_tween()
	arrival.set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	arrival.tween_property(refs.source,"scale",Vector2.ONE,0.19).from(Vector2.ONE*0.66).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func refresh(data: Dictionary) -> void:
	snapshot = data
	if stage != data.stage_index:
		_layout()
		return
	if refs.is_empty():
		return
	var armed: bool = data.get("knots",0)==2
	var casting: bool = data.get("casting",false)
	refs.halo.visible = armed or casting
	refs.action.visible = casting
	if refs.casts != data.get("casts",0):
		refs.casts = data.casts
		refs.portrait.scale = Vector2.ONE * 1.15
		var punch: Tween = refs.portrait.create_tween()
		punch.set_pause_mode(Tween.TWEEN_PAUSE_STOP)
		punch.tween_property(refs.portrait,"scale",Vector2.ONE,0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for n in 2:
		refs.knots[n].visible = not casting
		refs.knots[n].modulate = Color.WHITE if n<data.get("knots",0) else Color("#55546a")
	_show_link(data.get("resonance",{}))
	refs.timer.text = _clock(data.elapsed_seconds)
	refs.pause.disabled = data.state != Run.RunState.FIGHTING
	refs.life.value = data.player_hp / data.player_max_hp
	refs.hp.text = "%d / %d" % [ceili(data.player_hp), ceili(data.player_max_hp)]
	var pair: bool = data.rivals.size() > 1
	refs.partner.visible = pair
	refs.enemy_icon.position = refs.enemy_origin + (Vector2(-4, -5) if pair else Vector2.ZERO)
	refs.enemy_icon.size = Vector2.ONE * (67 if pair else 90)
	if pair:
		refs.partner.texture = Art.sprite(data.rivals[1].face)
	var total := 0.0
	var capacity := 0.0
	for rival in data.rivals:
		total += rival.hp
		capacity += rival.max_hp
	if data.rivals.is_empty():
		refs.enemy.text = "구간 돌파"
	elif pair:
		refs.enemy.text = "%s  ·  %d" % [data.stage_title,data.rivals.size()]
	else:
		refs.enemy.text = data.rivals[0].name
	if data.rivals.is_empty():
		refs.enemy_icon.texture = _tex("@tick")
	else:
		refs.enemy_icon.texture = Art.sprite(data.rivals[0].face)
	refs.enemy_life.value = total / maxf(capacity, 1)
	refs.enemy_hp.text = "%d / %d" % [ceili(total), ceili(capacity)]
	if data.rivals.is_empty():
		refs.enemy_hp.text = "완주" if stage == data.stage_count else "다음 방으로"
	refs.level.text = "Lv. %d" % data.level
	# During the impact hold the director still owns the unspent XP.
	var shown_xp := mini(data.xp, data.xp_next)
	refs.exp.value = float(shown_xp) / data.xp_next
	refs.xp.text = "레벨 업!" if data.state == Run.RunState.IMPACT_BEAT else "EXP   %d / %d" % [shown_xp, data.xp_next]
	_weapon_rack(data)
	if refs.has("armor"):
		refs.armor.text = "보호막  %d" % ceili(data.shield) if data.shield>0 else "스킬  %d" % data.skills.size()
	refs.flare.modulate = Color(Art.CYAN, 0.14 + 0.14 * data.charge + data.pulse)
	for i in refs.charges.size():
		refs.charges[i].modulate = Color.WHITE if data.pulse > 0 or i < data.charge else Color("#6b7290")
	var streak: bool = data.get("chain",0) >= 3
	refs.chain.visible = streak
	refs.damage.visible = streak
	if streak:
		var label := "%d 연타" % data.chain
		if label != refs.chain.text:
			refs.chain.text = label
			if chain_pop and chain_pop.is_valid(): chain_pop.kill()
			refs.chain.pivot_offset = refs.chain.size/2
			refs.chain.scale = Vector2.ONE * 1.16
			chain_pop = refs.chain.create_tween()
			chain_pop.tween_property(refs.chain,"scale",Vector2.ONE,0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			refs.chain.add_theme_color_override("font_color",Art.GOLD if data.chain < 10 else WARM)
		refs.damage.text = "누적 피해  %d" % data.damage
	for i in refs.skills.size():
		var cell: Dictionary = refs.skills[i]
		cell.frame.visible = not streak
		cell.image.visible = not streak
		cell.caption.visible = not streak
		if streak: continue
		if i < data.icons.size():
			var entry := Deck.card(data.icons[data.icons.size()-mini(2,data.icons.size())+i])
			cell.frame.modulate = ACCENT[entry.rank]
			cell.image.texture = _tex(entry.icon)
			cell.caption.text = entry.name
			cell.caption.add_theme_color_override("font_color", ACCENT[entry.rank])
		else:
			cell.caption.text = "Lv. %d" % (i + 2)
	if refs.has("hint"):
		var prompt: String = data.get("ability_hint","")
		refs.hint.add_theme_color_override("font_color",refs.halo.modulate if not prompt.is_empty() else SOFT)
		if not prompt.is_empty():
			refs.hint.text = prompt
		elif not data.get("gear_cue",{}).is_empty():
			refs.hint.text = data.gear_cue.detail
		elif streak and not data.last_skill.is_empty():
			refs.hint.text = Deck.CARDS[data.last_skill][0] + "  ·  연계 적중"
		else:
			refs.hint.text = data.hint

# Keep particles and verb endings together in Korean. Among equally short
# wraps prefer balanced lines, so a trailing syllable never gets its own line.
func _prose(label: Label, caption: String) -> void:
	var words := caption.split(" ",false)
	var n := words.size()
	var px := label.get_theme_font_size("font_size")
	var width := label.size.x-4.0
	var costs := PackedFloat64Array()
	var lines := PackedStringArray()
	costs.resize(n+1)
	lines.resize(n+1)
	for i in range(n-1,-1,-1):
		var line := ""
		costs[i] = INF
		for j in range(i,n):
			line += (" " if j>i else "") + words[j]
			var used := ui_font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x
			if used > width and j>i: break
			var cost := costs[j+1] + pow(width-used,2) + width*width
			if cost < costs[i]:
				costs[i] = cost
				lines[i] = line + ("\n"+lines[j+1] if j+1<n else "")
	label.text = lines[0]

func _signature(data: Dictionary) -> String:
	if "marlin" in data.gear: return "창촉 발사"
	if "magpie" in data.gear: return "꽃잎 사격"
	return {"sword":"검기","spear":"장창","hammer":"파동","dagger":"실 끊기","bow":"깃화살","staff":"개화"}[data.weapon]

func _plate(parent: Control, key: String, box: Rect2, shade: Color) -> void:
	_icon("skill_rim",box,parent).modulate = shade
	_icon(key,box.grow(-box.size.x*0.09375),parent)

func _pick() -> void:
	var event: bool = options[0].has("event")
	_icon("wing", Rect2(42, -570, 636, 150))
	_label(options[0].event if event else "스킬 선택", Rect2(99,-557,522,96),42 if event else 50,Art.GOLD)
	if event:
		_icon(options[0].art,Rect2(273,-427,174,174))
		var quote := _label("",Rect2(36,-255,648,96),29,Color.WHITE)
		_prose(quote,options[0].quote)
	else:
		_label("Lv. %d     ·     하나를 골라 강화하세요" % snapshot.level, Rect2(16,-424,688,63),30,SOFT)
	refs.rows = []
	for i in options.size():
		var skill: Dictionary = options[i]
		var top := (-129 if event else -329) + i * 240
		var row := _action(skill.name, Rect2(24,top,672,220),host.skill_selected.emit.bind(i),"choice")
		refs.rows.append(row)
		var tint: Color = ACCENT[skill.rank]
		if skill.icon.begins_with("abilities/"):
			_plate(row,skill.icon,Rect2(16,34,144,144),tint)
		else:
			_icon("skill_aura",Rect2(12,26,157,157),row).modulate = tint
			_icon(skill.icon,Rect2(26,38,128,128),row)
		var size_px := 35 if skill.name.length() < 8 else 31
		_label(skill.name,Rect2(191,4,295,67),size_px,Color.WHITE,row,HORIZONTAL_ALIGNMENT_LEFT)
		if not event or skill.id == "learn":
			var path := Deck.path_label(skill.card if event else skill.id)
			_label(path,Rect2(391,10,160,53),24,SOFT,row,HORIZONTAL_ALIGNMENT_RIGHT)
			_label(skill.tag,Rect2(554,6,82,60),29,tint,row,HORIZONTAL_ALIGNMENT_RIGHT)
		var detail := _label("",Rect2(183,77,458,122),27 if skill.description.length()>40 else 29,Color("#f2f4ff"),row,HORIZONTAL_ALIGNMENT_LEFT)
		_prose(detail,skill.description)
		row.modulate.a = 0
		row.position.x -= 27
		row.disabled = true
		var tween := row.create_tween().set_parallel(true)
		tween.tween_property(row, "position:x",24.0,0.18).set_delay(0.04*i).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(row,"modulate:a",1,0.12).set_delay(0.04*i)
		tween.chain().tween_callback(row.set.bind("disabled",false))
	_action("내 능력 보기",Rect2(142,422,436,104),_inspect.bind(true),"key_sky")

func _inspect(value: bool) -> void:
	host.combat_audio.play("snap")
	reading = value
	_layout()

func _switch_tab(index: int) -> void:
	host.combat_audio.play("snap")
	category = index
	inspected = -1
	_layout()

func _book() -> void:
	var ids: Array = snapshot.get("icons",[])
	var gear: Array = snapshot.get("gear",[])
	var logbook: Array = snapshot.get("journal",[])
	if category == -1: category = 1 if ids.is_empty() else 0
	_surface("@panel",Rect2(17,-523,686,1070))
	_icon("banner",Rect2(126,-579,468,104))
	_label("일시정지" if mode=="pause" else "이번 도전",Rect2(147,-574,426,80),40,Art.GOLD)
	var status := "%d번 방   ·   최고 %d연타" % [snapshot.stage_index,snapshot.get("best_chain",0)]
	if mode == "pause":
		_label(status,Rect2(34,-458,329,80),27,Color.WHITE)
		_action("전투 효과음   " + ("켬" if Sound.enabled else "끔"),Rect2(365,-463,293,91),_toggle_sound,"key_sky")
	else:
		_label(status,Rect2(50,-460,620,69),30,SOFT)
	var labels := ["스킬  %d" % ids.size(),"장비  %d" % gear.size(),"조우  %d" % logbook.size(),"캐릭터"]
	for i in 4:
		_action(labels[i],Rect2(40+161*i,-363,157,96),_switch_tab.bind(i),"key_sun" if i == category else "key_slate")
	entries.clear()
	match category:
		0:
			for id in ids:
				var entry := Deck.card(id)
				entry.tag += " · " + Deck.path_label(id)
				if id in ["mend","gather"] and "glass" in ids:
					entry.tag = "유리비로 대체됨"
					entry.description = "보호막이 깨지면 조각을 회수하는 대신 파편을 발사합니다."
				entries.append(entry)
		1:
			for id in gear:
				var item := Armory.item(id)
				var part: String = {"weapon":"무기","armor":"갑옷","ring":"반지","charm":"장신구"}[item.kind]
				entries.append({"name":item.name,"icon":Armory.weapon_art(id) if item.kind == "weapon" else "gear/"+id,"description":item.effect,
					"rank":3 if item.rare else 1,"tag":("S계열 · " if item.rare else "") + part + (" · 2중첩" if gear.count(id)==2 else "")})
		2: entries.assign(logbook)
		3:
			var id: String = snapshot.get("character","rowan")
			var n := Cast.IDS.find(id)
			var rank: int = snapshot.get("stars",0)
			var charge_text := "발동 중" if snapshot.get("casting",false) else ("매듭 %d/2" % snapshot.get("knots",0))
			entries.append({"name":"%s %d성" % [Cast.NAMES[n],rank],"icon":"cast/"+id,"rank":Cast.grade(id)+1,
				"tag":Cast.MOVES[n]+" · "+charge_text,"description":"주무기 두 동작을 맞히면 준비해요. "+Cast.RULES[n].replace("\n"," ")})
			for star in range(1,rank+1):
				var common := star in [1,4]
				entries.append({"name":"%d성" % star,"icon":"charge" if common else "burst/"+Cast.EFFECTS[n],
					"rank":3 if not common else 1,"tag":"매듭 충전" if common else Cast.MOVES[n],"description":Cast.perk(id,star)})
	var rows := ceili(entries.size() / 6.0)
	refs.inspect = []
	for j in entries.size():
		var item := entries[j]
		var line := floori(j/6.0)
		var count := mini(6,entries.size() - line*6)
		var x := 360 - count*52 + (j%6)*104
		var y := -255 + (3-rows)*51 + line*102
		var tile := _action(item.name,Rect2(x,y,104,102),_describe.bind(j,true),"tile")
		_plate(tile,item.icon,Rect2(5,4,94,94),ACCENT[item.rank])
		if category==3 and j>0: _label("%d성" % j,Rect2(5,57,94,44),24,Color.WHITE,tile)
		refs.inspect.append(tile)
	refs.focus = _icon("focus",Rect2(0,0,102,102))
	refs.focus.visible = not entries.is_empty()
	_surface("@pill",Rect2(48,65,624,214),24)
	refs.title = _label("",Rect2(61,72,598,60),29,Art.GOLD)
	refs.detail = _label("",Rect2(69,130,582,130),28,SOFT)
	if entries.is_empty():
		_icon("letter" if category==2 else "dormant",Rect2(280,-178,160,160))
		refs.title.text = ["아직 습득한 스킬이 없어요","장착한 장비가 없어요","아직 만난 이가 없어요"][category]
		refs.detail.text = ["레벨이 오르면 스킬을 고를 수 있어요.","장비 화면에서 무기를 고르세요.","세 번째 방을 지나면 첫 조우가 열립니다."][category]
	else:
		_describe(inspected if inspected >= 0 else (0 if category in [1,3] else entries.size()-1))
	if mode == "pause":
		_action("계속하기",Rect2(77,299,566,111),host.resume_requested.emit,"key_sun")
		_action("챕터 포기",Rect2(151,426,418,92),host.show_abandon_confirm,"key_slate")
	else:
		_label("아이콘을 누르면 효과를 볼 수 있습니다",Rect2(44,290,632,68),26,SOFT)
		_action("선택으로 돌아가기" if mode=="pick" else "결과로 돌아가기",Rect2(83,381,554,112),_inspect.bind(false),"key_sun")

func _describe(index: int, tapped := false) -> void:
	inspected = index
	var entry := entries[index]
	refs.title.text = entry.name + "  ·  " + entry.tag
	refs.title.add_theme_color_override("font_color",ACCENT[entry.rank])
	_prose(refs.detail,entry.description)
	for i in refs.inspect.size():
		var selected: bool = i == index
		refs.inspect[i].modulate = Color.WHITE if selected else Color("#a2aac5")
	refs.focus.position = refs.inspect[index].position + Vector2.RIGHT
	if tapped: host.combat_audio.play("snap")

func _toggle_sound() -> void:
	Sound.enabled = not Sound.enabled
	if Sound.enabled: host.combat_audio.play("snap")
	else: host.combat_audio.silence()
	_layout()

func _abandon() -> void:
	_surface("@panel", Rect2(45,-315,630,620))
	_icon("banner", Rect2(145,-357,430,94))
	_label("도전 종료", Rect2(145,-350,430,69),39,Art.GOLD)
	_icon("cast/"+snapshot.get("character","rowan"), Rect2(292,-240,136,136))
	_label("현재 전투를 끝내고 결과를 볼까요?",Rect2(62,-94,596,70),29)
	_action("계속하기",Rect2(106,-3,508,111),host.resume_requested.emit,"key_sun")
	_action("포기하고 결과 보기",Rect2(106,135,508,111),host.abandon_requested.emit,"key_coral")

func _result() -> void:
	var win: bool = snapshot.victory
	var best: int = snapshot.best_stage
	var color := Art.GOLD if win else SOFT
	_icon("wing", Rect2(42, -560, 636, 150))
	_label("제1장 완주" if win else "도전 종료", Rect2(133, -541, 454, 88), 49, color)
	_icon("@halo", Rect2(155, -441, 410, 361))
	_icon("@display_dais", Rect2(150, -239, 420, 147))
	_icon("cast/"+snapshot.get("character","rowan"), Rect2(246, -389, 228, 228))
	_surface("@panel", Rect2(42, -118, 636, 400))
	_label("초록의 회랑", Rect2(66, -102, 588, 68), 40, color)
	_label("구간 돌파   %d / %d       전투 시간   %s" % [best, room_count, _clock(snapshot.elapsed_seconds)], Rect2(54, -43, 612, 45), 27)
	_action("내 능력 보기",Rect2(375,6,249,86),_inspect.bind(true),"key_sky")
	_label("최고 %d연타" % snapshot.get("best_chain",0), Rect2(69,11,284,66),30,Art.CYAN)
	if snapshot.get("trial",false):
		var index := Cast.IDS.find(snapshot.character)
		_label("%s %d성    ·    %s %d회" % [Cast.NAMES[index],snapshot.stars,Cast.MOVES[index],snapshot.casts],Rect2(53,103,614,63),31,Art.GOLD)
		_label("체험 기록과 보상은 저장되지 않아요.",Rect2(52,171,616,63),28,SOFT)
		_action("홈으로",Rect2(85,323,550,110),host.return_home_requested.emit,"key_sun")
		return
	var payout: Dictionary = snapshot.get("payout",{})
	var heading := "통과 구간 보상" if snapshot.get("checkpoints",0) else "첫 관문을 돌파하면 보상을 받을 수 있어요"
	if payout.get("repeat",0):
		heading = "재돌파 보상 지급 완료" if payout.repeat == payout.boxes else "재돌파분 지급 완료 · 첫 보상은 아래에서"
	if payout.get("failed",false): heading = "저장 실패 · 장비 보상을 받지 못했어요"
	_label(heading,Rect2(54,91,612,47),27,SOFT)
	for i in 3:
		var x := 79 + i * 191
		var amount: int = snapshot.get(["gold", "gems", "parts"][i], 0)
		_surface("@pill", Rect2(x, 153, 177, 74), 18)
		_icon(["$coin", "$gem", "$parts"][i], Rect2(x + 12, 158, 60, 60))
		_label(str(amount), Rect2(x + 69, 151, 93, 69), 32, Art.GOLD)
	var boxes: int = payout.get("boxes",0)
	if boxes:
		var loot := "선택 상자 %d개" % mini(boxes,2) + ("  ·  S 상자 1개" if boxes >= 3 else "")
		_label("장비 탭   ·   " + loot,Rect2(54,226,612,46),27,Art.CYAN)
	if win:
		_action("구간 보상 확인", Rect2(85, 308, 265, 110), host.reward_requested.emit, "key_sky")
	if account.chapter_reward_claimed and win:
		_action("수령 완료", Rect2(366, 308, 270, 110), Callable(), "key_slate")
	elif win:
		_action("완주 보상 받기", Rect2(366, 308, 270, 110), host.claim_chapter_requested.emit, "key_sun")
	else:
		_action("구간 보상 확인", Rect2(85, 310, 550, 110), host.reward_requested.emit, "key_sun")
	_action("홈으로", Rect2(85, 443, 550, 103), host.return_home_requested.emit, "key_sky")
