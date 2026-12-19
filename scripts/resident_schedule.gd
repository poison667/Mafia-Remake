extends Node

signal phase_changed(phase_name: String)

const CYCLE_LENGTH := 240.0
const PHASE_LENGTH := 80.0
const UPDATE_INTERVAL := 0.5
const MOVE_SPEED := 2.4

var elapsed := 0.0
var update_elapsed := 0.0
var residents: Array = []
var current_phase := -1

func setup(schedule_entries: Array) -> void:
	residents = schedule_entries.duplicate()
	elapsed = 0.0
	update_elapsed = UPDATE_INTERVAL
	_update_schedule(true)

func _process(delta: float) -> void:
	elapsed = fposmod(elapsed + delta, CYCLE_LENGTH)
	update_elapsed += delta
	if update_elapsed < UPDATE_INTERVAL:
		return
	var step := minf(update_elapsed, 1.0)
	update_elapsed = 0.0
	_update_schedule(false)
	_move_residents(step)

func _update_schedule(force: bool) -> void:
	var phase := int(floor(elapsed / PHASE_LENGTH))
	if not force and phase == current_phase:
		return
	current_phase = phase
	var names := ["At home", "Gathering in the garden", "Around the residential lane"]
	phase_changed.emit(names[phase])

func _move_residents(delta: float) -> void:
	var destination_key := "home"
	if current_phase == 1:
		destination_key = "garden"
	elif current_phase == 2:
		destination_key = "lane"
	for entry in residents:
		if not entry is Dictionary:
			continue
		var actor: Node3D = entry.get("actor")
		if actor == null or not is_instance_valid(actor):
			continue
		var destination: Vector3 = entry.get(destination_key, actor.global_position)
		actor.global_position = actor.global_position.move_toward(destination, MOVE_SPEED * delta)
