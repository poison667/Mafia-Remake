extends Node
class_name ErrandManager

signal errand_message(message: String)
signal progression_event(event_id: String, points: int, reason: String)

enum ErrandState { NOT_OFFERED, OFFERED, PARCEL_COLLECTED, COMPLETED }

var state := ErrandState.NOT_OFFERED
var mission_manager: Node

const REWARD := 12

func setup(manager: Node) -> void:
	mission_manager = manager

func register_interaction(target_id: String) -> void:
	if state == ErrandState.NOT_OFFERED and target_id == "rosa":
		state = ErrandState.OFFERED
		errand_message.emit("Rosa: Could you take this parcel to Eddie at the diner? The note is attached. I’ll pay you $12 for the favor.".replace("", ""))
	elif state == ErrandState.OFFERED and target_id == "errand_parcel":
		state = ErrandState.PARCEL_COLLECTED
		errand_message.emit("Parcel collected. Take it to Eddie at the neighborhood diner.".replace("", ""))
	elif state == ErrandState.PARCEL_COLLECTED and target_id == "eddie":
		state = ErrandState.COMPLETED
		mission_manager.cash_balance += REWARD
		mission_manager._emit_status()
		progression_event.emit("rosa_parcel_errand", 8, "Completed Rosa's parcel delivery.")
		errand_message.emit("Eddie: That’s the parcel Rosa mentioned. Thanks for bringing it over. You earned $12.".replace("", ""))
	elif state == ErrandState.COMPLETED and target_id == "rosa":
		errand_message.emit("Rosa: Thanks again for helping with the delivery.".replace("", ""))

func get_save_data() -> Dictionary:
	return {"state": int(state)}

func load_save_data(data: Dictionary) -> void:
	state = clampi(int(data.get("state", ErrandState.NOT_OFFERED)), ErrandState.NOT_OFFERED, ErrandState.COMPLETED)

func get_journal_summary() -> String:
	var status := "Not offered"
	match state:
		ErrandState.OFFERED:
			status = "Accepted — collect Rosa's parcel."
		ErrandState.PARCEL_COLLECTED:
			status = "Parcel collected — deliver it to Eddie at the diner."
		ErrandState.COMPLETED:
			status = "Completed — $%d reward received." % REWARD
	return "NEIGHBORHOOD ERRAND  |  %s" % status
