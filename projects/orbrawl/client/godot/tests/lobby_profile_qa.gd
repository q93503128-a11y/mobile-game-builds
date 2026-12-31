extends SceneTree
## Run from the Godot project with --script res://tests/lobby_profile_qa.gd.
## Use an isolated QA user directory and a rendering driver.
## Each fresh process measures one first visit per tab. No timed PNG writes.

const TABS := ["shop", "gear", "adventure", "growth", "home"]
const CYCLES := 120
const FRAMES_PER_TAB := 12

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	root.size = Vector2i(393, 873)
	var main := (load("res://scenes/Main.tscn") as PackedScene).instantiate()
	var start := Time.get_ticks_usec()
	root.add_child(main)
	var built := Time.get_ticks_usec()
	await RenderingServer.frame_post_draw
	_record("home", start, built, Time.get_ticks_usec())
	for frame in FRAMES_PER_TAB:
		await RenderingServer.frame_post_draw
	var times: Array[float] = []
	var first: Dictionary
	var last: Dictionary
	var limit := 1 if OS.get_cmdline_user_args().has("--first-only") else CYCLES
	for cycle in range(limit + 1):
		for tab in TABS:
			start = Time.get_ticks_usec()
			main.call("_navigate", tab)
			built = Time.get_ticks_usec()
			await RenderingServer.frame_post_draw
			var drawn := Time.get_ticks_usec()
			if cycle == 0:
				_record("return_home" if tab == "home" else tab, start, built, drawn)
			else:
				times.append((drawn - start) / 1000.0)
			for frame in FRAMES_PER_TAB - 1:
				await RenderingServer.frame_post_draw
		if cycle == 0 or cycle == limit or cycle % 10 == 0:
			last = _sample(main)
			if cycle == 0:
				first = last
			print("LOBBY_SAMPLE cycle=", cycle, " ", JSON.stringify(last))
	_report_delays(times)
	times.sort()
	print("LOBBY_REPEAT n=%d p50=%.2f p95=%.2f max=%.2f" % [times.size(), times[ceili(times.size() * 0.5) - 1], times[ceili(times.size() * 0.95) - 1], times.back()])
	var stable: bool = first.nodes == last.nodes and first.orphans == last.orphans \
			and first.images == last.images and first.textures == last.textures
	var art: Texture2D = main.ui.screen_root.get_child(0).artwork.get("res://assets/ui/backgrounds/armory.png")
	if not art:
		push_error("Missing gear texture after returning home")
		quit(2)
		return
	var ref: WeakRef = weakref(art)
	art = null
	main.call("_start_chapter")
	for frame in 4:
		await RenderingServer.frame_post_draw
	var released := ref.get_ref() == null
	print("LOBBY_END stable=", stable, " released=", released, " textures=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED))
	quit(0 if stable and released else 2)

func _record(tab: String, start: int, built: int, drawn: int) -> void:
	print("LOBBY_FIRST %s build=%.2f frame=%.2f" % [tab, (built - start) / 1000.0, (drawn - start) / 1000.0])

func _sample(main: Node) -> Dictionary:
	return {
		"nodes": get_node_count(),
		"orphans": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
		"images": main.ui.screen_root.get_child(0).artwork.size(),
		"static": OS.get_static_memory_usage(),
		"textures": RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)
	}

func _report_delays(times: Array[float]) -> void:
	# Defer reporting until after sampling. Two 60 Hz intervals are a
	# diagnostic marker, not a fixed pass/fail threshold.
	for i in TABS.size():
		var slow := 0
		var peak := 0.0
		var cycle := 0
		for n in range(i, times.size(), TABS.size()):
			if times[n] > 2000.0 / 60.0:
				slow += 1
			if times[n] > peak:
				peak = times[n]
				cycle = floori(float(n) / TABS.size()) + 1
		print("LOBBY_DELAY %s over_33ms=%d max=%.2f cycle=%d" % [TABS[i], slow, peak, cycle])
