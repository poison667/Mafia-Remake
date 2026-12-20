extends Control

var locations: Array = []
var player_position := Vector3.ZERO
var waypoint_id := ""

func set_map_data(new_locations: Array, position: Vector3, destination_id: String) -> void:
	locations = new_locations
	player_position = position
	waypoint_id = destination_id
	queue_redraw()

func _draw() -> void:
	var map_rect := Rect2(Vector2.ZERO, size)
	draw_rect(map_rect, Color(0.075, 0.09, 0.09, 0.98), true)
	draw_rect(map_rect, Color(0.60, 0.49, 0.33), false, 2.0)
	for grid_index in range(1, 6):
		var fraction := float(grid_index) / 6.0
		var x := size.x * fraction
		var y := size.y * fraction
		draw_line(Vector2(x, 0), Vector2(x, size.y), Color(0.27, 0.30, 0.28, 0.7), 1.0)
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(0.27, 0.30, 0.28, 0.7), 1.0)
	var font := get_theme_default_font()
	draw_string(font, Vector2(8, 16), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.92, 0.84, 0.66))
	draw_string(font, Vector2(size.x - 16, size.y - 8), "S", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.92, 0.84, 0.66))
	var destination_point := Vector2.ZERO
	var has_destination := false
	for place in locations:
		var point: Vector3 = place["position"]
		var map_point := _world_to_map(point)
		var selected := String(place["id"]) == waypoint_id
		draw_circle(map_point, 5.0 if selected else 3.5, Color(1.0, 0.72, 0.34) if selected else Color(0.74, 0.78, 0.72))
		if selected:
			destination_point = map_point
			has_destination = true
		draw_string(font, map_point + Vector2(7, -5), String(place["name"]), HORIZONTAL_ALIGNMENT_LEFT, 140, 10, Color(0.84, 0.85, 0.78))
	var player_point := _world_to_map(player_position)
	if has_destination:
		draw_line(player_point, destination_point, Color(0.95, 0.64, 0.27, 0.9), 2.0)
	draw_circle(player_point, 6.0, Color(0.30, 0.78, 1.0))
	draw_arc(player_point, 9.0, 0.0, TAU, 24, Color(0.30, 0.78, 1.0), 1.5)
	draw_string(font, player_point + Vector2(9, 14), "YOU", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.55, 0.85, 1.0))

func _world_to_map(point: Vector3) -> Vector2:
	var px := clampf((point.x + 180.0) / 360.0, 0.0, 1.0) * size.x
	var py := clampf((point.z + 180.0) / 360.0, 0.0, 1.0) * size.y
	return Vector2(px, py)
