extends Node
class_name ShopManager

signal inventory_changed(summary: String)

var mission_manager: Node
var inventory: Dictionary = {}
var retail_logistics_manager: Node

func setup(manager: Node) -> void:
	mission_manager = manager

func purchase(item_id: String, item_name: String, price: int, description: String) -> String:
	if mission_manager == null:
		return "The shop register is unavailable."
	if inventory.has(item_id):
		return "You already own %s. %s" % [item_name, description]
	if retail_logistics_manager != null and not retail_logistics_manager.has_stock_for_item(item_id):
		return "The shop is temporarily out of stock. The next warehouse replenishment will restock this item."
	if price < 0 or mission_manager.cash_balance < price:
		return "%s costs $%d. You have $%d, so you cannot afford it yet." % [item_name, price, mission_manager.cash_balance]
	mission_manager.cash_balance -= price
	inventory[item_id] = {"name": item_name, "description": description}
	if retail_logistics_manager != null:
		retail_logistics_manager.record_purchase(item_id)
	mission_manager._emit_status()
	var message := "Purchased %s for $%d. Remaining cash: $%d." % [item_name, price, mission_manager.cash_balance]
	inventory_changed.emit(get_inventory_summary())
	return message

func get_save_data() -> Dictionary:
	return {"inventory": inventory.duplicate(true)}

func load_save_data(data: Dictionary) -> void:
	var saved: Variant = data.get("inventory", {})
	if saved is Dictionary:
		inventory = saved.duplicate(true)
	else:
		inventory = {}
	inventory_changed.emit(get_inventory_summary())

func get_inventory_summary() -> String:
	if inventory.is_empty():
		return "No items yet. Visit a shop to browse its stock."
	var entries: Array[String] = []
	for item in inventory.values():
		if item is Dictionary:
			var item_name := str(item.get("name", "Unknown item"))
			var description := str(item.get("description", "No description available."))
			entries.append(item_name + "\n" + description)
	return "\n\n".join(entries)
