extends Node
class_name CommunityCalendarManager
signal event_announced(title: String, location: String, description: String)
signal calendar_changed(summary: String)
signal event_started(event_data: Dictionary)
signal event_ended(event_id: String)
const EVENT_INTERVAL := 150.0
const EVENT_DURATION := 75.0
const EVENTS := [
 {"id":"bell_square_market_morning","title":"Market Morning","location":"Bell Square","time":"Morning","description":"Growers arrange seasonal produce while neighbors exchange local news.","ambient":"Market Morning is underway in Bell Square. Local growers have arranged their seasonal produce.","position":Vector3(48,0,-22),"radius":58.0},
 {"id":"reading_room_open_table","title":"Reading-Room Open Table","location":"Bell Street Reading Room","time":"Late morning","description":"Residents compare notes, browse the public catalogue and share neighborhood history.","ambient":"The reading room is hosting an open table for local history and neighborhood notes.","position":Vector3(50,0,-39),"radius":58.0},
 {"id":"northline_growers_meet","title":"Growers' Exchange","location":"Northline Market","time":"Midday","description":"Farmers and shopkeepers compare harvest notes and update the community board.","ambient":"Northline growers are comparing harvest notes at the market exchange.","position":Vector3(82,0,-22),"radius":62.0},
 {"id":"westfield_post_hour","title":"Westfield Correspondence Hour","location":"Westfield Post Office","time":"Early afternoon","description":"Residents collect letters and add local-history notes to the public Chronicle.","ambient":"Westfield's post office has opened its community correspondence table.","position":Vector3(38,0,-39),"radius":58.0},
 {"id":"willow_lake_walk","title":"Willow Lake Nature Walk","location":"Willow Lake","time":"Afternoon","description":"A small guided walk follows the lakeside markers and birdwatching shelter.","ambient":"A guided nature walk is following the Willow Lake shoreline markers.","position":Vector3(-111,0,134),"radius":66.0},
 {"id":"northline_visitor_talk","title":"Country Visitor Talk","location":"Northline Visitor Centre","time":"Late afternoon","description":"Visitors share route notes and local recommendations around the regional map.","ambient":"The Northline Visitor Centre is hosting a short country-route information talk.","position":Vector3(-18,0,132),"radius":68.0},
 {"id":"bell_square_evening_news","title":"Evening News Exchange","location":"Bell Square Clock","time":"Early evening","description":"Neighbors pause by the clock to exchange the day's news and notices.","ambient":"Neighbors have gathered near the Bell Square clock for the evening news exchange.","position":Vector3(48,0,-22),"radius":58.0},
 {"id":"pine_hollow_campfire_stories","title":"Pine Hollow Story Circle","location":"Pine Hollow Campground","time":"Evening","description":"Campers trade travel stories and update the shared route board.","ambient":"Pine Hollow campers are sharing travel stories beside the campground shelter.","position":Vector3(-58,0,-116),"radius":62.0}
]
var elapsed := 0.0
var active_remaining := 0.0
var event_index := -1
var events_completed := 0
var current_event: Dictionary = {}
var attendee_ids: Array[String] = []
func _ready() -> void:
 set_process(true)
func _process(delta: float) -> void:
 advance_time(delta)
func advance_time(delta: float) -> void:
 if delta <= 0.0: return
 var remaining := delta
 while remaining > 0.0001:
  var step := minf(remaining, EVENT_INTERVAL - elapsed)
  elapsed += step
  remaining -= step
  if active_remaining > 0.0:
   active_remaining -= step
   if active_remaining <= 0.0001: _finish_current_event()
  if elapsed >= EVENT_INTERVAL - 0.0001:
   elapsed = 0.0
   _announce_next_event()
func _announce_next_event() -> void:
 event_index = (event_index + 1) % EVENTS.size()
 current_event = EVENTS[event_index].duplicate(true)
 current_event["cycle"] = events_completed + 1
 events_completed += 1
 active_remaining = EVENT_DURATION
 attendee_ids.clear()
 event_announced.emit(String(current_event["title"]), String(current_event["location"]), String(current_event["description"]))
 event_started.emit(current_event.duplicate(true))
 calendar_changed.emit(get_journal_summary())
func _finish_current_event() -> void:
 if current_event.is_empty(): return
 var finished_id := String(current_event.get("id", ""))
 current_event.clear()
 active_remaining = 0.0
 attendee_ids.clear()
 event_ended.emit(finished_id)
 calendar_changed.emit(get_journal_summary())
func register_attendee(character_id: String, location_name: String) -> bool:
 if current_event.is_empty() or location_name != String(current_event.get("location", "")): return false
 if character_id.is_empty() or attendee_ids.has(character_id): return false
 attendee_ids.append(character_id)
 calendar_changed.emit(get_journal_summary())
 return true
func get_current_event() -> Dictionary:
 return current_event.duplicate(true)
func get_next_event() -> Dictionary:
 return EVENTS[(event_index + 1) % EVENTS.size()].duplicate(true)
func get_journal_summary() -> String:
 var next_event := get_next_event()
 var lines: Array[String] = ["COMMUNITY CALENDAR"]
 if current_event.is_empty():
  lines.append("No gathering is active. The next event is being prepared.")
 else:
  lines.append("NOW: %s — %s." % [current_event["title"], current_event["location"]])
  lines.append("Time remaining: %d seconds." % ceili(active_remaining))
  lines.append("Residents attending: %d." % attendee_ids.size())
  lines.append(String(current_event["description"]))
 lines.append("Next: %s — %s (%s)." % [next_event["title"], next_event["location"], next_event["time"]])
 lines.append("Gatherings announced this session: %d." % events_completed)
 return "\n".join(lines)
