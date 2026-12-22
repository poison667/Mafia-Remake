extends Node

signal encounter_reported(message: String, first_id: String, second_id: String)

const SCAN_INTERVAL := 1.25
const ENCOUNTER_RADIUS := 3.8
const ENCOUNTER_DURATION := 5.5
const PAIR_COOLDOWN := 38.0

var scan_elapsed := 0.0
var world_elapsed := 0.0
var encounter_total := 0
var encounter_pairs: Dictionary = {}
var last_encounter := "No neighborhood conversations observed yet."

func _ready() -> void:
	set_process(true)

func _process(delta: float) -> void:
	world_elapsed += delta
	scan_elapsed += delta
	if scan_elapsed < SCAN_INTERVAL:
		return
	scan_elapsed = 0.0
	_scan_encounters()

func _scan_encounters() -> void:
	var pedestrians := get_tree().get_nodes_in_group("pedestrian_actor")
	var residents := get_tree().get_nodes_in_group("named_character")
	for pedestrian in pedestrians:
		if not pedestrian is Node3D or not is_instance_valid(pedestrian):
			continue
		for resident in residents:
			if not resident is Node3D or not is_instance_valid(resident) or resident == pedestrian:
				continue
			if absf(pedestrian.global_position.y - resident.global_position.y) > 1.4:
				continue
			var distance := pedestrian.global_position.distance_to(resident.global_position)
			if distance > ENCOUNTER_RADIUS:
				continue
			var first_id := String(pedestrian.get("character_id"))
			var second_id := String(resident.get("character_id"))
			if first_id.is_empty() or second_id.is_empty():
				continue
			var pair_key := _pair_key(first_id, second_id)
			if float(encounter_pairs.get(pair_key, -1.0)) > world_elapsed:
				continue
			encounter_pairs[pair_key] = world_elapsed + PAIR_COOLDOWN
			var midpoint := (pedestrian.global_position + resident.global_position) * 0.5
			if pedestrian.has_method("begin_social_encounter"):
				pedestrian.call("begin_social_encounter", resident.global_position, ENCOUNTER_DURATION)
			if resident.has_method("begin_social_encounter"):
				resident.call("begin_social_encounter", pedestrian.global_position, ENCOUNTER_DURATION)
			encounter_total += 1
			var first_name := String(pedestrian.get("character_name"))
			var second_name := String(resident.get("character_name"))
			last_encounter = "%s and %s paused for a friendly neighborhood greeting." % [first_name, second_name]
			encounter_reported.emit(last_encounter, first_id, second_id)

func _pair_key(first_id: String, second_id: String) -> String:
	if first_id < second_id:
		return first_id + "|" + second_id
	return second_id + "|" + first_id

func get_journal_summary() -> String:
	return "PEDESTRIAN LIFE\nFriendly resident encounters observed: %d.\nLatest: %s" % [encounter_total, last_encounter]
