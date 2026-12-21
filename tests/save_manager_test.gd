extends SceneTree

const SAVE_MANAGER_SCRIPT := preload("res://scripts/save_manager.gd")

class DummyStateManager:
	extends Node
	var value := 0

	func get_save_data() -> Dictionary:
		return {"value": value}

	func load_save_data(data: Dictionary) -> void:
		value = int(data.get("value", 0))

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var save_manager = SAVE_MANAGER_SCRIPT.new()
	root.add_child(save_manager)
	var player := CharacterBody3D.new()
	root.add_child(player)
	var mission := DummyStateManager.new()
	root.add_child(mission)

	_cleanup_save_files()
	player.global_position = Vector3(12.0, 1.0, 34.0)
	mission.value = 10
	_check(save_manager.save_game(player, mission), "First save should succeed.")
	_check(FileAccess.file_exists("user://mremake_save.json"), "Primary save should exist.")

	player.global_position = Vector3(99.0, 1.0, 99.0)
	mission.value = 20
	_check(save_manager.save_game(player, mission, null, null, null, null, null, null, null, false), "Silent second save should succeed.")
	_check(FileAccess.file_exists("user://mremake_save.backup.json"), "Second save should create a recovery backup.")

	var tamper_file := FileAccess.open("user://mremake_save.json", FileAccess.READ)
	_check(tamper_file != null, "Primary save should be readable for checksum test.")
	if tamper_file == null:
		quit(1)
		return
	var tampered_payload: Variant = JSON.parse_string(tamper_file.get_as_text())
	tamper_file.close()
	_check(tampered_payload is Dictionary, "Primary save should contain a JSON dictionary.")
	if not tampered_payload is Dictionary:
		quit(1)
		return
	var tampered_position: Array = tampered_payload["player_position"]
	tampered_position[0] = 777.0
	var damaged := FileAccess.open("user://mremake_save.json", FileAccess.WRITE)
	_check(damaged != null, "Primary save should be writable for checksum test.")
	if damaged == null:
		quit(1)
		return
	damaged.store_string(JSON.stringify(tampered_payload))
	damaged.close()

	player.global_position = Vector3.ZERO
	mission.value = 0
	_check(save_manager.load_game(player, mission), "Load should recover from a damaged primary save.")
	_check(player.global_position.distance_to(Vector3(12.0, 1.0, 34.0)) < 0.01, "Recovery should restore the last known-good player position.")
	_check(mission.value == 10, "Recovery should restore the matching mission state.")
	_check(not save_manager._read_valid_payload("user://mremake_save.json").is_empty(), "Recovered primary save should be valid.")
	_check(not save_manager._read_valid_payload("user://mremake_save.backup.json").is_empty(), "Recovery backup should remain valid.")

	var legacy_payload := {
		"version": 1,
		"player_position": [5.0, 1.0, 7.0],
		"player_rotation_y": 0.5,
		"mission": {"value": 5}
	}
	var legacy_file := FileAccess.open("user://mremake_save.json", FileAccess.WRITE)
	_check(legacy_file != null, "Legacy save fixture should be writable.")
	if legacy_file != null:
		legacy_file.store_string(JSON.stringify(legacy_payload))
		legacy_file.close()
	player.global_position = Vector3.ZERO
	mission.value = 0
	_check(save_manager.load_game(player, mission), "Version-one saves should remain loadable.")
	_check(player.global_position.distance_to(Vector3(5.0, 1.0, 7.0)) < 0.01, "Legacy save should restore its player position.")
	_check(mission.value == 5, "Legacy save should restore its mission state.")

	_cleanup_save_files()
	print("SAVE_MANAGER_TESTS: PASS — atomic save, backup rotation, checksum-tamper recovery, backup preservation, silent autosave mode, and legacy compatibility.")
	quit(0)

func _check(condition: bool, message: String) -> void:
	if not condition:
		push_error("SAVE_MANAGER_TESTS: " + message)
		quit(1)

func _cleanup_save_files() -> void:
	for path in ["user://mremake_save.json", "user://mremake_save.backup.json", "user://mremake_save.tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
