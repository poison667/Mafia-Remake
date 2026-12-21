extends SceneTree
## Runs the real main scene under a display-backed renderer and saves its viewport.
## This is a runtime capture, not a synthetic or editor-generated illustration.

func _initialize() -> void:
	call_deferred("_capture_running_game")

func _capture_running_game() -> void:
	var packed_scene := load("res://scenes/main.tscn") as PackedScene
	if packed_scene == null:
		push_error("Runtime capture failed: could not load res://scenes/main.tscn")
		quit(2)
		return

	var game_scene := packed_scene.instantiate()
	get_root().add_child(game_scene)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	# Allow _ready(), procedural world construction, camera activation and
	# several rendered frames to complete before reading the real viewport.
	for frame_index in range(180):
		await process_frame

	var player := game_scene.get_tree().get_first_node_in_group("player_character")
	if player == null:
		push_error("Runtime capture failed: player_character group was not created")
		quit(3)
		return

	var player_camera := player.get_node_or_null("CameraPivot/SpringArm3D/Camera3D") as Camera3D
	if player_camera == null:
		push_error("Runtime capture failed: player camera was not found")
		quit(4)
		return
	# Use a separate temporary camera: the player camera rig updates its own transform
	# every frame and can overwrite a direct transform override before the screenshot.
	var capture_camera := Camera3D.new()
	capture_camera.name = "CICaptureCamera"
	game_scene.add_child(capture_camera)
	capture_camera.global_position = Vector3(63.0, 8.5, -8.0)
	capture_camera.look_at(Vector3(48.0, 1.0, -24.0), Vector3.UP)
	capture_camera.fov = 62.0
	capture_camera.make_current()
	await process_frame
	await process_frame

	var output_dir := ProjectSettings.globalize_path("res://artifacts")
	var mkdir_error := DirAccess.make_dir_recursive_absolute(output_dir)
	if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
		push_error("Runtime capture failed: could not create artifacts directory")
		quit(5)
		return

	var image := get_root().get_texture().get_image()
	if image.is_empty():
		push_error("Runtime capture failed: viewport image is empty")
		quit(6)
		return

	var output_path := output_dir.path_join("bell-street-runtime.png")
	var save_error := image.save_png(output_path)
	if save_error != OK:
		push_error("Runtime capture failed: PNG save returned %s" % save_error)
		quit(7)
		return

	var manifest := FileAccess.open(output_dir.path_join("capture-manifest.txt"), FileAccess.WRITE)
	if manifest != null:
		manifest.store_line("Source scene: res://scenes/main.tscn")
		manifest.store_line("Capture: live Godot viewport after 180 rendered frames")
		manifest.store_line("Camera: independent temporary CI camera framed on Bell Square fountain")
		manifest.store_line("Renderer: Compatibility")
		manifest.store_line("Image: %s x %s" % [image.get_width(), image.get_height()])
		manifest.close()

	print("RUNTIME_CAPTURE_OK: ", output_path, " (", image.get_width(), "x", image.get_height(), ")")
	quit(0)
