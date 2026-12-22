extends Node
class_name CommunityCalendarManager

signal event_announced(title: String, location: String, description: String)
signal calendar_changed(summary: String)

const EVENT_INTERVAL := 150.0
const EVENTS := [
	{"id":"bell_square_market_morning","title":"Market Morning","location":"Bell Square","time":"Morning","description":"Growers arrange seasonal produce while neighbors exchange local news.","ambient":"Market Morning is underway in Bell Square. Local growers have arranged their seasonal produce."},
	{"id":"reading_room_open_table","title":"Reading-Room Open Table","location":"Bell Street Reading Room","time":"Late morning","description":"Residents compare notes, browse the public catalogue and share neighborhood history.","ambient":"The reading room is hosting an open table for local history and neighborhood notes."},
	{"id":"northline_growers_meet","title":"Growers' Exchange","location":"Northline Market","time":"Midday","description":"Farmers and shopkeepers compare harvest notes and update the community board.","ambient":"Northline growers are comparing harvest notes at the market exchange."},
	{"id":"westfield_post_hour","title":"Westfield Correspondence Hour","location":"Westfield Post Office","time":"Early afternoon","description":"Residents collect letters and add local-history notes to the public Chronicle.","ambient":"Westfield's post office has opened its community correspondence table."},
	{"id":"willow_lake_walk","title":"Willow Lake Nature Walk","location":"Willow Lake","time":"Afternoon","description":"A small guided walk follows the lakeside markers and birdwatching shelter.","ambient":"A guided nature walk is following the Willow Lake shoreline markers."},
	{"id":"northline_visitor_talk","title":"Country Visitor Talk","location":"Northline Visitor Centre","time":"Late afternoon","description":"Visitors share route notes and local recommendations around the regional map.","ambient":"The Northline Visitor Centre is hosting a short country-route information talk."},
	{"id":"bell_square_evening_news","title":"Evening News Exchange","location":"Bell Square Clock","time":"Early evening","description":"Neighbors pause by the clock to exchange the day's news and notices.","ambient":"Neighbors have gathered near the Bell Square clock for the evening news exchange."},
	{"id":"pine_hollow_campfire_stories","title":"Pine Hollow Story Circle","location":"Pine Hollow Campground","time":"Evening","description":"Campers trade travel stories and update the shared route board.","ambient":"Pine Hollow campers are sharing travel stories beside the campground shelter."}
]

var elapsed := 0.0
var event_index := -1
var events_completed := 0
var current_event: Dictionary = {}

func _ready() -> void:
	set_process(true)

func _process(delta: float) -> void:
	advance_time(delta)

func advance_time(delta: float) -> void:
	if delta <= 0.0:
		return
	elapsed += delta
	while elapsed >= EVENT_INTERVAL:
		elapsed -= EVENT_INTERVAL
		_announce_next_event()

func _announce_next_event() -> void:
	event_index = (event_index + 1) % EVENTS.size()
	current_event = EVENTS[event_index].duplicate(true)
	events_completed += 1
	event_announced.emit(
		String(current_event["title"]),
		String(current_event["location"]),
		String(current_event["description"])
	)
	calendar_changed.emit(get_journal_summary())

func get_current_event() -> Dictionary:
	return current_event.duplicate(true)

func get_next_event() -> Dictionary:
	var next_index := (event_index + 1) % EVENTS.size()
	return EVENTS[next_index].duplicate(true)

func get_journal_summary() -> String:
	var next_event := get_next_event()
	var lines: Array[String] = []
	lines.append("COMMUNITY CALENDAR")
	if current_event.is_empty():
		lines.append("The town's daily gatherings are being prepared.")
	else:
		lines.append("Latest: %s — %s." % [current_event["title"], current_event["location"]])
	lines.append("Next: %s — %s (%s)." % [next_event["title"], next_event["location"], next_event["time"]])
	lines.append("Gatherings announced this session: %d." % events_completed)
	return "\n".join(lines)
