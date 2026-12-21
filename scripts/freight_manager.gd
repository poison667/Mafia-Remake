extends Node
class_name FreightManager

signal freight_message(message: String)
signal progression_event(event_id: String, points: int, reason: String)

enum JobState { AVAILABLE, MANIFEST_CHECKED, PALLETS_CHECKED, WAGON_CHECKED, COMPLETED }

var state := JobState.AVAILABLE
var depot_state := 0
var route_state := 0
var mission_manager: Node

const REWARD := 20

func setup(manager: Node) -> void:
	mission_manager = manager

func register_interaction(target_id: String) -> void:
	# The road depot has its own one-time stock audit, separate from the rail-yard check.
	if target_id in ["northline_delivery_route_board", "northline_delivery_produce_stop", "northline_delivery_hamlet_stop", "northline_depot_henry"]:
		_register_route_interaction(target_id)
		return
	if target_id in ["northline_depot_manifest", "northline_depot_inventory", "northline_depot_loading_bay", "northline_depot_clerk"]:
		_register_depot_interaction(target_id)
		return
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
				progression_event.emit("northline_rail_freight", 10, "Completed the Northline rail freight check.")
				mission_manager.cash_balance += REWARD
				mission_manager._emit_status()
				freight_message.emit("Owen: That's the loading check signed off. The produce consignment is cleared for dispatch. You earned $20.")
			elif target_id == "northline_freight_manifest":
				freight_message.emit("The manifest is checked. Finish the wagon inspection and report to Owen Price.")

func _register_depot_interaction(target_id: String) -> void:
	if depot_state == 4:
		if target_id == "northline_depot_manifest":
			freight_message.emit("The goods depot stock audit is complete. Martha has filed the receiving sheet.")
		return
	match depot_state:
		0:
			if target_id == "northline_depot_manifest":
				depot_state = 1
				freight_message.emit("Manifest reviewed. Inspect the three storage bays and confirm the stock categories.")
		1:
			if target_id == "northline_depot_inventory":
				depot_state = 2
				freight_message.emit("Storage count confirmed. Inspect the receiving and dispatch bay before reporting to Martha Cole.")
		2:
			if target_id == "northline_depot_loading_bay":
				depot_state = 3
				freight_message.emit("Dispatch bay checked. Report the completed stock audit to Martha Cole.")
		3:
			if target_id == "northline_depot_clerk":
				depot_state = 4
				progression_event.emit("northline_goods_depot_audit", 8, "Completed the Northline goods depot audit.")
				mission_manager.cash_balance += 15
				mission_manager._emit_status()
				freight_message.emit("Martha: The depot records are balanced. Thanks for checking the incoming stock. You earned $15.")
			elif target_id == "northline_depot_manifest":
				freight_message.emit("The manifest is already reviewed. Finish the storage and loading-bay checks, then report to Martha.")


func _register_route_interaction(target_id: String) -> void:
	if route_state == 4:
		if target_id == "northline_delivery_route_board":
			freight_message.emit("The rural delivery loop is signed off. Henry has filed the completed route sheet.")
		return
	match route_state:
		0:
			if target_id == "northline_delivery_route_board":
				route_state = 1
				freight_message.emit("Route dispatched. Check the produce collection stop east along the farm track.")
		1:
			if target_id == "northline_delivery_produce_stop":
				route_state = 2
				freight_message.emit("Produce consignment confirmed. Check the household-goods delivery stop at Northline Hamlet.")
		2:
			if target_id == "northline_delivery_hamlet_stop":
				route_state = 3
				freight_message.emit("Hamlet delivery confirmed. Return to Henry Vale at the goods depot and sign off the route.")
			elif target_id == "northline_depot_henry":
				freight_message.emit("The hamlet delivery is still waiting to be checked. Complete both route stops before signing off.")
		# The final depot sign-off is only available after both delivery stops.
	if route_state == 3 and target_id == "northline_depot_henry":
		route_state = 4
		progression_event.emit("northline_rural_delivery", 10, "Completed the Northline rural delivery loop.")
		mission_manager.cash_balance += 18
		mission_manager._emit_status()
		freight_message.emit("Henry: Both delivery stops are confirmed. The rural loop is complete. You earned $18.")

func get_save_data() -> Dictionary:
	return {"state": int(state), "depot_state": depot_state, "route_state": route_state}

func load_save_data(data: Dictionary) -> void:
	state = clampi(int(data.get("state", JobState.AVAILABLE)), JobState.AVAILABLE, JobState.COMPLETED)
	depot_state = clampi(int(data.get("depot_state", 0)), 0, 4)
	route_state = clampi(int(data.get("route_state", 0)), 0, 4)

func get_journal_summary() -> String:
	var freight_steps := ["Available — inspect the freight manifest.", "Manifest checked — inspect the produce pallet bays.", "Pallets checked — inspect the waiting freight wagon.", "Wagon checked — report to Owen Price.", "Completed — freight dispatch signed off."]
	var depot_steps := ["Available — review the goods depot manifest.", "Manifest reviewed — check storage inventory.", "Inventory checked — inspect the loading bay.", "Loading bay checked — report to Martha Cole.", "Completed — depot stock audit signed off."]
	var route_steps := ["Available — review the rural delivery route board.", "Route started — check the produce collection stop.", "Produce collected — check the Northline Hamlet stop.", "Stops confirmed — report to Henry Vale.", "Completed — rural delivery loop signed off."]
	return "RAIL FREIGHT  |  %s\nGOODS DEPOT  |  %s\nRURAL DELIVERY  |  %s" % [freight_steps[state], depot_steps[depot_state], route_steps[route_state]]
