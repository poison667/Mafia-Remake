extends Node
class_name MissionManager

signal mission_changed(title: String, objective: String)
signal mission_finished(message: String)

enum MissionState { NOT_STARTED, ACTIVE, COMPLETED }

var state := MissionState.NOT_STARTED
var objective_index := 0
var completed_count := 0

const MISSION_TITLE := "A Favor for the Neighborhood"
const OBJECTIVES := [
	"Speak with Nico Bellini to hear about a neighborhood concern.",
	"Read the community noticeboard near the end of the street.",
	"Return to Nico Bellini and report what you found."
]

func _ready() -> void:
	_emit_status()

func register_interaction(target_id: String) -> void:
	if state == MissionState.NOT_STARTED:
		if target_id == "nico":
			state = MissionState.ACTIVE
			objective_index = 1
			_emit_status()
		return
	if state != MissionState.ACTIVE:
		return
	if objective_index == 1 and target_id == "noticeboard":
		objective_index = 2
		_emit_status()
	elif objective_index == 2 and target_id == "nico":
		state = MissionState.COMPLETED
		completed_count += 1
		mission_finished.emit("Neighborhood favor completed. You earned $25 and a little local respect.")
		_emit_status()

func _emit_status() -> void:
	var objective := "Find Nico Bellini to begin your first neighborhood favor."
	if state == MissionState.ACTIVE:
		objective = OBJECTIVES[objective_index]
	elif state == MissionState.COMPLETED:
		objective = "Completed: A Favor for the Neighborhood. Explore the district."
	mission_changed.emit(MISSION_TITLE, objective)
