extends Node
class_name RetailLogisticsManager

signal logistics_changed(message: String)
signal progression_event(event_id: String, points: int, reason: String)

const DELIVERY_REWARD := 22
const ITEM_TO_STORE := {
	"northline_supermarket_basket": "supermarket",
	"northline_first_aid_kit": "pharmacy",
	"northline_home_supplies": "home_store"
}

var mission_manager: Node
var delivery_state := 0
var stock_levels := {"supermarket": 76, "pharmacy": 82, "home_store": 68}
var last_message := "Warehouse supply network standing by."

func setup(manager: Node) -> void:
	mission_manager = manager
	_emit_status()

func register_interaction(target_id: String) -> void:
	match delivery_state:
		0:
			if target_id == "northline_retail_dispatch_manifest":
				delivery_state = 1
				_set_message("Manifest approved. Check the three sorted pallets at the warehouse loading apron.")
		1:
			if target_id == "northline_retail_loading_check":
				delivery_state = 2
				_set_message("Loading check complete. Confirm the grocery consignment at Northline Supermarket.")
			elif target_id == "northline_retail_dispatch_manifest":
				_set_message("The manifest is approved. Complete the loading check before dispatch.")
		2:
			if target_id == "northline_retail_supermarket_drop":
				delivery_state = 3
				_set_message("Supermarket groceries received. Continue to the shared pharmacy and home-store receiving point.")
			elif target_id == "northline_retail_dispatch_manifest":
				_set_message("The van has left the warehouse. Confirm the supermarket delivery first.")
		3:
			if target_id == "northline_retail_shop_drop":
				delivery_state = 4
				_set_message("Pharmacy and home-store stock received. Return to Victor Hayes at the warehouse for sign-off.")
			elif target_id == "northline_retail_supermarket_drop":
				_set_message("The supermarket delivery is already confirmed. Complete the pharmacy and home-store drop.")
		4:
			if target_id == "northline_warehouse_manager":
				delivery_state = 5
				progression_event.emit("northline_retail_replenishment", 15, "Completed the three-store retail replenishment route.")
				for store_id in stock_levels.keys():
					stock_levels[store_id] = 100
				if mission_manager != null:
					mission_manager.cash_balance += DELIVERY_REWARD
					mission_manager._emit_status()
				_set_message("Victor: All three retail deliveries are signed off. Shop stock has been replenished. You earned $%d." % DELIVERY_REWARD)
			elif target_id == "northline_retail_shop_drop":
				_set_message("Both shop consignments are confirmed. Report to Victor Hayes for final sign-off.")
		5:
			if target_id == "northline_retail_dispatch_manifest":
				_set_message("The first retail replenishment run is complete. Shop stock records are current.")
			else:
				_set_message("The Northline retail route is complete and the warehouse stock records are updated.")

func has_stock_for_item(item_id: String) -> bool:
	if not ITEM_TO_STORE.has(item_id):
		return true
	var store_id: String = ITEM_TO_STORE[item_id]
	return int(stock_levels.get(store_id, 0)) > 0

func record_purchase(item_id: String) -> void:
	if not ITEM_TO_STORE.has(item_id):
		return
	var store_id: String = ITEM_TO_STORE[item_id]
	stock_levels[store_id] = maxi(0, int(stock_levels.get(store_id, 0)) - 100)
	_emit_status()

func get_save_data() -> Dictionary:
	return {"delivery_state": delivery_state, "stock_levels": stock_levels.duplicate(true), "last_message": last_message}

func load_save_data(data: Dictionary) -> void:
	delivery_state = clampi(int(data.get("delivery_state", 0)), 0, 5)
	var saved_stock: Variant = data.get("stock_levels", {})
	if saved_stock is Dictionary:
		for store_id in stock_levels.keys():
			stock_levels[store_id] = clampi(int(saved_stock.get(store_id, stock_levels[store_id])), 0, 100)
	last_message = str(data.get("last_message", "Warehouse supply network standing by."))
	_emit_status()

func _set_message(message: String) -> void:
	last_message = message
	_emit_status()

func _emit_status() -> void:
	var summary := "Supermarket %d%%  |  Pharmacy %d%%  |  Home Store %d%%" % [
		int(stock_levels["supermarket"]), int(stock_levels["pharmacy"]), int(stock_levels["home_store"])
	]
	logistics_changed.emit(summary)

func get_journal_summary() -> String:
	var stages := [
		"Available — review the warehouse dispatch manifest.",
		"Manifest approved — inspect the loading check.",
		"Loading checked — confirm the supermarket delivery.",
		"Supermarket supplied — complete pharmacy and home-store drops.",
		"Shop deliveries complete — report to Victor Hayes.",
		"Completed — all three stores replenished."
	]
	return "RETAIL SUPPLY ROUTE  |  %s\n%s" % [stages[delivery_state], _stock_summary()]

func _stock_summary() -> String:
	return "Stock levels — Supermarket %d%%  |  Pharmacy %d%%  |  Home Store %d%%" % [
		int(stock_levels["supermarket"]), int(stock_levels["pharmacy"]), int(stock_levels["home_store"])
	]
