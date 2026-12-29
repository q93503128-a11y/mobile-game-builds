extends SceneTree
## Run only with an empty user directory and --fixed-fps 60. Optional -- png
## writes real viewport captures to the isolated TEMP directory.
const Cast := preload("res://scripts/roster.gd")
const Save := preload("res://scripts/profile_store.gd")
var scene: Node
var profile: Node
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func wait_frames(frames := 20) -> void:
	for i in frames: await process_frame

func tap(b: Button) -> void:
	check(is_instance_valid(b) and not b.disabled,"enabled button")
	if not is_instance_valid(b): return
	var input := InputEventMouseButton.new()
	input.button_index = MOUSE_BUTTON_LEFT
	input.position = b.get_global_rect().get_center()
	for down in [true,false]:
		input.pressed = down
		root.push_input(input,true)
		await process_frame
	await wait_frames()

func button(title: String) -> Button:
	for b: Button in scene.ui.find_children("*","Button",true,false):
		if b.is_visible_in_tree() and b.accessibility_name==title: return b
	return null

func snap(key: String) -> void:
	if "png" not in OS.get_cmdline_user_args(): return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	check(image.get_size()==root.size,"native resolution")
	check(image.save_png(OS.get_environment("TEMP")+"/"+key+".png")==OK,"save "+key)

func _run() -> void:
	if FileAccess.file_exists(Save.SAVE_PATH):
		push_error("Use a clean, isolated profile")
		quit(2)
		return
	profile = root.get_node("ProfileStore")
	scene = load("res://scenes/Main.tscn").instantiate()
	root.add_child(scene)
	await wait_frames()
	var v = scene.ui._lobby()
	await snap("home-rowan")
	await tap(v.refs.cast_button)
	for id in Cast.IDS:
		await tap(v.refs.portraits[id])
		check(v.refs.try_cast.get_global_rect().size.x>200,"trial CTA "+id)
		if id not in ["rico","mano"]: await snap(id)
	await tap(v.refs.portraits.rico)
	await tap(v.refs.stars[5])
	await snap("roster")
	var wallet: int = profile.gems
	profile.gems = 0
	await tap(v.refs.gem_cast)
	await snap("insufficient")
	check(v.refs.accept_cast.disabled,"insufficient gems")
	await tap(button("돌아가기"))
	# Restore the starting wallet. No extra currency in the purchase path.
	profile.gems = wallet
	await tap(v.refs.gem_cast)
	await snap("gems")
	await tap(v.refs.accept_cast)
	check(profile.gems==wallet-Cast.RICO_GEMS and profile.roster.rank_of("rico")==0,"recruit")
	await tap(v.refs.select_cast)
	await wait_frames(110)
	check(profile.roster.active=="rico","selected")
	await snap("home")
	await tap(v.refs.nav_buttons[1])
	v = scene.ui._lobby()
	await snap("gear")
	await tap(v.refs.cast_button)
	await tap(v.refs.portraits.mano)
	await tap(v.refs.stars[5])
	await snap("mano")
	var before := FileAccess.get_file_as_string(Save.SAVE_PATH)
	await tap(v.refs.try_cast)
	check(scene.run_director.trial and scene.arena.power.kind=="mano" and scene.arena.power.rank==5,"preview choice")
	await snap("trial")
	await tap(scene.ui.field.refs.pause)
	await tap(button("캐릭터"))
	await snap("pause")
	await tap(scene.ui.modal_root.get_child(0).refs.inspect[5])
	await snap("trait")
	await tap(button("챕터 포기"))
	await snap("abandon")
	await tap(button("포기하고 결과 보기"))
	await snap("result")
	check(not button("구간 보상 확인") and not button("완주 보상 받기"),"no claim in trial")
	await tap(button("홈으로"))
	check(before==FileAccess.get_file_as_string(Save.SAVE_PATH) and profile.roster.active=="rico","no profile write or selection change")
	seed(44)
	await tap(scene.ui._lobby().refs.start)
	check(not scene.run_director.trial and scene.arena.power.kind=="rico" and scene.arena.power.rank==0,"persistent pick")
	await snap("field")
	scene._abandon_chapter()
	scene._return_home()
	# Weekly reward first. Inject only the remaining pieces to exercise
	# the upgrade transaction in this disposable profile.
	profile.roster.note_checkpoint()
	await wait_frames()
	v = scene.ui._lobby()
	await tap(v.refs.cast_button)
	# In a short viewport the last action can be behind the fixed footer.
	v.refs.popup_scroll.ensure_control_visible(v.refs.weekly)
	await process_frame
	check(v.refs.popup_scroll.get_global_rect().has_point(v.refs.weekly.get_global_rect().get_center()),"weekly action visible")
	await tap(v.refs.weekly)
	if not v.refs.has("accept_cast"):
		push_error("weekly confirmation did not open")
		quit(1)
		return
	await snap("weekly")
	await tap(v.refs.accept_cast)
	check(not profile.roster.available() and profile.roster.pieces[0]==Cast.WEEKLY[0],"weekly receipt")
	profile.roster.pieces[0] = Cast.PRICES[1]
	await tap(v.refs.portraits.rico)
	await tap(v.refs.rank_up)
	await snap("upgrade")
	await tap(v.refs.accept_cast)
	profile._load_profile()
	check(profile.roster.rank_of("rico")==1 and profile.roster.pieces[0]==0,"permanent upgrade")
	scene.queue_free()
	for i in 16:
		OS.delay_msec(12)
		await process_frame
	print("CAST FLOW checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
