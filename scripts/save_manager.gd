extends Node
class_name SaveManager

const SAVE_PATH := "user://mremake_save.json"
signal save_message(message: String)

func save_game(player: CharacterBody3D, mission_manager: Node, shop_manager: Node = null, errand_manager: Node = null, social_manager: Node = null, freight_manager: Node = null, retail_logistics_manager: Node = null, navigation_manager: Node = null, chapter_manager: Node = null) -> bool:
	var payload := {
		"version": 1,
		"player_position": [player.global_position.x, player.global_position.y, player.global_position.z],
		"player_rotation_y": player.rotation.y,
		"mission": mission_manager.get_save_data(),
		"shops": shop_manager.get_save_data() if shop_manager != null else {},
		"errands": errand_manager.get_save_data() if errand_manager != null else {},
		"social": social_manager.get_save_data() if social_manager != null else {},
		"freight": freight_manager.get_save_data() if freight_manager != null else {},
		"retail_logistics": retail_logistics_manager.get_save_data() if retail_logistics_manager != null else {},
		"navigation": navigation_manager.get_save_data() if navigation_manager != null else {},
		"chapters": chapter_manager.get_save_data() if chapter_manager != null else {}
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		save_message.emit("Save failed: could not open the save file.")
		return false
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
	save_message.emit("Game saved.")
	return true

func load_game(player: CharacterBody3D, mission_manager: Node, shop_manager: Node = null, errand_manager: Node = null, social_manager: Node = null, freight_manager: Node = null, retail_logistics_manager: Node = null, navigation_manager: Node = null, chapter_manager: Node = null) -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		save_message.emit("No save file exists yet. Press F5 to create one.")
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		save_message.emit("Load failed: save file could not be opened.")
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		save_message.emit("Load failed: save data is invalid.")
		return false
	var data: Dictionary = parsed
	var position_data: Variant = data.get("player_position", [])
	if not position_data is Array or position_data.size() != 3:
		save_message.emit("Load failed: player position is invalid.")
		return false
	for coordinate in position_data:
		if not (coordinate is int or coordinate is float):
			save_message.emit("Load failed: player position is invalid.")
			return false
	var mission_data: Variant = data.get("mission", {})
	if not mission_data is Dictionary:
		save_message.emit("Load failed: mission data is invalid.")
		return false
	player.global_position = Vector3(float(position_data[0]), float(position_data[1]), float(position_data[2]))
	player.rotation.y = float(data.get("player_rotation_y", 0.0))
	player.velocity = Vector3.ZERO
	mission_manager.load_save_data(mission_data)
	var shop_data: Variant = data.get("shops", {})
	if shop_manager != null and shop_data is Dictionary:
		shop_manager.load_save_data(shop_data)
	var errand_data: Variant = data.get("errands", {})
	if errand_manager != null and errand_data is Dictionary:
		errand_manager.load_save_data(errand_data)
	var social_data: Variant = data.get("social", {})
	if social_manager != null and social_data is Dictionary:
		social_manager.load_save_data(social_data)
	var freight_data: Variant = data.get("freight", {})
	if freight_manager != null and freight_data is Dictionary:
		freight_manager.load_save_data(freight_data)
	var retail_data: Variant = data.get("retail_logistics", {})
	if retail_logistics_manager != null and retail_data is Dictionary:
		retail_logistics_manager.load_save_data(retail_data)
	var navigation_data: Variant = data.get("navigation", {})
	if navigation_manager != null and navigation_data is Dictionary:
		navigation_manager.load_save_data(navigation_data)
	var chapter_data: Variant = data.get("chapters", {})
	if chapter_manager != null and chapter_data is Dictionary:
		chapter_manager.load_save_data(chapter_data)
	save_message.emit("Game loaded.")
	return true
