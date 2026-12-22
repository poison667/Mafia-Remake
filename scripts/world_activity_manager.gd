extends Node

signal activity_changed(message: String)

const EVENT_INTERVAL := 48.0

var elapsed := 0.0
var event_elapsed := 0.0
var current_phase := "At home"
var event_index := 0
var phase_event_index := -1
var story_events: Array[String] = []
var story_event_index := 0
var priority_events: Array[String] = []

const PHASE_OPENERS := {
	"At home": [
		"The residents are getting their day started.",
		"Quiet sounds drift from the homes along the lane.",
		"A few neighbors are tending to small jobs at home."
	],
	"Gathering in the garden": [
		"The community garden has become the neighborhood meeting point.",
		"Neighbors are catching up beside the garden beds.",
		"Someone has brought fresh coffee to the garden bench."
	],
	"Around the residential lane": [
		"The residential lane is lively with people heading home.",
		"Neighbors exchange greetings along the lane.",
		"The caretaker is checking that the shared spaces are tidy."
	]
}

const AMBIENT_EVENTS := [
	"Arthur and June compare notes while Helen checks the seedlings.",
	"Walter shares a weather update with the neighbors near the garden.",
	"June reminds Arthur about the next residents meeting.",
	"Helen pauses to show Walter how the new seedlings are growing.",
	"A passerby stops at the grocery window to read the handwritten specials.",
	"The bookshop display has been rearranged for the evening foot traffic.",
	"The tailor has placed a freshly finished coat in the front window.",
	"Two neighbors pause beside the clock and catch up on local news."
]

func _ready() -> void:
	set_process(true)

func _process(delta: float) -> void:
	elapsed += delta
	event_elapsed += delta
	if event_elapsed < EVENT_INTERVAL:
		return
	event_elapsed = 0.0
	_emit_next_event()

func set_phase(phase_name: String) -> void:
	if phase_name == current_phase and phase_event_index >= 0:
		return
	current_phase = phase_name
	var openers: Array = PHASE_OPENERS.get(current_phase, PHASE_OPENERS["At home"])
	phase_event_index = (phase_event_index + 1) % openers.size()
	activity_changed.emit(str(openers[phase_event_index]))

func set_story_events(effects: Array[Dictionary]) -> void:
	story_events.clear()
	for effect in effects:
		var message := String(effect.get("ambient", ""))
		if not message.is_empty() and not story_events.has(message):
			story_events.append(message)
	story_event_index = 0

func queue_priority_event(message: String) -> void:
	if not message.is_empty() and not priority_events.has(message):
		priority_events.append(message)

func _emit_next_event() -> void:
	var message: String
	if not priority_events.is_empty():
		message = priority_events.pop_front()
	elif not story_events.is_empty() and (event_index + 1) % 3 == 0:
		message = story_events[story_event_index % story_events.size()]
		story_event_index += 1
	else:
		message = str(AMBIENT_EVENTS[event_index % AMBIENT_EVENTS.size()])
	event_index += 1
	activity_changed.emit(message)
