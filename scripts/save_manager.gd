extends Node
class_name SaveManager

const SAVE_PATH := "user://mremake_save.json"
const BACKUP_PATH := "user://mremake_save.backup.json"
const TEMP_PATH := "user://mremake_save.tmp"
const SAVE_VERSION := 3

signal save_message(message: String)

func save_game(player: CharacterBody3D, mission_manager: Node, shop_manager: Node = null, errand_manager: Node = null, social_manager: Node = null, freight_manager: Node = null, retail_logistics_manager: Node = null, navigation_manager: Node = null, chapter_manager: Node = null, notify: bool = true, profile_manager: Node = null, story_manager: Node = null) -> bool:
	if player == null or mission_manager == null:
		_report_save_message("Save failed: required game state is unavailable.", notify)
		return false
	var payload := {
		"version": SAVE_VERSION,
		"saved_at": Time.get_datetime_string_from_system(),
		"player_position": [player.global_position.x, player.global_position.y, player.global_position.z],
		"player_rotation_y": player.rotation.y,
		"mission": mission_manager.get_save_data(),
		"shops": shop_manager.get_save_data() if shop_manager != null else {},
		"errands": errand_manager.get_save_data() if errand_manager != null else {},
		"social": social_manager.get_save_data() if social_manager != null else {},
		"freight": freight_manager.get_save_data() if freight_manager != null else {},
		"retail_logistics": retail_logistics_manager.get_save_data() if retail_logistics_manager != null else {},
		"navigation": navigation_manager.get_save_data() if navigation_manager != null else {},
		"chapters": chapter_manager.get_save_data() if chapter_manager != null else {},
		"profile": profile_manager.get_save_data() if profile_manager != null else {},
		"story_consequences": story_manager.get_save_data() if story_manager != null else {}
	}
	payload["checksum"] = _calculate_checksum(payload)
	if not _write_payload_atomically(payload):
		_report_save_message("Save failed: the previous save was preserved.", notify)
		return false
	if notify:
		save_message.emit("Game saved safely. A recovery backup is maintained.")
	return true

func load_game(player: CharacterBody3D, mission_manager: Node, shop_manager: Node = null, errand_manager: Node = null, social_manager: Node = null, freight_manager: Node = null, retail_logistics_manager: Node = null, navigation_manager: Node = null, chapter_manager: Node = null, profile_manager: Node = null, story_manager: Node = null) -> bool:
	if player == null or mission_manager == null:
		save_message.emit("Load failed: required game systems are unavailable.")
		return false
	var payload: Dictionary = _read_valid_payload(SAVE_PATH)
	var recovered_from_backup := false
	if payload.is_empty():
		payload = _read_valid_payload(BACKUP_PATH)
		recovered_from_backup = not payload.is_empty()
	if payload.is_empty():
		save_message.emit("Load failed: no valid save or recovery backup was found.")
		return false
	var position_data: Variant = payload.get("player_position", [])
	if not position_data is Array or position_data.size() != 3:
		save_message.emit("Load failed: player position is invalid.")
		return false
	for coordinate in position_data:
		if not (coordinate is int or coordinate is float):
			save_message.emit("Load failed: player position is invalid.")
			return false
		if absf(float(coordinate)) > 100000.0:
			save_message.emit("Load failed: player position is outside valid world bounds.")
			return false
	var mission_data: Variant = payload.get("mission", {})
	if not mission_data is Dictionary:
		save_message.emit("Load failed: mission data is invalid.")
		return false
	# Validate the entire payload before mutating any live game systems.
	var optional_sections := ["shops", "errands", "social", "freight", "retail_logistics", "navigation", "chapters", "profile", "story_consequences"]
	for section in optional_sections:
		var section_data: Variant = payload.get(section, {})
		if not section_data is Dictionary:
			save_message.emit("Load failed: %s data is invalid." % section)
			return false
	player.global_position = Vector3(float(position_data[0]), float(position_data[1]), float(position_data[2]))
	player.rotation.y = float(payload.get("player_rotation_y", 0.0))
	player.velocity = Vector3.ZERO
	mission_manager.load_save_data(mission_data)
	_apply_optional_section(payload, "shops", shop_manager)
	_apply_optional_section(payload, "errands", errand_manager)
	_apply_optional_section(payload, "social", social_manager)
	_apply_optional_section(payload, "freight", freight_manager)
	_apply_optional_section(payload, "retail_logistics", retail_logistics_manager)
	_apply_optional_section(payload, "navigation", navigation_manager)
	_apply_optional_section(payload, "chapters", chapter_manager)
	_apply_optional_section(payload, "profile", profile_manager)
	_apply_optional_section(payload, "story_consequences", story_manager)
	if recovered_from_backup:
		_restore_recovered_payload(payload)
		save_message.emit("The main save was damaged. Your recovery backup was loaded and restored.")
	else:
		save_message.emit("Game loaded successfully.")
	return true

func _report_save_message(message: String, notify: bool) -> void:
	if notify:
		save_message.emit(message)
	else:
		push_warning(message)

func _apply_optional_section(payload: Dictionary, key: String, manager: Node) -> void:
	if manager == null:
		return
	var section: Variant = payload.get(key, {})
	if section is Dictionary:
		manager.load_save_data(section)

func _read_valid_payload(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		return {}
	var payload: Dictionary = parsed
	var version := int(payload.get("version", 0))
	if version < 1 or version > SAVE_VERSION:
		return {}
	var checksum: Variant = payload.get("checksum", "")
	# Version-one saves predate checksums and remain loadable for migration.
	if version >= 2:
		if not checksum is String or String(checksum).is_empty():
			return {}
		var unsigned_payload := payload.duplicate(true)
		unsigned_payload.erase("checksum")
		if String(checksum) != _calculate_checksum(unsigned_payload):
			return {}
	if not payload.get("mission", {}) is Dictionary:
		return {}
	return payload

func _restore_recovered_payload(payload: Dictionary) -> void:
	# Restore without rotating the good backup over the damaged primary file.
	var restored := payload.duplicate(true)
	restored["version"] = SAVE_VERSION
	restored["saved_at"] = Time.get_datetime_string_from_system()
	restored.erase("checksum")
	restored["checksum"] = _calculate_checksum(restored)
	var temp_file := FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if temp_file == null:
		return
	temp_file.store_string(JSON.stringify(restored, "\t"))
	temp_file.flush()
	var write_ok := temp_file.get_error() == OK
	temp_file.close()
	if not write_ok:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEMP_PATH))
		return
	var save_absolute := ProjectSettings.globalize_path(SAVE_PATH)
	var temp_absolute := ProjectSettings.globalize_path(TEMP_PATH)
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(save_absolute)
	DirAccess.rename_absolute(temp_absolute, save_absolute)

func _calculate_checksum(payload: Dictionary) -> String:
	var context := HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(JSON.stringify(payload).to_utf8_buffer())
	return context.finish().hex_encode()

func _write_payload_atomically(payload: Dictionary) -> bool:
	var temp_file := FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if temp_file == null:
		return false
	temp_file.store_string(JSON.stringify(payload, "\t"))
	temp_file.flush()
	var write_ok := temp_file.get_error() == OK
	temp_file.close()
	if not write_ok:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEMP_PATH))
		return false
	# Keep the last known-good file as a recovery point before replacing it.
	var save_absolute := ProjectSettings.globalize_path(SAVE_PATH)
	var backup_absolute := ProjectSettings.globalize_path(BACKUP_PATH)
	var temp_absolute := ProjectSettings.globalize_path(TEMP_PATH)
	if FileAccess.file_exists(SAVE_PATH):
		if FileAccess.file_exists(BACKUP_PATH):
			DirAccess.remove_absolute(backup_absolute)
		var backup_error := DirAccess.rename_absolute(save_absolute, backup_absolute)
		if backup_error != OK:
			DirAccess.remove_absolute(temp_absolute)
			return false
	var replace_error := DirAccess.rename_absolute(temp_absolute, save_absolute)
	if replace_error != OK:
		if FileAccess.file_exists(BACKUP_PATH) and not FileAccess.file_exists(SAVE_PATH):
			DirAccess.rename_absolute(backup_absolute, save_absolute)
		DirAccess.remove_absolute(temp_absolute)
		return false
	return true
