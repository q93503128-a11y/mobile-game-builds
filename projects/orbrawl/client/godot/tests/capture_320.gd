extends SceneTree

func _initialize() -> void:
	call_deferred("_capture_home")

func _capture_home() -> void:
	root.size = Vector2i(320, 700)
	var packed: PackedScene = load("res://scenes/Main.tscn")
	var main_scene: Node = packed.instantiate()
	root.add_child(main_scene)
	await process_frame
	await process_frame
	await process_frame
	var result := _save_capture("home-320x700.png")
	print("NARROW_CAPTURE error=%s path=%s" % [result, _qa_path("home-320x700.png")])
	quit(0 if result == OK else 1)

func _save_capture(file_name: String) -> int:
	if DisplayServer.get_name() == "headless":
		return ERR_UNAVAILABLE
	var texture: ViewportTexture = root.get_texture()
	if texture == null:
		return ERR_UNAVAILABLE
	return texture.get_image().save_png(_qa_path(file_name))

func _qa_path(file_name: String) -> String:
	var temp_root := OS.get_environment("TEMP")
	if temp_root.is_empty():
		temp_root = OS.get_environment("TMPDIR")
	if temp_root.is_empty():
		temp_root = OS.get_user_data_dir()
	var folder := temp_root.path_join("orbrawl_qa")
	DirAccess.make_dir_recursive_absolute(folder)
	return folder.path_join(file_name)
