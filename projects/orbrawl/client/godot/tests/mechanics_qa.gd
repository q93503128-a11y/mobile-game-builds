extends SceneTree
## Deterministic contact cases. No RunDirector and no profile transactions.
const Field := preload("res://scripts/combat/arena.gd")
const Rack := preload("res://scripts/combat/armory.gd")
const Deck := preload("res://scripts/combat/arts_deck.gd")
const Events := preload("res://scripts/combat/encounters.gd")
const Chapter := preload("res://scripts/chapter_data.gd")
const Art := preload("res://scripts/combat/duel_art.gd")
const Sound := preload("res://scripts/combat/duel_audio.gd")
var field := Field.new()
var failures := {}
var checks := 0
var seen := {}
var offered := {}

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok and not failures.has(what):
		failures[what] = true
		push_error(what)

func _run() -> void:
	Sound.enabled = false
	root.add_child(field)
	field.configure_for_viewport(root.get_visible_rect().size)
	_catalog()
	_chapter_data()
	_cards_and_visits()
	_duplicate_gear()
	_equipment_feedback()
	_blades_and_arrows()
	_lance_and_bloom()
	_contacts()
	_rooms()
	_combat_feedback()
	_hammer_tempo()
	_resonant_needle()
	_salvo_links()
	_audio_priority()
	field.queue_free()
	# Fixed-step simulations can finish before the audio thread has mixed
	# even one buffer. Allow it to retire the playback handles under test.
	for frame in 12:
		OS.delay_msec(12)
		await process_frame
	print("MECHANICS checks=",checks," cards=",offered.size()," encounters=",seen.keys()," failures=",failures)
	quit(int(not failures.is_empty()))

func _catalog() -> void:
	var rack := preload("res://scripts/progression.gd").new()
	check(Rack.ITEMS.size()==34,"catalog size")
	for id in Rack.ITEMS:
		var item := Rack.item(id)
		check(ResourceLoader.exists(item.icon),"missing icon " + id)
		if item.kind=="weapon":
			check(Art.sprite(Rack.weapon_art(id))!=null,"missing weapon " + id)
	var uid := rack._give("seal")
	var none := Vector2i.ZERO
	check(rack.apply("equip","ring_2",uid,none)==none,"equip ring")
	check(rack.apply("equip","ring_1",uid,none).x<0,"duplicate instance")
	check(rack.apply("equip","armor",uid,none).x<0,"slot type")
	rack.apply("remove","ring_2",uid,none)
	check(rack.equipped.size()==1,"unequip")

func _start(items: Array, index := 2) -> void:
	var slots := {}
	for j in items.size(): slots[Rack.SLOTS[j]] = items[j]
	field.begin_run(root.get_node("ProfileStore"),slots)
	field.reset_encounter(Chapter.rooms()[index-1].enemies,index)

func _chapter_data() -> void:
	var rooms := Chapter.rooms()
	var unique := {}
	var total_xp := 0
	for row in rooms:
		check(row.shape in ["","lane","stones","post","crossfire"],"unknown court")
		check(row.enemies.size() in [1,2,3],"spawn layout capacity")
		for actor in row.enemies:
			check(actor.hp>0 and actor.speed>0 and actor.defense>=0 and actor.attack>0,"invalid combat range")
			check(actor.weapon in Rack.WEAPONS and actor.xp>=0,"invalid unit")
			total_xp += actor.xp
	check(rooms.size()==24 and total_xp>0,"chapter length")
	var totals := {"gold":0,"gems":0,"parts":0}
	for row in Chapter.MILESTONES:
		check(not unique.has(row.room) and row.room in range(1,rooms.size()+1),"duplicate or invalid milestone")
		unique[row.room] = true
		for key in totals:
			var count: int = row.reward.get(key,-1)
			check(count>=0 and count<=2147483647-totals[key],"reward bounds")
			totals[key] += count
	check(totals=={"gold":510,"gems":15,"parts":8},"prior wallet totals")
	check(rooms[11].enemies[1].boss and rooms[23].enemies[0].boss,"guardians")
	for key in Deck.CARDS:
		check(Deck.card(key).rank in range(4),"rank range")
	var chance: float = Deck.card("demon_recovery").kill_heal_chance
	check(chance>=0 and chance<=1,"heal probability")

func _cards_and_visits() -> void:
	seed(1208)
	var distinct := {}
	for card in Deck.CARDS:
		distinct[Deck.card(card).icon] = true
		check(Art.sprite(Deck.card(card).icon)!=null,"missing illustration " + card)
	check(distinct.size()==Deck.CARDS.size(),"duplicate card art")
	for weapon in Rack.WEAPONS:
		for trial in 80:
			var owned := []
			var passed := []
			for level in 12:
				var chosen := Deck.deal(Deck.pools(weapon,owned,[],false),level==6,passed)
				passed = chosen.map(func(o): return o.id)
				check(chosen.size()==3 and passed.count(passed[0])==1 and passed[1]!=passed[2],"three distinct cards")
				for id in passed: offered[id] = true
				owned.append(chosen.pick_random().id)
				passed.erase(owned.back())
				check(owned.filter(func(id): return id in Deck.AUX).size()<=2,"auxiliary cap")
	check(offered.size()==Deck.CARDS.size() and offered.size()==44,"deck coverage")
	var links: Array = Deck.pools("sword",["glaze","mend","glass","shuttle","turret","seed"],[],true)[1]
	check("meet" in links and not ("kiln" in links or "gather" in links or "burr_pass" in links),"exclusive branches")
	var letter := Deck.deal([["echo"],["salvo","meet"],["seed"]],true,[])
	check(letter.size()==3 and letter[2].id!="seed","letter priority")
	_start(["shears","china"])
	var arts = field.arts
	for trial in 80:
		var events := Events.new()
		arts.weapon = "dagger" if trial%2 else "bow"
		for room in range(1,25):
			var present := events.prepare(room,arts,Deck.pools(arts.weapon,[],[],false))
			check(present == Events.TABLE.has(room),"visit outside route")
			if not present: continue
			var current: String = events.met.back()
			seen[current] = true
			check(Art.sprite(events.icon) != null,"event art")
			for pick in events.options:
				check(Art.sprite(pick.icon)!=null, "option art")
				if pick.id == "learn":
					var offered := Deck.card(pick.card)
					check(pick.rank == offered.rank and pick.tag == offered.tag, "armory skill rarity")
				else:
					check(pick.tag.is_empty() and pick.rank == 1, "no implied choice rarity")
			check(events.met.count(current)==1 and events.options.size()==2,"visit duplicated")
			check(current in Events.TABLE[room],"invalid visit")
			if room==12: check(current=="letter","missing rest")
	var available := {}
	for group in Events.TABLE.values():
		for id in group: available[id] = true
	check(seen == available and seen.size()==11,"visit coverage")

func _contacts() -> void:
	_start(["shears","keeper"])
	var arts = field.arts
	var target: Node2D = field.enemies.front()
	arts.cards.append("seam")
	arts.direct(target,1,Vector2.RIGHT)
	check(not arts.stitch.is_empty(),"thread setup")
	target.hp = 1
	arts.direct(target,2,Vector2.LEFT,1)
	check(not target.is_active and arts.stitch.is_empty(),"seam after lethal slash")
	_start(["fault","china","reverb"])
	target = field.enemies.front()
	arts.direct(target,1,Vector2.RIGHT)
	arts.collide(target,field.player)
	arts.rail(target,Vector2(312,50))
	check(arts.bells.is_empty(),"body must cancel fissure")
	arts.direct(target,1,Vector2.RIGHT)
	arts.rail(target,Vector2(312,60))
	check(arts.bells.size()==1,"hammer on first rail")
	arts.defend(100,Vector2.RIGHT)
	var edge := Vector2.UP.rotated(arts.shard*PI/2)*312
	arts.rail(field.player,edge)
	var repair: float = arts.repair_left
	arts.rail(field.player,edge)
	check(arts.shield>0 and arts.repair_left==repair and arts.crosses<0,"single shard reclaim")
	_start(["balsam","shell","burr"])
	target = field.enemies.front()
	arts.direct(target,1,Vector2.RIGHT)
	check(arts.seeds.size()==1,"seed duplication")
	arts.direct(target,1,Vector2.RIGHT)
	check(arts.seeds.is_empty() and arts.rings.size()==1,"seed recursion")
	for petal in field.projectiles:
		check(petal.pierced.has(target.get_instance_id()),"self-splash multiplier")
	arts.fan(Vector2.ZERO,Vector2.UP,5,0.17,0,true)
	var petals: Array = field.projectiles.slice(-5)
	petals.front().pierced[42] = true
	check(petals.back().pierced.has(42),"wall petals share the impacted enemy")
	check(arts.revive() and not arts.revive(),"one revival")
	arts.use_decoy()
	check(not arts.decoy.is_finite(),"decoy consumed")
	_start(["dawn","mail"])
	var rig: Node2D = field.player.weapon_rig
	rig.reach = 147
	rig.angle = 0
	var origin: Vector2 = field.player.global_position
	check(rig.can_parry(origin+Vector2(115,0),7) and not rig.can_parry(origin+Vector2(10,0),7),"parry before body only")
	arts.cards.append_array(["print","four"])
	for wall in [0,0,1,2]:
		arts.rail(field.player,Vector2.UP.rotated(wall*PI/2)*312)
	check(arts.paths.stamps.size()==3,"same rail refresh")
	var shots: int = field.projectiles.size()
	arts.rail(field.player,Vector2.LEFT*312)
	check(arts.paths.stamps.is_empty() and field.projectiles.size()==shots+4,"four stamps replace normal cast")

func _duplicate_gear() -> void:
	var arts = field.arts
	for count in 3:
		var items := ["hall","mail"]
		for i in count: items.append("eye")
		for i in count: items.append("wind")
		_start(items)
		check(is_equal_approx(arts.arrow_speed(),1.0+0.24*count),"wind x%d" % count)
		arts.shoot(Vector2.RIGHT,420,1)
		check(field.projectiles.front().radius==8+5*count,"arrow x%d" % count)
	_start(["heron","mail","eye","eye","amber","amber"])
	var rig: Node2D = field.player.weapon_rig
	rig.reach = 180
	check(rig._touches(Vector2(123,13),0,0) and not rig._touches(Vector2(123,15),0,0),"two eyes")
	arts.shield = 0
	arts.guard(0.025)
	check(is_equal_approx(arts.shield,field.player.max_hp*0.044),"two amber")
	_start(["fault","keeper","reverb","reverb","silver","silver"])
	var cues = field.resonance
	var serial: int = cues.serial
	arts.connected()
	check(cues.gear_cue.is_empty(),"no recovery cue at full health")
	field.player.hp -= 100
	var hp: float = field.player.hp
	arts.connected()
	check(is_equal_approx(field.player.hp-hp,field.player.max_hp*0.024),"two silver")
	check(cues.gear_cue.get("id")=="silver" and cues.gear_cue.count==2,"effective recovery shows both charms")
	cues.tick(1.4)
	check(cues.gear_cue.is_empty(),"equipment cue expires")
	arts.bell(Vector2.ZERO,"hammer")
	arts._physics_process(0.16)
	check(arts.rings.size()==1 and is_equal_approx(arts.rings[0].radius,130*1.52),"one amplified ring")
	check(cues.gear_cue.get("id")=="reverb" and cues.gear_cue.count==2,"one pulse with both rings")
	check(cues.serial==serial and cues.badge.is_empty(),"no link banner or combat hold for gear")
	_start(["shears","keeper","knot","knot","spool","spool"])
	check(cues.gear_cue.is_empty(),"no previous gear cue after restart")
	arts.paths.launch(Vector2.ZERO,Vector2.RIGHT)
	check(is_equal_approx(arts.paths.flight_left,3.2),"two spool")
	var target = field.enemies.front()
	arts.direct(target,1,Vector2.RIGHT)
	arts.direct(target,1,Vector2.LEFT,1)
	check(arts.paths.streaks.size()==1,"one amplified cut")

func _equipment_feedback() -> void:
	_start(["mirror","keeper","seal","whet","lantern","silver"])
	var arts = field.arts
	var cues = field.resonance
	var target = field.enemies.front()
	field.player.hp -= 1
	arts.connected()
	check(field.fx.effects.back().get("label") == "+1","overheal excluded from displayed amount")
	cues.tick(1.4)
	arts.healing_left = 0
	field.player.hp -= 20
	arts.connected()
	check(cues.gear_cue.is_empty(),"room healing cap suppresses recovery")
	arts.rail(field.player,Vector2(312,0))
	arts.rail(field.player,Vector2(312,-22))
	check(cues.gear_cue.is_empty(),"same wall does not fire lantern")
	arts.rail(field.player,Vector2(0,-312))
	check(cues.gear_cue.get("id")=="lantern" and field.projectiles.back().kind=="ghost","lantern launch")
	cues.tick(1.4)
	arts.direct(target,1,Vector2.RIGHT)
	check(cues.gear_cue.is_empty(),"stamp alone does not announce a hit")
	arts.direct(target,1,Vector2.RIGHT)
	check(cues.gear_cue.get("id")=="seal","stamp consumed")
	cues.tick(1.4)
	var wave = arts.fire(Vector2.ZERO,Vector2.RIGHT,"wave",1)
	wave.position = Vector2(312,0)
	check(arts.projectile_wall(wave) and wave.velocity.x<0 and cues.gear_cue.get("id")=="mirror","returning wave")
	cues.tick(1.4)
	check(not arts.projectile_wall(wave) and cues.gear_cue.is_empty(),"no second mirror return")

func _blades_and_arrows() -> void:
	var arts = field.arts
	var cues = field.resonance
	for extra in [false,true]:
		_start(["tailor","keeper","knot","reverb","spool"])
		var enemy = field.enemies.front()
		arts.direct(enemy,1,Vector2.RIGHT)
		arts.clock = arts.stitch.regular_until + (0.1 if extra else -0.1)
		arts.direct(enemy,1,Vector2.LEFT)
		check(not arts.stitch.is_empty() and cues.gear_cue.is_empty(),"same blade keeps pin")
		arts.direct(enemy,1,Vector2.LEFT,1)
		check(arts.stitch.is_empty() and arts.paths.streaks.size()==1,"opposite blade cuts once")
		check(cues.gear_cue.get("id")==("spool" if extra else "reverb"),"time extension versus width")
		arts.paths.tick(0.21)
		check(arts.paths.streaks.is_empty(),"cut ends")
	_start(["shears","mail","knot"])
	arts.sew(0,field.enemies.front().get_instance_id(),Vector2.ZERO,false)
	arts._physics_process(arts.stitch.until+0.01)
	check(arts.stitch.is_empty() and cues.gear_cue.is_empty(),"expired stitch is silent")
	for graze in [false,true]:
		_start(["hall","mail","eye","eye","wind","wind"])
		var target = field.enemies.front()
		arts.shoot(Vector2.RIGHT,500.0,1)
		var arrow = field.projectiles.front()
		check(arrow.plain_radius==8 and arrow.radius==18 and arrow.wind==2,"width and tail use separate modifiers")
		arrow.position = target.position + (Vector2.DOWN*(target.radius+13) if graze else Vector2.LEFT*(target.radius+13))
		arrow._physics_process(0.001)
		check(arts.feather.is_finite(),"hall leaves a pin")
		check((cues.gear_cue.get("id")=="eye")==graze,"lateral hit only")
		cues.tick(1.4)
		arts.shoot(Vector2.RIGHT,500.0,2)
		var extra_arrow = field.projectiles.back()
		check(extra_arrow.kind=="feather" and extra_arrow.volley_id==2 and extra_arrow.plain_radius==0,"linked feather, no eye bonus")
		check(cues.gear_cue.get("id")=="wind" and not arts.feather.is_finite(),"paired shot consumed pin")
	_start(["goose"])
	arts.shoot(Vector2.RIGHT,500.0,1)
	var miss = field.projectiles.front()
	miss.position = Vector2(313,12)
	arts.projectile_wall(miss)
	check(arts.feather==Vector2(312,12),"miss leaves wall feather")
	field.arts.clear_field()
	check(not arts.stitch and arts.paths.streaks.is_empty(),"no stitch after clearing")

func _lance_and_bloom() -> void:
	var arts = field.arts
	var cues = field.resonance
	for graze in [false,true]:
		_start(["heron","mail","eye"])
		var lance = field.player.weapon_rig
		var target = field.enemies.front()
		field.player.position = Vector2.ZERO
		target.position = Vector2(110,target.radius+8 if graze else 0)
		lance.angle = 0
		lance.cycle = 0.35
		lance._physics_process(0.001)
		check(arts.hit_cycle and (cues.gear_cue.get("id")=="eye")==graze,"spear shaft lateral contact only")
		lance.cycle = 0.99
		lance._physics_process(0.02)
		lance.cycle = 0.35
		lance._physics_process(0.001)
		check(lance.loaded and lance.reach>300,"short hit extends heron")
	_start(["marlin","keeper","eye","eye"])
	arts.cards.assign(["rear","cross"])
	var rig = field.player.weapon_rig
	rig.shot_count = 1
	rig.cycle = 0.32
	rig.angle = 0
	field.player.position = Vector2.ZERO
	field.enemies.front().position = Vector2(-105,0)
	rig._physics_process(0.02)
	check(rig.tip_in_flight and field.projectiles.size()==1 and field.projectiles.front().kind=="tip","detached point")
	check(field.projectiles.front().radius==14,"eye does not widen the detached point")
	rig.cycle = 0.55
	rig._physics_process(0.001)
	check(rig.back and arts.rear_hit and field.projectiles.size()==1,"returning shaft does not fire again")
	rig.cycle = 0.99
	rig._physics_process(0.02)
	check(rig.boost and not rig.back,"counter readies another long attack")
	_start(["balsam","keeper","burr","burr"])
	arts.cards.assign(["calyx","bloom"])
	var enemy = field.enemies.front()
	arts.direct(enemy,1,Vector2.LEFT)
	check(arts.seeds.size()==1 and cues.gear_cue.is_empty(),"balsam has its own seed")
	arts.rail(enemy,Vector2(312,12))
	check(arts.seeds.is_empty() and arts.calyx.is_finite() and cues.gear_cue.get("count")==2,"two rings amplify one bloom")
	var pod = arts.fire(arts.calyx,Vector2.UP,"seed",0.1,488,13)
	arts.interact(pod)
	arts.interact(pod)
	check(pod.grown and is_equal_approx(pod.radius,13*1.58) and not arts.calyx.is_finite(),"socket consumed once")
	arts.projectile_hit(pod,enemy)
	check(arts.rings.size()==3 and arts.rings.all(func(w: Dictionary) -> bool: return w.get("flower",false)),"bloom displays both radii")
	_start(["magpie","keeper","burr","crescent","pouch"])
	enemy = field.enemies.front()
	pod = arts.fire(enemy.position,Vector2.UP,"seed",0.1,488,13)
	pod.pierced[enemy.get_instance_id()] = true
	arts.projectile_hit(pod,enemy)
	var bird = field.projectiles.back()
	check(bird.kind=="bird" and cues.gear_cue.get("id")=="burr","courier and attached burr")
	bird.position = Vector2(0,-313)
	arts.projectile_wall(bird)
	check(field.projectiles.size()==7 and field.projectiles.back().kind=="petal","bird fans into five")
	cues.tick(1.4)
	arts.dead(enemy)
	check(arts.sprouts.size()==1 and cues.gear_cue.get("id")=="pouch","pouch plants on defeat")
	cues.tick(1.4)
	arts.dead(enemy)
	check(arts.sprouts.size()==1 and cues.gear_cue.is_empty(),"duplicate sprout stays silent")
	arts.clear_field()
	check(not arts.seeds and not arts.sprouts and not arts.rings,"clear planting effects")

func _rooms() -> void:
	var arts = field.arts
	field.player.hp = 220
	field.volley.charge = 2
	arts.grant("pot",8)
	arts.flags.pot = false
	field.reset_encounter(Chapter.rooms()[6].enemies,7)
	check(arts.cards.has("four") and field.player.hp==220 and field.volley.charge==2,"run state across door")
	check(field.projectiles.is_empty() and arts.paths.stamps.is_empty() and arts.bells.is_empty(),"clear room entities")
	arts.rail(field.player,Vector2(0,-312))
	arts.rail(field.enemies[0],Vector2(150,-312))
	field.reset_encounter(Chapter.rooms()[8].enemies,9)
	check(arts.live("cracked") and not arts.live("moon") and arts.shield>0,"cracked jar at room nine")
	field.reset_encounter(Chapter.rooms()[12].enemies,13)
	check(not arts.live("cracked"),"jar duration")
	_start(["dawn"])
	check(arts.cards.is_empty() and not arts.shell_used and arts.conditions.is_empty() and field.volley.charge==0,"new run clean")

func _combat_feedback() -> void:
	_start(["dawn"])
	var target: Node2D = field.enemies.front()
	field.arts.cards.append("turret")
	for kind in ["sword","bolt","sword"]:
		field.hit_feedback(target,Vector2.RIGHT,Art.CYAN,7,false,kind)
	check(field.chain_hits==3 and field.chain_damage==21 and field.last_skill=="turret","real sequence")
	field.hit_feedback(field.player,Vector2.RIGHT,Art.GOLD,6,false)
	field.hit_feedback(target,Vector2.RIGHT,Art.GOLD,0,false)
	check(field.chain_hits==3 and field.chain_damage==21,"incoming and absorbed hits")
	field.last_contact = field.LINK_WINDOW + 0.01
	field.hit_feedback(target,Vector2.RIGHT,Art.CYAN,9,false)
	check(field.chain_hits==1 and field.chain_damage==9 and field.best_chain==3 and field.last_skill=="","new chain")
	field.reset_encounter(Chapter.rooms()[2].enemies,3)
	check(field.chain_hits==0 and field.best_chain==3,"chain across door")
	var volley := field.volley
	volley.turret = true
	volley.salvo = true
	volley.install(Vector2(-220,-280))
	volley.special()
	for i in 3:
		volley.install(Vector2(220,-280))
		volley._physics_process(0.11)
		check(field.projectiles.back().kind=="salvo" and volley.bonus==2-i,"rapid fire priority")
	check(volley.shots==6,"normal ammo retained")
	volley._physics_process(0.28)
	check(field.projectiles.back().kind=="bolt" and volley.shots==5,"normal fire resumes")
	_start(["goose"])
	check(field.best_chain==0 and field.chain_hits==0,"reset run")
	var origin := Vector2(-300,-160)
	field.arts.feather = origin
	var predicted := volley.intercept(origin,500.0)
	field.arts.shoot(Vector2.RIGHT,500.0,1)
	var bolt: Node2D = field.projectiles.back()
	check(bolt.kind=="feather" and bolt.position==origin and bolt.velocity.is_equal_approx(predicted*500.0),"feather intercept")

func _hammer_tempo() -> void:
	_start(["fault"])
	var rig: Node2D = field.player.weapon_rig
	check(is_equal_approx(rig.hammer_tempo(),1.0),"unchanged opening angle")
	rig.since_hammer = 3
	check(rig.hammer_tempo() > 1.4 and rig.hammer_tempo() < 1.8,"miss recovery cap")
	rig.since_hammer = 0
	rig.recovery = 0.1
	check(rig.hammer_tempo() < 0.5,"local impact drag")
	rig.begin_room()
	check(is_equal_approx(rig.hammer_tempo(),1.0),"clean next swing")
	var arts := field.arts
	var enemy: Node2D = field.enemies.front()
	enemy.hp = 500
	arts.direct(enemy,1,Vector2.RIGHT,0,false)
	check(arts.fissures.is_empty(),"shaft leaves no mark")
	arts.direct(enemy,1,Vector2.RIGHT)
	arts.rail(enemy,Vector2(312,0))
	var rail_due: float = arts.bells.front().due
	check(is_equal_approx(rail_due,0.15),"fissure waits for wall")
	_start(["vesper"])
	enemy = field.enemies.front()
	enemy.hp = 500
	arts.direct(enemy,1,Vector2.RIGHT)
	check(arts.bells.front().due > rail_due,"planted bell delay")
	arts.enemy_bell(Vector2.ZERO)
	check(is_equal_approx(arts.bells.back().due,0.64),"enemy timing untouched")
	arts.cards.append_array(["wedge","double"])
	enemy.position = Vector2(80,0)
	arts.explode(Vector2.ZERO,120,0.25,"vesper")
	var wave: Dictionary = arts.rings.back()
	var hp: float = enemy.hp
	for tick in 18: arts._advance_ring(wave,1.0/60)
	check(is_equal_approx(enemy.hp,hp),"single outward contact")
	for tick in 18: arts._advance_ring(wave,1.0/60)
	check(enemy.hp < hp and wave.returning.size()==1 and not wave in arts.rings,"single return contact")
	check(field.resonance.caption=="겹울림","real return receipt")
	arts.explode(Vector2.ZERO,120,0.25,"vesper")
	wave = arts.rings.back()
	enemy.position = Vector2(245,0)
	hp = enemy.hp
	for tick in 36: arts._advance_ring(wave,1.0/60)
	check(enemy.hp == hp and wave.returning.is_empty(),"escaped return")
	field.reset_encounter(Chapter.rooms()[2].enemies,3)
	check(field.resonance.badge.is_empty() and arts.rings.is_empty(),"no stale link at door")

func _resonant_needle() -> void:
	_start(["fault"])
	var arts := field.arts
	var enemy: Node2D = field.enemies.front()
	var needle: Node2D = arts.fire(Vector2(70,0),Vector2.LEFT,"needle",0.1)
	var initial: float = needle.damage
	arts.bell(needle.position,"danger")
	arts.cards.append_array(["hoop","drum"])
	arts.interact(needle)
	check(not needle.grown and arts.bells.front().due>0.0,"hostile bell protected")
	arts.bell(needle.position,"hammer")
	check(not arts.interact(needle) and needle.grown and arts.bells.back().due==0,"needle sounds bell without deletion")
	var amplified: float = needle.damage
	arts.interact(needle)
	check(amplified > initial and needle.damage==amplified,"one amplification")
	check(arts.projectile_hit(needle,enemy) and field.resonance.caption=="천둥비","needle through")
	arts.bells.clear()
	arts.explode(Vector2.ZERO,120,0.1,"hammer")
	arts.rings.back().age = 0.20
	needle = arts.fire(Vector2(120,0),Vector2.LEFT,"needle",0.1)
	arts.interact(needle)
	check(needle.grown,"catch wave at rim")
	needle = arts.fire(Vector2.ZERO,Vector2.LEFT,"needle",0.1)
	arts.interact(needle)
	check(not needle.grown,"hollow ring centre")

func _salvo_links() -> void:
	_start(["dawn"])
	var arts := field.arts
	arts.cards.append_array(["turret","salvo"])
	var enemy: Node2D = field.enemies.front()
	enemy.hp = 900
	var mount := field.volley
	mount.turret = true
	mount.salvo = true
	mount.install(Vector2(200,-312))
	mount.special()
	mount.special()
	var bolts: Array[Node2D] = []
	for i in 6:
		mount._physics_process(0.30)
		bolts.append(field.projectiles.back())
	for i in [2,1,4,5]:
		arts.projectile_hit(bolts[i],enemy)
	check(field.projectiles.size()==6 and field.resonance.badge.is_empty(),"no pooling incomplete salvos")
	arts.projectile_hit(bolts[0],enemy)
	var comet: Node2D = field.projectiles.back()
	check(field.projectiles.size()==7 and comet.kind=="comet","one perfect burst")
	check(field.resonance.caption=="유성시" and comet.origin==bolts[0].origin,"shot leaves wall")
	var current := field.resonance.serial
	check(arts.projectile_hit(comet,enemy) and field.projectiles.size()==7,"pierce without recursion")
	arts.projectile_hit(bolts[3],enemy)
	check(field.projectiles.size()==8 and field.resonance.serial==current,"UI throttle independent from damage")
	field.resonance.tick(2.0)
	check(field.resonance.badge.is_empty(),"link expiry")

func _audio_priority() -> void:
	var audio := field.audio
	audio.silence()
	Sound.enabled = true
	audio.play("bolt")
	audio.play("rail")
	check(audio.last_played.has("bolt") and not audio.last_played.has("rail"),"shared launch budget")
	audio.play("peal")
	audio.play("scatter")
	audio.play("hurt")
	audio.play("snap")
	check(audio.last_played.has("peal") and not audio.last_played.has("scatter"),"accent ducks chatter")
	check(audio.last_played.has("hurt") and audio.last_played.has("snap"),"hurt and interface audible")
	Sound.enabled = false
	audio.silence()
	audio.play("surge")
	check(audio.last_played.is_empty() and audio.voices.all(func(v): return v.stream==null),"no stale sound")
