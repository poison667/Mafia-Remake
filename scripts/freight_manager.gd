extends Node
class_name FreightManager

signal freight_message(message: String)

enum JobState { AVAILABLE, MANIFEST_CHECKED, PALLETS_CHECKED, WAGON_CHECKED, COMPLETED }

var state := JobState.AVAILABLE
var mission_manager: Node

const REWARD := 20

func setup(manager: Node) -> void:
	mission_manager = manager

func register_interaction(target_id: String) -> void:
	if state == JobState.COMPLETED:
		if target_id == "northline_freight_manifest":
			freight_message.emit("The freight manifest is marked complete. Owen has filed the dispatch record.")
		return
	match state:
		JobState.AVAILABLE:
			if target_id == "northline_freight_manifest":
				state = JobState.MANIFEST_CHECKED
				freight_message.emit("Manifest checked. Next, inspect the three produce pallet bays beside the loading dock.")
		JobState.MANIFEST_CHECKED:
			if target_id == "northline_freight_pallets":
				state = JobState.PALLETS_CHECKED
				freight_message.emit("Pallet count confirmed: vegetables, orchard fruit, and general farm goods. Inspect the waiting freight wagon.")
		JobState.PALLETS_CHECKED:
			if target_id == "northline_freight_car":
				state = JobState.WAGON_CHECKED
				freight_message.emit("The wagon is ready for the consignment. Report the completed loading check to Owen Price.")
		JobState.WAGON_CHECKED:
			if target_id == "northline_yard_owen":
				state = JobState.COMPLETED
				mission_manager.cash_balance += REWARD
				mission_manager._emit_status()
				freight_message.emit("Owen: That's the loading check signed off. The produce consignment is cleared for dispatch. You earned $20.")
			elif target_id == "northline_freight_manifest":
				freight_message.emit("The manifest is checked. Finish the wagon inspection and report to Owen Price.")

func get_save_data() -> Dictionary:
	return {"state": int(state)}

func load_save_data(data: Dictionary) -> void:
	state = clampi(int(data.get("state", JobState.AVAILABLE)), JobState.AVAILABLE, JobState.COMPLETED)
