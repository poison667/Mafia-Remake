extends Node
class_name ErrandManager

signal errand_message(message: String)

enum ErrandState { AVAILABLE, PARCEL_COLLECTED, COMPLETED }

var state := ErrandState.AVAILABLE
var mission_manager: Node

const REWARD := 12

func setup(manager: Node) -> void:
	mission_manager = manager

func register_interaction(target_id: String) -> void:
	if state == ErrandState.AVAILABLE and target_id == "rosa":
		state = ErrandState.AVAILABLE
		err​​and_message.emit("Rosa: Could you take this parcel to Eddie at the diner? The note is attached. I’ll pay you $12 for the favor.".replace("​​", ""))
	elif state == ErrandState.AVAILABLE and target_id == "errand_parcel":
		state = ErrandState.PARCEL_COLLECTED
		err​​and_message.emit("Parcel collected. Take it to Eddie at the neighborhood diner.".replace("​​", ""))
	elif state == ErrandState.PARCEL_COLLECTED and target_id == "eddie":
		state = ErrandState.COMPLETED
		mission_manager.cash_balance += REWARD
		mission_manager._emit_status()
		err​​and_message.emit("Eddie: That’s the parcel Rosa mentioned. Thanks for bringing it over. You earned $12.".replace("​​", ""))
	elif state == ErrandState.COMPLETED and target_id == "rosa":
		err​​and_message.emit("Rosa: Thanks again for helping with the delivery.".replace("​​", ""))

func get_save_data() -> Dictionary:
	return {"state": int(state)}

func load_save_data(data: Dictionary) -> void:
	state = clampi(int(data.get("state", ErrandState.AVAILABLE)), ErrandState.AVAILABLE, ErrandState.COMPLETED)
