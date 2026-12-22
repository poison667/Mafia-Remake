extends Node
signal phase_changed(phase_name: String)
signal resident_arrived(character_id: String, location_name: String)
const CYCLE_LENGTH := 320.0
const PHASE_LENGTH := 80.0
const UPDATE_INTERVAL := 0.5
const MOVE_SPEED := 2.4
var elapsed := 0.0
var update_elapsed := 0.0
var residents: Array = []
var current_phase := -1
var public_arrivals: Dictionary = {}
var calendar_event: Dictionary = {}
func _ready() -> void:
 add_to_group("resident_schedules")
func setup(schedule_entries: Array) -> void:
 residents = schedule_entries.duplicate()
 elapsed = 0.0
 update_elapsed = UPDATE_INTERVAL
 _update_schedule(true)
func set_calendar_event(event_data: Dictionary) -> void:
 calendar_event = event_data.duplicate(true)
func clear_calendar_event(event_id: String = "") -> void:
 if not event_id.is_empty() and String(calendar_event.get("id", "")) != event_id: return
 calendar_event.clear()
func _process(delta: float) -> void:
 elapsed = fposmod(elapsed + delta, CYCLE_LENGTH)
 update_elapsed += delta
 if update_elapsed < UPDATE_INTERVAL: return
 var step := minf(update_elapsed, 1.0)
 update_elapsed = 0.0
 _update_schedule(false)
 _move_residents(step)
func _update_schedule(force: bool) -> void:
 var phase := int(floor(elapsed / PHASE_LENGTH))
 if not force and phase == current_phase: return
 current_phase = phase
 var names := ["At home", "Gathering in the garden", "Around the residential lane", "At a community place"]
 phase_changed.emit(names[phase])
func _move_residents(delta: float) -> void:
 var destination_key := "home"
 if current_phase == 1: destination_key = "garden"
 elif current_phase == 2: destination_key = "lane"
 elif current_phase == 3: destination_key = "public"
 for index in range(residents.size()):
  var entry: Variant = residents[index]
  if not entry is Dictionary: continue
  var actor: Node3D = entry.get("actor")
  if actor == null or not is_instance_valid(actor): continue
  var destination: Vector3 = entry.get(destination_key, entry.get("lane", actor.global_position))
  var arrival_location := String(entry.get("public_name", "Community gathering point"))
  var attending_calendar := false
  if current_phase == 3 and not calendar_event.is_empty() and entry.has("public"):
   var event_position: Vector3 = calendar_event.get("position", Vector3.ZERO)
   var event_radius := float(calendar_event.get("radius", 0.0))
   var resident_public_point: Vector3 = entry.get("public", destination)
   if Vector2(resident_public_point.x, resident_public_point.z).distance_to(Vector2(event_position.x, event_position.z)) <= event_radius:
    var angle := float(index) * 2.399963
    destination = event_position + Vector3(cos(angle) * 2.1, 0.0, sin(angle) * 2.1)
    arrival_location = String(calendar_event.get("location", arrival_location))
    attending_calendar = true
  actor.global_position = actor.global_position.move_toward(destination, MOVE_SPEED * delta)
  if current_phase == 3 and entry.has("public") and actor.global_position.distance_to(destination) <= 0.28:
   var character_id := String(actor.get("character_id"))
   var arrival_key := character_id + "_" + arrival_location
   if attending_calendar:
    arrival_key += "_" + String(calendar_event.get("id", "")) + "_" + str(calendar_event.get("cycle", 0))
   if not public_arrivals.has(arrival_key):
    public_arrivals[arrival_key] = true
    resident_arrived.emit(character_id, arrival_location)
