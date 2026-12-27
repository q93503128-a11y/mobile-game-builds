extends RefCounted
## The lobby poses use the exact cast and weapon textures of the live rig.
const Art := preload("res://scripts/combat/duel_art.gd")
const Arms := preload("res://scripts/combat/armory.gd")
const Cast := preload("res://scripts/roster.gd")
const PATH := "res://assets/combat/cast/"
const POSE := [Vector3(83,86,216),Vector3(84,93,231),Vector3(81,85,194),Vector3(86,76,154),Vector3(84,0,141),Vector3(84,89,199)]
const ANGLE := [-1.025,-1.13,-1.082,-1.028,-0.10,-1.08]

static func _sprite(parent: Node2D, key: String, p: Vector2, width: float, angle := 0.0, pivot := false) -> Sprite2D:
	var g := Sprite2D.new()
	g.texture = Art.sprite(key)
	g.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	g.scale = Vector2.ONE * width / g.texture.get_width()
	g.rotation = angle
	g.position = p
	if pivot: g.position += Vector2(width*0.50,0).rotated(angle)
	parent.add_child(g)
	return g

static func idle(parent: Control, id: String, blade: String, gear := false) -> void:
	var unit := Node2D.new()
	var size := parent.size
	var w := Arms.WEAPONS.find(Arms.ITEMS[blade][1])
	var d := minf(173,size.y*0.92) if gear else size.x*0.46
	unit.position = Vector2(size.x*(0.49 if w==3 else 0.446),size.y-d*0.54)
	unit.scale = Vector2.ONE*d/200.0
	parent.add_child(unit)
	var tail := _sprite(unit,"cast/cloth",Vector2(-114,59),146,-0.13)
	var flutter := tail.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for value in [-0.025,-0.16]:
		flutter.tween_property(tail,"rotation",value,0.78)
	var weapon := Arms.weapon_art(blade)
	if w==3: _sprite(unit,weapon,Vector2(-73,48),143,-2.17,true)
	var face := _sprite(unit,"cast/"+id,Vector2.ZERO,200)
	face.scale = Vector2.ONE * 207 / maxf(face.texture.get_width(),face.texture.get_height())
	var pose: Vector3 = POSE[w]
	_sprite(unit,weapon,Vector2(pose.x,pose.y),pose.z*(0.89 if gear else 1.0),ANGLE[w],true)

static func sheet(v: Control, id: String, level: int) -> void:
	var book = v.profile.roster
	var i := Cast.IDS.find(id)
	var tier := Cast.grade(id)
	var grade: String = Cast.TIERS[tier]
	var hue := Color(Cast.TINT[i])
	var rank: int = book.rank_of(id)
	if level < 0: level = maxi(rank,0)
	var body: Control = v._dialog("캐릭터",901,v._inspect_cast.bind(id,level),is_instance_valid(v.popup))
	var strip: Control = v._block(body,125)
	v.refs.portraits = {}
	for n in 6:
		var key: String = Cast.IDS[n]
		var selected := key==id
		var tile: Button = v._hit(strip,4+n*100,0,100,125,v._inspect_cast.bind(key),Cast.NAMES[n])
		v.refs.portraits[key] = tile
		var grade_id: String = Cast.TIERS[Cast.grade(key)]
		v._tier(tile,{"rarity":grade_id,"icon":PATH+key+".png"},1 if selected else 6,0 if selected else 6,98 if selected else 88)
		if not selected: tile.modulate = Color("#c4c3dc")
		if book.active==key: v._art(tile,"tick",62,58,39,39)
		v._text(tile,Cast.NAMES[n],0,91,100,34,25,v.GOLD if selected else v.WHITE)

	var hero: Control = v._block(body,204)
	v._art(hero,"halo",0,-9,258,219).modulate = hue
	v._art(hero,"ground",12,153,230,48)
	v._icon(hero,PATH+id+".png",27,0,194,189)
	v._text(hero,grade+"   ·   "+Cast.TITLES[i],232,1,366,44,27,v.RANK_COLOR[grade])
	v._text(hero,Cast.NAMES[i],230,44,366,73,51)
	v._plate(hero,"pill",258,129,313,59,23)
	var label := "미영입" if rank<0 else ("%d성   ·   " % rank)+("출전 중" if book.active==id else "보유")
	v._text(hero,label,260,130,309,53,30,v.GOLD if rank>=0 else v.SOFT)
	var skill: Control = v._block(body,189)
	v._plate(skill,"pill",4,0,600,189,27)
	v._icon(skill,"res://assets/combat/burst/"+Cast.EFFECTS[i]+".png",42,0,78,64)
	v._text(skill,Cast.MOVES[i],118,2,211,55,32,hue)
	v._text(skill,"주무기 2회 적중",333,6,240,49,25,v.SOFT)
	var rules: Label = v._text(skill,Cast.RULES[i],23,62,562,76,26)
	rules.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v._text(skill,Cast.PAIRS[i],11,139,586,43,25,v.GOLD)

	var preview: Control = v._block(body,138)
	v.refs.stars = []
	for n in 6:
		var b: Button = v._key(preview,"%d성" % n,"sun" if level==n else "slate",4+n*100,0,97,90,v._inspect_cast.bind(id,n),27)
		v.refs.stars.append(b)
	v._text(preview,"체험   ·   "+Cast.perk(id,level),0,92,608,46,26,hue)
	var pool: Control = v._block(body,91)
	var count: int = book.pieces[tier]
	var cost: int = Cast.PRICES[rank+1] if rank<5 else 0
	var wallet := ("%s 공용 조각    %d" % [grade,count]) + (" / %d" % cost if cost else "   ·   최고 단계")
	v._text(pool,wallet,6,0,388,52,26,v.WHITE)
	v._track(pool,20,55,353,float(count)/cost if cost else 1.0)
	var title := "영입" if rank<0 else ("승급" if cost else "최고 단계")
	var can := cost>0 and count>=cost
	v.refs.rank_up = v._key(pool,title,"sun" if can else "slate",394,1,210,90,_confirm.bind(v,id,rank,"pieces") if can else Callable(),28)
	if not can: v.refs.rank_up.modulate = Color("#b2b6cd")
	var event: Control = v._block(body,94)
	var ready: bool = book.available()
	var done: bool = book.claimed == Cast.week()
	v._text(event,"주간 원정   ·   3번 방 돌파",0,0,393,44,26,v.GOLD)
	var reward := "이번 주 수령 완료" if done else "%s 공용 조각 %d개" % [grade,Cast.WEEKLY[tier]]
	v._text(event,reward,0,44,393,43,26,v.SOFT)
	v.refs.weekly = v._key(event,"선택 수령" if ready else ("수령 완료" if done else "미달성"),"sky" if ready else "slate",394,1,210,90,_confirm.bind(v,id,rank,"claim") if ready else Callable(),27)
	if not ready: v.refs.weekly.modulate = Color("#b2b6cd")
	var feet: Control = v.refs.popup_footer
	var trial: Button = v._hit(feet,3,0,284,96,v.trial_requested.emit.bind(id,level),"%d성 체험 · 보상 없음" % level)
	v.refs.try_cast = trial
	v._plate(trial,"key_sky",0,0,284,96,26)
	v._text(trial,"%d성 체험" % level,6,0,272,53,31)
	v._text(trial,"보상 없음",6,44,272,40,24,v.SOFT)
	if rank<0 and id=="rico":
		v.refs.gem_cast = v._key(feet,"수정 %d 영입" % Cast.RICO_GEMS,"sun",307,0,296,96,_confirm.bind(v,id,rank,"gems"),29)
	elif rank>=0 and id!=book.active:
		v.refs.select_cast = v._key(feet,"출전 선택","sun",307,0,296,96,_apply.bind(v,id,rank,"select"),30)
	else:
		v._key(feet,"닫기","slate",307,0,296,96,v._close_popup,30)

static func _confirm(v: Control,id: String,rank: int,action: String) -> void:
	var tier := Cast.grade(id)
	var name: String = Cast.NAMES[Cast.IDS.find(id)]
	var grade: String = Cast.TIERS[tier]
	var title := name+(" 영입" if rank<0 else " 승급")
	var detail := ""
	var help := ""
	var enabled := true
	if action=="gems":
		detail = "수정 %s개로 리코를 영입할까요?" % v._num(Cast.RICO_GEMS)
		help = "보유 수정   "+v._num(v.profile.gems)
		enabled = v.profile.gems>=Cast.RICO_GEMS
	elif action=="claim":
		title = "주간 원정"
		detail = "%s 공용 조각 %d개를 받을까요?" % [grade,Cast.WEEKLY[tier]]
		help = "모든 등급 중 매주 한 번만 받을 수 있어요."
	else:
		detail = "%s 공용 조각 %d개를 쓸까요?" % [grade,Cast.PRICES[rank+1]]
		help = "%d성   ·   " % (rank+1)+Cast.perk(id,rank+1)
	var body: Control = v._dialog(title,343,_confirm.bind(v,id,rank,action))
	var row: Control = v._block(body,334)
	v._art(row,"halo",185,-2,238,193)
	v._icon(row,PATH+id+".png",212,0,184,181)
	v._text(row,detail,4,191,600,61,31,v.WHITE)
	v._text(row,help,2,258,604,60,27,v.GOLD)
	v._key(v.refs.popup_footer,"돌아가기","slate",0,0,283,96,v._inspect_cast.bind(id))
	v.refs.accept_cast = v._key(v.refs.popup_footer,"확인" if enabled else "수정 부족","sun" if enabled else "slate",309,0,294,96,_apply.bind(v,id,rank,action) if enabled else Callable())

static func _apply(v: Control,id: String,rank: int,action: String) -> void:
	var success: bool = v.profile.change_character(action,id,rank)
	v._close_popup()
	v._rebuild()
	if action!="select": v._inspect_cast(id)
	if not success: v.show_notice("보유 수량과 수령 기록을 확인해 주세요.")
	else: v.show_notice({"select":"출전 캐릭터를 바꿨어요.","claim":"공용 조각을 받았어요."}.get(action,"영입했어요." if rank<0 else "승급했어요."))
