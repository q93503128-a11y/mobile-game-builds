extends SceneTree
## Isolated profiles only. One real rigid-body rebound, followed by directed
## contact and transaction cases independent of the chapter's random draws.
const Cast := preload("res://scripts/roster.gd")
const Save := preload("res://scripts/profile_store.gd")
const Art := preload("res://scripts/combat/duel_art.gd")
const Chapter := preload("res://scripts/chapter_data.gd")
var arena := preload("res://scripts/combat/arena.gd").new()
var profile: Node
var checks := 0
var errors := 0
var beats := []
var stamps := []
var charges := []
var frames := []
var powers: Node2D

func _initialize() -> void:
	call_deferred("_go")

func check(ok: bool, detail: String) -> void:
	checks += 1
	if ok: return
	errors += 1
	push_error(detail)

func _go() -> void:
	if FileAccess.file_exists(Save.SAVE_PATH):
		push_error("Use isolated APPDATA without a save")
		quit(2)
		return
	profile = root.get_node("ProfileStore")
	_wallet()
	root.add_child(arena)
	arena.configure_for_viewport(root.get_visible_rect().size)
	powers = arena.power
	powers.beat.connect(_beat)
	seed(44)
	await _bounce()
	_knots()
	_contacts()
	arena.audio.silence()
	arena.queue_free()
	for n in 14:
		OS.delay_msec(12)
		await process_frame
	print("CHARACTERS checks=",checks," errors=",errors)
	quit(1 if errors else 0)

func _wallet() -> void:
	# A profile made before characters must retain wallet, stage and purchase flags.
	var old := ConfigFile.new()
	old.set_value("wallet","gems",Cast.RICO_GEMS)
	old.set_value("wallet","gold",733)
	old.set_value("progress","claimed_stage_rewards",[1])
	old.set_value("shop","offer_purchased",true)
	check(old.save(Save.SAVE_PATH)==OK,"fixture save")
	profile._load_profile()
	var book = profile.roster
	check(book.active=="rowan" and book.rank_of("rowan")==0,"old profile")
	check(not profile.change_character("select","rico",-1),"locked")
	check(not profile.change_character("gems","danhong",-1),"wrong offer")
	check(profile.change_character("gems","rico",-1),"gem recruit")
	check(not profile.change_character("gems","rico",-1) and profile.gems==0,"stale purchase")
	check(profile.change_character("select","rico",0),"select")
	check(not profile.change_character("claim","rico",0),"before milestone")
	book.note_checkpoint()
	check(profile.change_character("claim","mano",-1),"grade choice")
	profile._load_profile()
	check(book.pieces==[0,Cast.WEEKLY[1],0] and not book.available(),"shared epic pool")
	check(not profile.change_character("claim","rico",0),"cannot double claim")
	check(book.active=="rico" and profile.gold==733 and profile.gems==0 and profile.has_claimed_stage_reward(1) and profile.offer_purchased,"readback")
	check(not profile.change_character("pieces","mano",-1),"below cost")
	book.pieces[1] = 0
	for cost in Cast.PRICES: book.pieces[1] += cost
	for rank in range(-1,5):
		check(profile.change_character("pieces","areun",rank),"upgrade "+str(rank))
		check(not profile.change_character("pieces","areun",rank),"stale rank")
		profile._load_profile()
		check(book.rank_of("areun")==rank+1,"rank after restart")
	check(book.pieces[1]==0 and not profile.change_character("pieces","areun",5),"cap")
	for id in Cast.IDS:
		check(Art.sprite("cast/"+id)!=null,"portrait "+id)
		for rank in 6: check(not Cast.perk(id,rank).is_empty(),"missing trait")
	var invalid := ConfigFile.new()
	invalid.set_value("cast","active","unknown")
	invalid.set_value("cast","pool",[-3,"x"])
	invalid.set_value("cast","stars",{"rico":54,"other":2})
	book.read(invalid)
	check(book.active=="rowan" and book.pieces==[0,0,0] and book.rank_of("rico")==5 and book.rank_of("other")==-1,"invalid keys and ranges")

func _beat(id: String, step: String, at: Vector2) -> void:
	if id=="rico" and step in ["tap","boing","pop"]:
		beats.append(step)
		stamps.append(at)
		charges.append(arena.volley.charge)
		frames.append(Engine.get_physics_frames())

func _enter(id: String, weapon: String, rank := 5, room := 2) -> void:
	arena.begin_run(profile,{"weapon":weapon},id,rank)
	arena.reset_encounter(Chapter.rooms()[room-1].enemies,room)

func _bounce() -> void:
	_enter("rico","dawn",5,1)
	var hero = arena.player
	var foe = arena.enemies[0]
	foe.freeze = true
	foe.position = Vector2(193,226)
	hero.reset_motion(Vector2(-225,0),Vector2(-210,0))
	powers.knots = 2
	arena.volley.turret = true
	var peak := 0.0
	var paused_ticks := 0
	for step in 62:
		await physics_frame
		peak = maxf(peak,hero.linear_velocity.length())
		if beats.size()==2 and not paused_ticks:
			var p: Vector2 = hero.position
			var tick := Engine.get_physics_frames()
			paused = true
			for j in 9: await process_frame
			check(hero.position==p and beats.size()==2,"paused mid flight")
			paused = false
			paused_ticks = Engine.get_physics_frames()-tick
	print("BOUNCE ",beats," frames ",frames," paused ",paused_ticks," charges ",charges," peaks ",peak," v ",hero.linear_velocity)
	check(beats==["tap","boing","pop"],"two rails and one membrane")
	if beats.size()==3:
		check(absf(stamps[0].x-stamps[2].x)<0.05 and absf(stamps[0].x)>310,"return to same side")
		var moving: int = frames[2]-frames[0]-paused_ticks
		check(paused_ticks>0 and moving>6 and moving<27,"short round trip in active physics ticks")
	check(charges==[1,1,2],"membrane cannot grant a sword charge")
	check(peak>280 and peak<=294.01 and hero.linear_velocity.x>0 and hero.linear_velocity.x<280,"exit boost and recovery")
	check(arena.volley.planted and arena.volley.shots<=6,"single crossbow")
	powers.strike(foe,Vector2.RIGHT,true,9)
	check(powers.status=="repeat","exit hit arms repeat")
	hero.position = Vector2(275,0)
	hero.linear_velocity = Vector2.LEFT*210
	powers.rail(hero,Vector2(312,0))
	check(powers.extra and powers.status=="out","other wall")
	powers.interrupt(hero)
	check(powers.status.is_empty(),"pillar interruption")
	powers.knots=2
	hero.position = Vector2(275,274)
	hero.linear_velocity = Vector2(-155,155)
	powers.rail(hero,Vector2(312,274))
	check(powers.knots==2 and powers.status.is_empty(),"corner defers")
	hero.position = Vector2(275,0)
	powers.rail(hero,Vector2(312,0))
	powers.bump(hero,foe)
	check(powers.status.is_empty() and powers.knots==0,"body interrupts flight")

func _knots() -> void:
	_enter("danhong","goose",0)
	var a = arena.enemies[0]
	for i in 3: powers.strike(a,Vector2.RIGHT,true,1)
	check(powers.knots==1,"one charge per volley")
	powers.strike(a,Vector2.RIGHT,true,2)
	powers.strike(a,Vector2.RIGHT,true,2)
	check(powers.knots==2 and powers.status.is_empty(),"arming does not spend")
	arena.reset_encounter(Chapter.rooms()[2].enemies,3)
	check(powers.knots==2,"carry ready state")
	a = arena.enemies[0]
	powers.strike(a,Vector2.RIGHT,true,1)
	powers.strike(a,Vector2.RIGHT,true,2)
	check(powers.status=="ember" and powers.knots==0,"no recharge during ability")
	arena.reset_encounter(Chapter.rooms()[11].enemies,12)
	check(powers.knots==0 and powers.status.is_empty(),"no stale ember")
	_enter("rico","dawn",4,1)
	check(powers.knots==1,"opening knot")
	arena.reset_encounter(Chapter.rooms()[11].enemies,12)
	check(powers.knots==2,"mid boss knot")
	powers.knots=0
	arena.reset_encounter(Chapter.rooms()[23].enemies,24)
	check(powers.knots==1,"final boss knot")
	for name in Cast.MOVES:
		arena.fx.word(name,Vector2(-312,312))
		var fx: Dictionary = arena.fx.effects.back()
		var width: float = arena.fx.font.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,33).x
		check(fx.width>=width and absf(fx.at.x)+width*0.56<=312,"ability name fits "+name)

func _contacts() -> void:
	_enter("rowan","heron")
	var foe = arena.enemies[0]
	powers.knots=2
	check(powers.defend(foe,false)==1 and powers.knots==2,"telegraphs not parried")
	check(powers.defend(foe,true)<1 and powers.haste()>1,"ordinary parry")
	powers.next_action()
	powers.strike(foe,Vector2.RIGHT,true,2)
	check(powers.pending.size()==1 and powers.status=="","cross cut")
	_enter("mano","fault")
	foe = arena.enemies[0]
	powers.knots=2
	powers.strike(foe,Vector2.RIGHT,false,1)
	check(powers.knots==2,"grip cannot launch")
	check(powers.strike(foe,Vector2.RIGHT,true,2).length()>1,"head launches")
	powers.bump(foe,arena.enemies[1])
	check(powers.through and powers.contact==arena.enemies[1],"limited transfer")
	powers.rail(arena.enemies[1],Vector2(312,0))
	check(powers.pending.size()==1,"second stone")
	_enter("mano","fault",5,24)
	powers.knots=2
	check(powers.strike(arena.enemies[0],Vector2.RIGHT,true,1)==Vector2.RIGHT and powers.pending.size()==1,"boss cannot be launched")
	_enter("areun","shears",5,1)
	foe = arena.enemies[0]
	arena.player.position = Vector2(-40,0)
	foe.position = Vector2(40,0)
	arena.player.linear_velocity = Vector2.RIGHT*200
	foe.linear_velocity = Vector2.LEFT*200
	powers.knots=2
	powers._phase(arena.player)
	check(foe in arena.player.get_collision_exceptions(),"one body only")
	check(powers.defend(foe,true)<1 and powers.defend(foe,true)==1,"only the first weapon hit")
	foe.position = Vector2(-140,0)
	powers._phase(arena.player)
	check(arena.player.get_collision_exceptions().is_empty(),"restore bodies")
	_enter("areun","shears",5,24)
	powers.knots=2
	powers.bump(arena.player,arena.enemies[0])
	check(powers.status=="rebound" and arena.player.get_collision_exceptions().is_empty(),"boss stays solid")
	_enter("danhong","goose")
	foe = arena.enemies[0]
	foe.position = Vector2(220,0)
	arena.enemies[1].position = Vector2(220,180)
	powers.knots=2
	powers.strike(foe,Vector2.RIGHT,true,1)
	powers.rail(arena.player,Vector2(-312,0))
	foe.position = Vector2(-155,0)
	var hp: float = arena.enemies[1].hp
	for j in 40:
		if powers.status=="burn": powers._burn(1.0/60)
	check(powers.impacted.size()==1 and hp==arena.enemies[1].hp and powers.knots==0,"finite path, no tracking or recharge")
	_enter("boreum","balsam",5,1)
	foe = arena.enemies[0]
	powers.knots=2
	powers.strike(foe,Vector2.RIGHT,true,1)
	powers._moon()
	check(powers.status=="plant","must vacate cap")
	foe.position = Vector2.ZERO
	powers._moon()
	arena.player.position = powers.point
	powers._moon()
	check(arena.arts.shield>0 and powers.pending.size()==1 and powers.status=="","first cap shield")
	var shield: float = arena.arts.shield
	powers.knots=2
	powers.strike(foe,Vector2.RIGHT,true,2)
	foe.position = Vector2(-201,180)
	powers._moon()
	arena.player.position = powers.point
	powers._moon()
	check(arena.arts.shield==shield and powers.pending.size()==2,"no shield stacking")
