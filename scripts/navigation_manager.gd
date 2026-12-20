extends Node

signal navigation_changed(summary: String)
signal location_changed(location_name: String)
signal waypoint_changed(destination_name: String)

const LOCATIONS := [
	{"id":"bell_main","name":"Bell Street — Main Avenue","region":"Bell Street","position":Vector3(0,0,1)},
	{"id":"bell_market","name":"Bell Street Market","region":"Bell Street","position":Vector3(51,0,47)},
	{"id":"bell_civic","name":"Bell Street Civic Square","region":"Bell Street","position":Vector3(48,0,-22)},
	{"id":"northline_hamlet","name":"Northline Hamlet","region":"Northline","position":Vector3(-52,0,82)},
	{"id":"northline_square","name":"Northline Town Square","region":"Northline","position":Vector3(-60,0,103)},
	{"id":"northline_visitor","name":"Northline Visitor Centre","region":"Northline","position":Vector3(-18,0,132)},
	{"id":"northline_supermarket","name":"Northline Supermarket","region":"Northline","position":Vector3(6,0,166)},
	{"id":"northline_warehouse","name":"Northline Trade Warehouse","region":"Northline","position":Vector3(96,0,171)},
	{"id":"westfield_green","name":"Westfield Community Green","region":"Westfield","position":Vector3(38,0,-39)},
	{"id":"willow_lake","name":"Willow Lake","region":"Willow Lake","position":Vector3(-111,0,113)},
	{"id":"ridgeview_lodge","name":"Ridgeview Lodge","region":"Ridgeview","position":Vector3(-128,0,-93)},
	{"id":"pine_hollow","name":"Pine Hollow Campground","region":"Pine Hollow","position":Vector3(-58,0,-116)}
]

var current_location := "Bell Street"
var waypoint_id := ""
var discovered: Array[String] = []
var update_timer := 0.0
var last_player_position := Vector3.ZERO

func get_locations() -> Array:
	return LOCATIONS.duplicate(true)

func set_waypoint(id: String) -> void:
	for place in LOCATIONS:
		if String(place["id"]) == id:
			waypoint_id = id
			waypoint_changed.emit(String(place["name"]))
			_emit_navigation_summary(last_player_position)
			return

func clear_waypoint() -> void:
	waypoint_id = ""
	waypoint_changed.emit("No destination selected")
	navigation_changed.emit("No active destination.")

func get_waypoint_position() -> Vector3:
	for place in LOCATIONS:
		if String(place["id"]) == waypoint_id:
			return place["position"]
	return Vector3.ZERO

func get_waypoint_name() -> String:
	for place in LOCATIONS:
		if String(place["id"]) == waypoint_id:
			return String(place["name"])
	return "No destination"

func get_waypoint_summary(position: Vector3) -> String:
	if waypoint_id.is_empty():
		return "No destination selected. Choose a location from the map."
	var destination := get_waypoint_position()
	var distance := Vector2(position.x - destination.x, position.z - destination.z).length()
	return "%s\nDistance: %d m   Bearing: %s\nDestination: X %d, Z %d" % [
		get_waypoint_name(), roundi(distance), _compass_direction(destination - position),
		roundi(destination.x), roundi(destination.z)
	]

func update_player_position(position: Vector3, delta: float) -> void:
	last_player_position = position
	update_timer -= delta
	if update_timer > 0.0:
		return
	update_timer = 0.5
	var next_location := _detect_location(position)
	if next_location != current_location:
		current_location = next_location
		location_changed.emit(current_location)
	if not discovered.has(current_location):
		discovered.append(current_location)
	if not waypoint_id.is_empty():
		var destination := get_waypoint_position()
		var distance := Vector2(position.x - destination.x, position.z - destination.z).length()
		if distance <= 12.0:
			navigation_changed.emit("Arrived near " + get_waypoint_name() + ".")
		else:
			navigation_changed.emit(get_waypoint_summary(position))

func _emit_navigation_summary(position: Vector3) -> void:
	navigation_changed.emit(get_waypoint_summary(position))

func _detect_location(position: Vector3) -> String:
	var closest_region := ""
	var closest_distance := 999999.0
	for place in LOCATIONS:
		var p: Vector3 = place["position"]
		var distance := Vector2(position.x - p.x, position.z - p.z).length()
		if distance < closest_distance:
			closest_distance = distance
			closest_region = String(place["region"])
	if closest_distance <= 22.0:
		return closest_region
	if position.x > -15.0 and position.x < 110.0 and position.z > 135.0:
		return "Northline Retail District"
	if position.x > -110.0 and position.x < 20.0 and position.z > 90.0:
		return "Northline Countryside"
	if position.x < -75.0 and position.z > 65.0:
		return "Willow Lake Country"
	if position.x < -105.0 and position.z < -55.0:
		return "Ridgeview Highlands"
	if position.x > -80.0 and position.x < 55.0 and position.z < -10.0:
		return "Westfield"
	if position.x > -100.0 and position.x < 100.0 and position.z > -60.0 and position.z < 70.0:
		return "Bell Street"
	return "Northline Countryside"

func _compass_direction(offset: Vector3) -> String:
	var angle := rad_to_deg(atan2(offset.x, -offset.z))
	var directions := ["N","NE","E","SE","S","SW","W","NW"]
	return directions[posmod(roundi(angle / 45.0), 8)]

func get_save_data() -> Dictionary:
	return {"waypoint_id": waypoint_id, "discovered": discovered.duplicate()}

func load_save_data(data: Dictionary) -> void:
	var saved_id := String(data.get("waypoint_id", ""))
	waypoint_id = ""
	for place in LOCATIONS:
		if String(place["id"]) == saved_id:
			waypoint_id = saved_id
			break
	discovered.clear()
	var saved_discovered: Variant = data.get("discovered", [])
	if saved_discovered is Array:
		for entry in saved_discovered:
			if entry is String and not discovered.has(entry):
				discovered.append(entry)
	waypoint_changed.emit(get_waypoint_name())
	_emit_navigation_summary(last_player_position)
