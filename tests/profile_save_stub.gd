extends Node

var value := 0

func get_save_data() -> Dictionary:
	return {"value": value}

func load_save_data(data: Dictionary) -> void:
	value = int(data.get("value", 0))
