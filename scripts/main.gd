extends Node3D

const PLAYER_SCENE := preload("res://scenes/player.tscn")
const NPC_SCRIPT := preload("res://scripts/npc.gd")
const PEDESTRIAN_SCRIPT := preload("res://scripts/pedestrian.gd")
const NOTICEBOARD_SCRIPT := preload("res://scripts/noticeboard.gd")
const MISSION_MANAGER_SCRIPT := preload("res://scripts/mission_manager.gd")
const VEHICLE_SCRIPT := preload("res://scripts/vehicle.gd")
const INTERIOR_PORTAL_SCRIPT := preload("res://scripts/interior_portal.gd")
const SAVE_MANAGER_SCRIPT := preload("res://scripts/save_manager.gd")
const AMBIENCE_SCRIPT := preload("res://scripts/ambience_controller.gd")
const WORLD_INTERACTABLE_SCRIPT := preload("res://scripts/world_interactable.gd")
const SHOP_MANAGER_SCRIPT := preload("res://scripts/shop_manager.gd")
const SHOP_COUNTER_SCRIPT := preload("res://scripts/shop_counter.gd")
const SHOPKEEPER_SCRIPT := preload("res://scripts/shopkeeper.gd")
const ERRAND_MANAGER_SCRIPT := preload("res://scripts/errand_manager.gd")
const RESIDENT_SCHEDULE_SCRIPT := preload("res://scripts/resident_schedule.gd")
const SOCIAL_MANAGER_SCRIPT := preload("res://scripts/social_manager.gd")
const WORLD_ACTIVITY_SCRIPT := preload("res://scripts/world_activity_manager.gd")
const TOWN_BUS_SCRIPT := preload("res://scripts/town_bus.gd")
const TRAFFIC_SCRIPT := preload("res://scripts/traffic_manager.gd")
const TRAFFIC_SIGNAL_SCRIPT := preload("res://scripts/traffic_signal.gd")
const PARKED_VEHICLE_SCRIPT := preload("res://scripts/parked_vehicle.gd")
const PASSENGER_TRAIN_SCRIPT := preload("res://scripts/passenger_train.gd")
const FREIGHT_MANAGER_SCRIPT := preload("res://scripts/freight_manager.gd")
const RETAIL_LOGISTICS_SCRIPT := preload("res://scripts/retail_logistics_manager.gd")
const RETAIL_VAN_SCRIPT := preload("res://scripts/retail_delivery_van.gd")
const NAVIGATION_SCRIPT := preload("res://scripts/navigation_manager.gd")
const WORLD_MAP_SCRIPT := preload("res://scripts/world_map_view.gd")
const CHAPTER_MANAGER_SCRIPT := preload("res://scripts/chapter_manager.gd")
const COMMUNITY_PROFILE_SCRIPT := preload("res://scripts/community_profile_manager.gd")
const STORY_CONSEQUENCE_SCRIPT := preload("res://scripts/story_consequence_manager.gd")

var dialogue_label: Label
var dialogue_panel: PanelContainer
var objective_label: Label
var journal_panel: PanelContainer
var mission_manager: Node
var save_manager: Node
var freight_manager: Node
var retail_logistics_manager: Node
var retail_logistics_label: Label
var shop_manager: Node
var errand_manager: Node
var player: CharacterBody3D
var wallet_label: Label
var inventory_panel: PanelContainer
var inventory_label: Label
var schedule_label: Label
var social_manager: Node
var social_panel: PanelContainer
var social_label: Label
var activity_manager: Node
var community_calendar_manager: Node
var activity_label: Label
var transit_label: Label
var traffic_label: Label
var signal_label: Label
var railway_label: Label
var traffic_signal_controller: Node
var storefront_status_labels: Array[Label3D] = []
var hud_layer: CanvasLayer
var hud_detail_labels: Array[Control] = []
var hud_details_visible := false
var interaction_prompt_label: Label
var stamina_label: Label
var world_clock_label: Label
var location_label: Label
var vehicle_status_label: Label
var pause_panel: PanelContainer
var world_minutes := 480.0
var day_night_controller: Node
var clock_accumulator := 0.0
var game_paused := false
var navigation_manager: Node
var active_vehicle: Node
var map_panel: PanelContainer
var map_view: Control
var map_location_label: Label
var map_destination_label: Label
var navigation_status_label: Label
var waypoint_marker: Node3D
var map_open := false
var chapter_manager: Node
var community_profile_manager: Node
var story_consequence_manager: Node
var pedestrian_life_manager: Node
var story_choice_panel: PanelContainer
var story_interactable_registry: Dictionary = {}
var chapter_status_label: Label
var map_refresh_timer := 0.0
var autosave_elapsed := 0.0
const AUTOSAVE_INTERVAL := 240.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_city()
	_build_street_details()
	_build_bell_street_finish()
	_build_district_expansion()
	_build_bell_street_streetscape()
	_build_bell_street_foreground_finish()
	_build_bell_street_shop_identity_pass()
	_build_bell_street_door_leaf_pass()
	_build_bell_street_display_finish_pass()
	_build_bell_street_shop_approach_pass()
	_build_bell_street_public_realm_pass()
	_build_bell_street_civic_street_composition()
	_build_ambience()
	_build_hud()
	_build_pause_menu()
	mission_manager = MISSION_MANAGER_SCRIPT.new()
	mission_manager.mission_changed.connect(_on_mission_changed)
	mission_manager.mission_finished.connect(_on_mission_finished)
	mission_manager.cash_changed.connect(_on_cash_changed)
	mission_manager.progression_event.connect(_on_progression_event)
	add_child(mission_manager)
	shop_manager = SHOP_MANAGER_SCRIPT.new()
	shop_manager.setup(mission_manager)
	shop_manager.inventory_changed.connect(_on_inventory_changed)
	add_child(shop_manager)
	errand_manager = ERRAND_MANAGER_SCRIPT.new()
	errand_manager.setup(mission_manager)
	errand_manager.errand_message.connect(_queue_errand_message)
	errand_manager.progression_event.connect(_on_progression_event)
	add_child(errand_manager)
	social_manager = SOCIAL_MANAGER_SCRIPT.new()
	social_manager.social_message.connect(_queue_errand_message)
	social_manager.relationships_changed.connect(_on_relationships_changed)
	social_manager.progression_event.connect(_on_progression_event)
	add_child(social_manager)
	freight_manager = FREIGHT_MANAGER_SCRIPT.new()
	freight_manager.freight_message.connect(_queue_errand_message)
	freight_manager.progression_event.connect(_on_progression_event)
	freight_manager.setup(mission_manager)
	add_child(freight_manager)
	retail_logistics_manager = RETAIL_LOGISTICS_SCRIPT.new()
	retail_logistics_manager.logistics_changed.connect(_on_retail_logistics_changed)
	retail_logistics_manager.progression_event.connect(_on_progression_event)
	retail_logistics_manager.setup(mission_manager)
	add_child(retail_logistics_manager)
	shop_manager.set("retail_logistics_manager", retail_logistics_manager)
	activity_manager = WORLD_ACTIVITY_SCRIPT.new()
	activity_manager.activity_changed.connect(_on_world_activity_changed)
	add_child(activity_manager)
	community_calendar_manager = preload("res://scripts/community_calendar_manager.gd").new()
	community_calendar_manager.event_announced.connect(_on_community_event_announced)
	community_calendar_manager.event_started.connect(_on_community_event_started)
	community_calendar_manager.event_ended.connect(_on_community_event_ended)
	add_child(community_calendar_manager)
	save_manager = SAVE_MANAGER_SCRIPT.new()
	save_manager.save_message.connect(_show_dialogue)
	add_child(save_manager)
	navigation_manager = NAVIGATION_SCRIPT.new()
	navigation_manager.location_changed.connect(_on_location_changed)
	navigation_manager.navigation_changed.connect(_on_navigation_changed)
	navigation_manager.waypoint_changed.connect(_on_waypoint_changed)
	add_child(navigation_manager)
	_build_navigation_ui()
	chapter_manager = CHAPTER_MANAGER_SCRIPT.new()
	chapter_manager.chapter_changed.connect(_on_chapter_changed)
	chapter_manager.chapter_message.connect(_on_chapter_message)
	chapter_manager.progression_event.connect(_on_progression_event)
	chapter_manager.setup(mission_manager)
	add_child(chapter_manager)
	story_consequence_manager = STORY_CONSEQUENCE_SCRIPT.new()
	story_consequence_manager.decisions_changed.connect(_on_story_decisions_changed)
	add_child(story_consequence_manager)
	community_profile_manager = COMMUNITY_PROFILE_SCRIPT.new()
	community_profile_manager.profile_changed.connect(_on_profile_changed)
	community_profile_manager.rank_advanced.connect(_on_profile_rank_advanced)
	add_child(community_profile_manager)
	player = PLAYER_SCENE.instantiate()
	player.position = Vector3(0, 1.2, 8)
	player.dialogue_started.connect(_show_dialogue)
	player.interaction_prompt_changed.connect(_on_interaction_prompt_changed)
	player.stamina_changed.connect(_on_stamina_changed)
	navigation_manager.update_player_position(player.global_position, 1.0)
	player.journal_toggle_requested.connect(_toggle_journal)
	add_child(player)
	_build_npcs()
	_build_pedestrians()
	pedestrian_life_manager = preload("res://scripts/pedestrian_life_manager.gd").new()
	pedestrian_life_manager.encounter_reported.connect(_on_pedestrian_encounter_reported)
	add_child(pedestrian_life_manager)
	_build_noticeboard()
	_build_vehicle(player)
	_build_interior(player)
	_build_shop_interiors(player)
	_build_residential_district(player)
	_build_public_square(player)
	_build_bell_street_civic_square_fountain_pass()
	_build_bell_square_fountain_surround_pass()
	_build_bell_square_community_civic_furniture_pass()
	_build_bell_square_streetscape_finish_pass()
	_build_bell_square_reading_room_side_elevation_pass()
	_build_bell_square_reading_room_frontage_pass()
	_build_bell_square_reading_room_ground_floor_finish_pass()
	_build_bell_square_reading_room_upper_facade_pass()
	_build_bell_square_reading_room_roof_continuity_pass()
	_build_bell_square_reading_room_material_readability_pass()
	_build_bell_square_reading_room_entrance_detail_pass()
	_build_bell_square_reading_room_side_elevation_finish_pass()
	_build_bell_square_reading_room_rear_elevation_pass()
	_build_bell_square_reading_room_rear_service_court_pass()
	_build_bell_square_reading_room_corner_integration_pass()
	_build_bell_square_reading_room_forecourt_integration_pass()
	_build_bell_square_public_realm_finish_pass()
	_build_bell_square_corner_transition_pass()
	_build_bell_square_side_frontage_pass()
	_build_bell_square_building_street_transition_pass()
	_build_bell_square_facade_base_material_transition_pass()
	_build_bell_street_archive_story()
	_build_town_cafe(player)
	_build_town_services(player)
	_build_market_district()
	_build_public_transport()
	_build_traffic_controls()
	_build_traffic()
	_build_parking_and_roadside_details()
	_build_service_station(player)
	_build_outskirts(player)
	_build_farmland(player)
	_build_riverside_country(player)
	_build_lakeside_settlement(player)
	_build_willow_lake_recreation(player)
	_build_woodland_trail(player)
	_build_mountain_lodge(player)
	_build_ridgeview_wildlife_reserve(player)
	_build_pine_hollow_campground(player)
	_build_countryside_road_network(player)
	_build_westfield_homesteads(player)
	_build_westfield_community(player)
	_build_northline_rural_link()
	_build_northline_town_expansion(player)
	_build_northline_residential_quarter(player)
	_build_northline_commercial_industrial_district(player)
	_build_northline_retail_logistics()
	_build_railway(player)
	_build_countryside_railway(player)
	_build_goods_depot(player)
	_build_delivery_network(player)
	_build_countryside_visitor_centre(player)
	_build_residential_residents()
	_build_bell_street_interior_detail_pass()
	_build_errand_pickup()
	_on_cash_changed(mission_manager.cash_balance)
	_on_inventory_changed(shop_manager.get_inventory_summary())
	_on_relationships_changed()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F1:
		_toggle_hud_details()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if map_open:
			_toggle_world_map()
			get_viewport().set_input_as_handled()
			return
		_toggle_pause()
		get_viewport().set_input_as_handled()
		return
	if game_paused:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		_toggle_world_map()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("save_game"):
		save_manager.save_game(player, mission_manager, shop_manager, errand_manager, social_manager, freight_manager, retail_logistics_manager, navigation_manager, chapter_manager, true, community_profile_manager, story_consequence_manager)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("load_game"):
		save_manager.load_game(player, mission_manager, shop_manager, errand_manager, social_manager, freight_manager, retail_logistics_manager, navigation_manager, chapter_manager, community_profile_manager, story_consequence_manager)
		_refresh_story_world_state()
		_refresh_journal()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("inventory"):
		_toggle_inventory()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		_toggle_social_panel()
		get_viewport().set_input_as_handled()

func _build_city() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(360, 360)
	ground.mesh = plane
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.16, 0.18, 0.19)
	ground.material_override = material
	var floor_body := StaticBody3D.new()
	floor_body.add_child(ground)
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(360, 0.4, 360)
	floor_collision.shape = floor_shape
	floor_collision.position.y = -0.2
	floor_body.add_child(floor_collision)
	add_child(floor_body)
	var sun := DirectionalLight3D.new()
	sun.name = "WorldSun"
	sun.add_to_group("world_sun")
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.1
	add_child(sun)
	for i in range(7):
		_add_building(Vector3(-18 + i * 6, 0, -16), Vector3(5, 9 + (i % 3) * 2, 8))
		_add_building(Vector3(-18 + i * 6, 0, 18), Vector3(5, 8 + (i % 2) * 3, 8))
	for i in range(5):
		_add_building(Vector3(-28, 0, -12 + i * 6), Vector3(8, 10, 5))
		_add_building(Vector3(28, 0, -12 + i * 6), Vector3(8, 11, 5))


func _add_bell_street_identity_pass(body: Node3D, at: Vector3, dimensions: Vector3, front_z: float, stone: Material, glass: Material, wood: Material) -> void:
	# M072: give each central block a recognisable civic/commercial facade identity.
	var width := dimensions.x
	var height := dimensions.y
	var depth := dimensions.z
	var variant := posmod(int(abs(at.x * 5.0 + at.z * 3.0)), 5)
	var brass := _facade_material(Color(0.66, 0.50, 0.28))
	var dark_metal := _facade_material(Color(0.12, 0.14, 0.15))
	var warm_brick := _facade_material(Color(0.34, 0.22, 0.17))
	var pale_stone := _facade_material(Color(0.64, 0.57, 0.46))
	# 1. Continuous floor-level masonry bands break up uninterrupted wall planes.
	for band_y in [-height * 0.5 + 2.30, height * 0.5 - 1.35]:
		_add_facade_box(body, Vector3(width + 0.20, 0.10, 0.16), Vector3(0, band_y, front_z - 0.12), brass if band_y > 0.0 else pale_stone)
	# 2. Window lintels, central mullions and lower transom rails create readable sash windows.
	var columns := clampi(int(floor(width / 2.0)), 2, 4)
	var floors := clampi(int(floor((height - 1.0) / 2.65)), 1, 4)
	var spacing := width / float(columns + 1)
	for floor_index in range(floors):
		var window_y := -height * 0.5 + 2.55 + float(floor_index) * 2.65
		if window_y > height * 0.5 - 0.65:
			continue
		for column in range(columns):
			var window_x := -width * 0.5 + spacing * float(column + 1)
			if floor_index == 0 and absf(window_x) < 0.9:
				continue
			_add_facade_box(body, Vector3(1.02, 0.10, 0.17), Vector3(window_x, window_y + 0.78, front_z - 0.10), pale_stone)
			_add_facade_box(body, Vector3(0.055, 1.08, 0.075), Vector3(window_x, window_y, front_z - 0.16), brass)
			_add_facade_box(body, Vector3(0.84, 0.055, 0.075), Vector3(window_x, window_y - 0.18, front_z - 0.16), brass)
	# 3. Downpipes and 4. wall-mounted service boxes add believable vertical street detail.
	for side in [-1.0, 1.0]:
		var pipe_x: float = side * (width * 0.5 - 0.34)
		_add_facade_box(body, Vector3(0.075, height - 0.75, 0.075), Vector3(pipe_x, 0, front_z - 0.18), dark_metal)
		_add_facade_box(body, Vector3(0.28, 0.42, 0.12), Vector3(pipe_x - side * 0.20, -height * 0.5 + 0.65, front_z - 0.20), dark_metal)
	# 5. Five distinct upper-storey treatments make neighbouring silhouettes less interchangeable.
	if variant == 0:
		var bay_y := minf(height * 0.5 - 2.0, 1.0)
		_add_facade_box(body, Vector3(width * 0.42, 0.18, 0.62), Vector3(0, bay_y - 0.72, front_z - 0.38), stone)
		_add_facade_box(body, Vector3(width * 0.42, 0.16, 0.62), Vector3(0, bay_y + 0.70, front_z - 0.38), brass)
		for pane in [-1.0, 0.0, 1.0]:
			_add_facade_box(body, Vector3(0.055, 1.20, 0.07), Vector3(pane * width * 0.13, bay_y, front_z - 0.43), brass)
	elif variant == 1:
		for side in [-1.0, 1.0]:
			_add_facade_box(body, Vector3(0.42, height * 0.42, 0.22), Vector3(side * width * 0.27, 0, front_z - 0.20), warm_brick)
		var medallion := MeshInstance3D.new()
		var medallion_mesh := SphereMesh.new()
		medallion_mesh.radius = 0.25
		medallion_mesh.height = 0.12
		medallion.mesh = medallion_mesh
		medallion.position = Vector3(0, height * 0.5 - 1.0, front_z - 0.28)
		medallion.material_override = brass
		body.add_child(medallion)
	elif variant == 2:
		var balcony_y := minf(height * 0.5 - 1.55, 1.65)
		_add_facade_box(body, Vector3(width * 0.46, 0.13, 0.62), Vector3(0, balcony_y - 0.72, front_z - 0.36), stone)
		_add_facade_box(body, Vector3(width * 0.46, 0.10, 0.62), Vector3(0, balcony_y + 0.10, front_z - 0.36), dark_metal)
		for rail in range(5):
			var rail_x := -width * 0.20 + float(rail) * width * 0.10
			_add_facade_box(body, Vector3(0.045, 0.34, 0.055), Vector3(rail_x, balcony_y - 0.10, front_z - 0.36), dark_metal)
	elif variant == 3:
		_add_facade_box(body, Vector3(width * 0.58, 0.82, 0.20), Vector3(0, height * 0.5 - 1.15, front_z - 0.24), warm_brick)
		_add_facade_box(body, Vector3(width * 0.52, 0.10, 0.24), Vector3(0, height * 0.5 - 0.68, front_z - 0.28), brass)
	else:
		for side in [-1.0, 1.0]:
			_add_facade_box(body, Vector3(0.55, 1.85, 0.30), Vector3(side * width * 0.32, height * 0.5 - 1.65, front_z - 0.25), pale_stone)
		_add_facade_box(body, Vector3(width * 0.50, 0.18, 0.30), Vector3(0, height * 0.5 - 0.48, front_z - 0.26), brass)
	# 6. Selected buildings receive a projecting entrance hood and 7. paired bracket supports.
	if variant == 0 or variant == 3:
		_add_facade_box(body, Vector3(2.05, 0.16, 0.78), Vector3(0, -height * 0.5 + 2.18, front_z - 0.48), dark_metal)
		for side in [-1.0, 1.0]:
			_add_facade_box(body, Vector3(0.10, 0.50, 0.12), Vector3(side * 0.82, -height * 0.5 + 1.92, front_z - 0.45), brass)
	# 8. A contrasting parapet cap, 9. corner blocks and 10. a discreet side return complete the massing.
	_add_facade_box(body, Vector3(width + 0.28, 0.14, depth + 0.18), Vector3(0, height * 0.5 + 0.18, 0), pale_stone)
	for side in [-1.0, 1.0]:
		_add_facade_box(body, Vector3(0.34, 0.56, 0.20), Vector3(side * (width * 0.5 - 0.22), -height * 0.5 + 0.60, front_z - 0.20), brass)
	_add_facade_box(body, Vector3(0.10, 0.12, depth * 0.78), Vector3(width * 0.5 + 0.055, height * 0.5 - 1.85, 0), pale_stone)


func _build_bell_street_public_realm_pass() -> void:
	# M072: bring the default camera's foreground footway up to the facade-detail standard.
	var joint := Color(0.24, 0.24, 0.22)
	var edge := Color(0.53, 0.49, 0.41)
	var dark_iron := Color(0.12, 0.14, 0.15)
	var inset := Color(0.39, 0.36, 0.31)
	# 1. Broad transverse stone courses and 2. staggered joints cover the south footway.
	for row in range(8):
		var z := 8.0 + float(row) * 0.48
		_add_streetscape_box(Vector3(0, 0.061, z), Vector3(96.0, 0.018, 0.035), edge)
		for joint_index in range(16):
			var x := -45.0 + float(joint_index) * 6.0 + (1.5 if row % 2 == 0 else 0.0)
			_add_streetscape_box(Vector3(x, 0.063, z + 0.23), Vector3(0.025, 0.020, 0.43), joint)
	# 3. Paired darker entrance thresholds identify the pedestrian approaches to the three shops.
	for shop_x in [-18.0, 0.0, 18.0]:
		_add_streetscape_box(Vector3(shop_x, 0.071, 10.25), Vector3(4.2, 0.035, 0.72), dark_iron)
		for tile in range(7):
			_add_streetscape_box(Vector3(shop_x - 1.8 + float(tile) * 0.6, 0.092, 10.25), Vector3(0.035, 0.018, 0.62), inset)
	# 4. Small cast-iron bollards protect the two outer pedestrian corners.
	for x in [-46.0, -42.0, 42.0, 46.0]:
		var bollard := MeshInstance3D.new()
		var bollard_mesh := CylinderMesh.new()
		bollard_mesh.top_radius = 0.09
		bollard_mesh.bottom_radius = 0.13
		bollard_mesh.height = 0.72
		bollard_mesh.radial_segments = 8
		bollard.mesh = bollard_mesh
		bollard.position = Vector3(x, 0.38, 10.2)
		bollard.material_override = _facade_material(dark_iron)
		add_child(bollard)
		_add_streetscape_box(Vector3(x, 0.72, 10.2), Vector3(0.19, 0.07, 0.19), inset)
	# 5. Narrow stone edging frames the sidewalk without narrowing its clear walking lane.
	for x_edge in [-49.0, 49.0]:
		_add_streetscape_box(Vector3(x_edge, 0.07, 9.55), Vector3(0.16, 0.04, 3.5), edge)
	# 6. Two flush service covers and 7. paired iron inset rings add utility detail.
	for cover_x in [-11.0, 11.0]:
		var cover := MeshInstance3D.new()
		var cover_mesh := CylinderMesh.new()
		cover_mesh.top_radius = 0.27
		cover_mesh.bottom_radius = 0.27
		cover_mesh.height = 0.025
		cover_mesh.radial_segments = 16
		cover.mesh = cover_mesh
		cover.position = Vector3(cover_x, 0.068, 9.1)
		cover.material_override = _facade_material(dark_iron)
		add_child(cover)
		var ring := MeshInstance3D.new()
		var ring_mesh := TorusMesh.new()
		ring_mesh.inner_radius = 0.27
		ring_mesh.outer_radius = 0.31
		ring.mesh = ring_mesh
		ring.position = Vector3(cover_x, 0.084, 9.1)
		ring.material_override = _facade_material(inset)
		add_child(ring)
	# 8. A compact newspaper kiosk, 9. a public notice case and 10. a low planter pair enliven the curb.
	_add_newspaper_box(Vector3(-33.0, 0.0, 10.8))
	_add_period_bin(Vector3(33.0, 0.0, 10.8))
	_add_period_planter(Vector3(-38.0, 0.0, 11.1))
	_add_period_planter(Vector3(38.0, 0.0, 11.1))



func _build_bell_street_civic_street_composition() -> void:
	# M076: a compact period street-furniture pass. All props are visual-only;
	# the central pedestrian line and existing doorway approaches remain clear.
	var iron := Color(0.12, 0.14, 0.14)
	var brass := Color(0.63, 0.48, 0.27)
	var stone := Color(0.48, 0.43, 0.35)
	var enamel_red := Color(0.48, 0.13, 0.10)
	var dark_glass := Color(0.12, 0.19, 0.21)
	# 1–2. Paired stone tree pits and 3–4. compact street trees frame the block.
	for side in [-1.0, 1.0]:
		var side_value: float = float(side)
		var tree_x: float = side_value * 46.0
		_add_streetscape_box(Vector3(tree_x, 0.15, 13.2), Vector3(1.85, 0.30, 1.85), stone)
		_add_streetscape_box(Vector3(tree_x, 0.32, 13.2), Vector3(1.52, 0.08, 1.52), Color(0.20, 0.17, 0.13))
		var trunk := MeshInstance3D.new()
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.13
		trunk_mesh.bottom_radius = 0.19
		trunk_mesh.height = 2.45
		trunk.mesh = trunk_mesh
		trunk.position = Vector3(tree_x, 1.55, 13.2)
		trunk.material_override = _facade_material(Color(0.25, 0.17, 0.11))
		add_child(trunk)
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 0.95
		crown_mesh.height = 1.75
		crown.mesh = crown_mesh
		crown.position = Vector3(tree_x, 3.05, 13.2)
		crown.material_override = _facade_material(Color(0.20, 0.29, 0.19))
		add_child(crown)
	# 5. Traditional red pillar post box with a readable enamel face and posting slot.
	_add_streetscape_box(Vector3(-34.0, 1.12, 13.0), Vector3(0.72, 1.82, 0.66), enamel_red)
	_add_streetscape_box(Vector3(-34.0, 2.08, 13.0), Vector3(0.82, 0.16, 0.74), enamel_red)
	_add_streetscape_box(Vector3(-34.0, 1.55, 12.65), Vector3(0.42, 0.055, 0.035), iron)
	var post_label := Label3D.new()
	post_label.text = "POST"
	post_label.position = Vector3(-34.0, 1.78, 12.62)
	post_label.font_size = 14
	post_label.modulate = Color(0.96, 0.87, 0.69)
	post_label.rotation.y = PI
	add_child(post_label)
	# 6. Timber-and-iron telephone kiosk with transparent side panels.
	_add_streetscape_box(Vector3(34.0, 2.18, 13.0), Vector3(1.35, 0.16, 1.25), enamel_red)
	for x_side in [-0.59, 0.59]:
		for z_side in [-0.52, 0.52]:
			_add_streetscape_box(Vector3(34.0 + x_side, 1.12, 13.0 + z_side), Vector3(0.075, 2.05, 0.075), enamel_red)
	_add_streetscape_box(Vector3(34.0, 0.18, 13.0), Vector3(1.28, 0.16, 1.18), iron)
	_add_streetscape_glass_box(Vector3(34.0, 1.12, 12.43), Vector3(1.08, 1.82, 0.035))
	_add_streetscape_glass_box(Vector3(33.36, 1.12, 13.0), Vector3(0.035, 1.82, 0.98))
	_add_streetscape_box(Vector3(34.0, 1.35, 12.37), Vector3(0.42, 0.65, 0.12), dark_glass)
	# 7. Public clock on a cast-iron post, with a brass bezel and pale dial.
	_add_streetscape_box(Vector3(25.0, 1.75, 13.0), Vector3(0.16, 3.5, 0.16), iron)
	var clock := MeshInstance3D.new()
	var clock_mesh := CylinderMesh.new()
	clock_mesh.top_radius = 0.62
	clock_mesh.bottom_radius = 0.62
	clock_mesh.height = 0.22
	clock_mesh.radial_segments = 24
	clock.mesh = clock_mesh
	clock.position = Vector3(25.0, 3.72, 12.88)
	clock.rotation_degrees.x = 90
	clock.material_override = _facade_material(brass)
	add_child(clock)
	var dial := MeshInstance3D.new()
	var dial_mesh := CylinderMesh.new()
	dial_mesh.top_radius = 0.51
	dial_mesh.bottom_radius = 0.51
	dial_mesh.height = 0.035
	dial_mesh.radial_segments = 24
	dial.mesh = dial_mesh
	dial.position = Vector3(25.0, 3.72, 12.73)
	dial.rotation_degrees.x = 90
	dial.material_override = _facade_material(Color(0.83, 0.78, 0.65))
	add_child(dial)
	# 8. A compact fire hydrant adds a recognizable period streetscape landmark.
	var hydrant := MeshInstance3D.new()
	var hydrant_mesh := CylinderMesh.new()
	hydrant_mesh.top_radius = 0.17
	hydrant_mesh.bottom_radius = 0.23
	hydrant_mesh.height = 0.82
	hydrant.mesh = hydrant_mesh
	hydrant.position = Vector3(-25.0, 0.48, 13.0)
	hydrant.material_override = _facade_material(Color(0.55, 0.20, 0.13))
	add_child(hydrant)
	for side in [-1.0, 1.0]:
		_add_streetscape_box(Vector3(-25.0 + side * 0.22, 0.54, 13.0), Vector3(0.25, 0.17, 0.20), enamel_red)
	# 9. A freestanding civic notice case uses a timber surround and enamel header.
	_add_streetscape_box(Vector3(-15.0, 1.15, 13.2), Vector3(1.45, 1.95, 0.16), iron)
	_add_streetscape_box(Vector3(-15.0, 1.84, 13.09), Vector3(1.28, 0.42, 0.06), brass)
	_add_streetscape_box(Vector3(-15.0, 1.05, 13.09), Vector3(1.22, 1.08, 0.045), dark_glass)
	var notice_title := Label3D.new()
	notice_title.text = "TOWN NOTICES"
	notice_title.position = Vector3(-15.0, 1.83, 13.045)
	notice_title.font_size = 12
	notice_title.modulate = Color(0.14, 0.14, 0.12)
	notice_title.rotation.y = PI
	add_child(notice_title)
	# 10. Two short enamel direction plates finish the street corners without
	# introducing new collision or narrowing the existing walkable approach.
	for side in [-1.0, 1.0]:
		var side_value: float = float(side)
		var sign_x: float = side_value * 48.0
		_add_streetscape_box(Vector3(sign_x, 1.30, 13.0), Vector3(0.10, 2.6, 0.10), iron)
		_add_streetscape_box(Vector3(sign_x, 2.32, 13.0), Vector3(0.92, 0.34, 0.12), brass)
		var direction := Label3D.new()
		direction.text = "BELL ST" if side_value < 0.0 else "TOWN"
		direction.position = Vector3(sign_x, 2.32, 12.92)
		direction.font_size = 13
		direction.modulate = Color(0.16, 0.16, 0.14)
		direction.rotation.y = PI
		add_child(direction)


func _add_building(at: Vector3, dimensions: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = at + Vector3(0, dimensions.y * 0.5, 0)
	if is_equal_approx(at.z, -16.0):
		body.rotation.y = PI
	var variation := float(posmod(int(abs(at.x * 7.0 + at.z * 3.0)), 5)) / 4.0
	var wall_color := Color(0.29, 0.25, 0.22).lerp(Color(0.43, 0.35, 0.28), variation)
	if absf(at.x) <= 30.0 and absf(at.z) <= 20.0:
		# M075: a deterministic palette separates neighbouring central-city masonry blocks.
		var central_palette: Array[Color] = [
			Color(0.34, 0.25, 0.20),
			Color(0.42, 0.34, 0.27),
			Color(0.38, 0.32, 0.29),
			Color(0.48, 0.40, 0.31),
			Color(0.31, 0.30, 0.28)
		]
		var palette_index: int = posmod(int(abs(at.x * 5.0 + at.z * 3.0)), central_palette.size())
		wall_color = central_palette[palette_index].lerp(Color(0.46, 0.38, 0.30), variation * 0.28)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = wall_color
	mat.roughness = 0.94
	mesh.material_override = mat
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)

	# Reusable period-style street facade: stone base, framed windows, entry door, and cornice.
	if dimensions.x >= 4.5 and dimensions.y >= 5.0 and dimensions.z >= 4.5:
		var front_z := -dimensions.z * 0.5 - 0.075
		var stone := _facade_material(Color(0.55, 0.48, 0.38))
		var glass := _facade_material(Color(0.12, 0.19, 0.23))
		var wood := _facade_material(Color(0.16, 0.105, 0.07))
		_add_facade_box(body, Vector3(dimensions.x + 0.12, 0.42, 0.16), Vector3(0, -dimensions.y * 0.5 + 0.34, front_z), stone)
		_add_facade_box(body, Vector3(dimensions.x + 0.35, 0.24, 0.30), Vector3(0, dimensions.y * 0.5 - 0.18, front_z - 0.06), stone)
		_add_facade_box(body, Vector3(1.18, 2.12, 0.16), Vector3(0, -dimensions.y * 0.5 + 1.12, front_z - 0.10), wood)
		var knob := MeshInstance3D.new()
		var knob_mesh := SphereMesh.new()
		knob_mesh.radius = 0.055
		knob_mesh.height = 0.11
		knob.mesh = knob_mesh
		knob.position = Vector3(0.36, -dimensions.y * 0.5 + 1.08, front_z - 0.20)
		knob.material_override = _facade_material(Color(0.72, 0.56, 0.29))
		body.add_child(knob)
		var columns := clampi(int(floor(dimensions.x / 2.0)), 2, 5)
		var floors := clampi(int(floor((dimensions.y - 1.0) / 2.65)), 1, 4)
		var spacing := dimensions.x / float(columns + 1)
		for floor_index in range(floors):
			var window_y := -dimensions.y * 0.5 + 2.55 + float(floor_index) * 2.65
			if window_y > dimensions.y * 0.5 - 0.65:
				continue
			for column in range(columns):
				var window_x := -dimensions.x * 0.5 + spacing * float(column + 1)
				if floor_index == 0 and absf(window_x) < 0.9:
					continue
				_add_facade_box(body, Vector3(0.96, 1.42, 0.12), Vector3(window_x, window_y, front_z - 0.035), stone)
				_add_facade_box(body, Vector3(0.72, 1.16, 0.055), Vector3(window_x, window_y, front_z - 0.11), glass)
				_add_facade_box(body, Vector3(1.02, 0.10, 0.20), Vector3(window_x, window_y - 0.76, front_z - 0.08), stone)
		# Art-deco vertical piers and a stepped roofline give the block a consistent period profile.
		for edge in [-1.0, 1.0]:
			_add_facade_box(body, Vector3(0.22, dimensions.y - 0.55, 0.22), Vector3(edge * (dimensions.x * 0.5 - 0.18), 0, front_z - 0.07), stone)
		_add_facade_box(body, Vector3(dimensions.x + 0.42, 0.16, 0.38), Vector3(0, dimensions.y * 0.5 - 0.48, front_z - 0.10), stone)
		_add_facade_box(body, Vector3(dimensions.x + 0.25, 0.28, dimensions.z + 0.25), Vector3(0, dimensions.y * 0.5 + 0.10, 0), stone)
		_add_bell_street_architectural_detail(body, dimensions, front_z, stone, glass, wood)
		if absf(at.x) <= 30.0 and absf(at.z) <= 20.0:
			_add_bell_street_silhouette_pass(body, at, dimensions, front_z, stone, glass, wood)
			_add_bell_street_identity_pass(body, at, dimensions, front_z, stone, glass, wood)
			_add_bell_street_depth_pass(body, at, dimensions, front_z, stone, wood)
			_add_bell_street_facade_depth_pass(body, dimensions, front_z, wood)
			_add_bell_street_upper_window_pass(body, dimensions, front_z)
			_add_bell_street_corner_elevation_pass(body, dimensions)
			_add_bell_street_masonry_transition_pass(body, dimensions, front_z)
	add_child(body)


func _add_bell_street_depth_pass(body: Node3D, at: Vector3, dimensions: Vector3, front_z: float, stone: Material, wood: Material) -> void:
	# M074: add a second layer of period-correct roof equipment and active shopfront depth.
	var width: float = dimensions.x
	var height: float = dimensions.y
	var depth: float = dimensions.z
	var variant: int = posmod(int(abs(at.x * 7.0 + at.z * 11.0)), 5)
	var iron := _facade_material(Color(0.12, 0.14, 0.15))
	var brass := _facade_material(Color(0.66, 0.50, 0.28))
	var canvas := _facade_material(Color(0.42, 0.29, 0.18))
	var pale := _facade_material(Color(0.66, 0.59, 0.48))
	var roof_y: float = height * 0.5 + 0.52

	# 1. Compact roof-access housings give selected buildings a readable upper silhouette.
	if variant == 0 or variant == 3:
		_add_facade_box(body, Vector3(width * 0.30, 1.05, depth * 0.30), Vector3(-width * 0.22, roof_y + 0.48, depth * 0.12), stone)
		_add_facade_box(body, Vector3(width * 0.34, 0.12, depth * 0.34), Vector3(-width * 0.22, roof_y + 1.06, depth * 0.12), pale)
	# 2. A small cylindrical rooftop water tank adds a distinct period service feature.
	if variant == 1 or variant == 4:
		var tank := MeshInstance3D.new()
		var tank_mesh := CylinderMesh.new()
		tank_mesh.top_radius = 0.42
		tank_mesh.bottom_radius = 0.48
		tank_mesh.height = 1.18
		tank_mesh.radial_segments = 10
		tank.mesh = tank_mesh
		tank.position = Vector3(width * 0.24, roof_y + 0.72, depth * 0.16)
		tank.material_override = _facade_material(Color(0.25, 0.23, 0.19))
		body.add_child(tank)
		# 3. Four short supports lift the tank above the roof deck.
		for support_x in [-0.30, 0.30]:
			for support_z in [-0.30, 0.30]:
				_add_facade_box(body, Vector3(0.07, 0.48, 0.07), Vector3(width * 0.24 + support_x, roof_y + 0.22, depth * 0.16 + support_z), iron)
	# 4. Twin capped roof vents break up otherwise empty flat roof planes.
	for vent_side in [-1.0, 1.0]:
		var vent_x: float = vent_side * width * 0.30
		_add_facade_box(body, Vector3(0.24, 0.62, 0.24), Vector3(vent_x, roof_y + 0.30, -depth * 0.18), iron)
		_add_facade_box(body, Vector3(0.38, 0.09, 0.38), Vector3(vent_x, roof_y + 0.64, -depth * 0.18), brass)
	# 5. Short roof-corner piers and 6. a restrained iron guard rail create a finished roof edge.
	for rail_x in [-width * 0.34, 0.0, width * 0.34]:
		_add_facade_box(body, Vector3(0.09, 0.52, 0.09), Vector3(rail_x, roof_y + 0.26, depth * 0.39), iron)
	_add_facade_box(body, Vector3(width * 0.76, 0.07, 0.07), Vector3(0, roof_y + 0.50, depth * 0.39), iron)
	# 7. Selected shopfronts receive a projecting canvas canopy over the public entrance.
	if variant == 1 or variant == 2 or variant == 4:
		var canopy_width: float = minf(width * 0.66, 3.25)
		var canopy_y: float = -height * 0.5 + 2.34
		_add_facade_box(body, Vector3(canopy_width, 0.13, 0.88), Vector3(0, canopy_y, front_z - 0.48), canvas)
		# 8. Brass canopy edge and two angled-looking support brackets add a layered frontage.
		_add_facade_box(body, Vector3(canopy_width, 0.08, 0.10), Vector3(0, canopy_y - 0.10, front_z - 0.91), brass)
		for bracket_side in [-1.0, 1.0]:
			_add_facade_box(body, Vector3(0.08, 0.52, 0.08), Vector3(bracket_side * canopy_width * 0.40, canopy_y - 0.24, front_z - 0.42), iron)
	# 9. A projecting enamel shop blade sign makes the street-facing elevation legible.
	if variant == 0 or variant == 2:
		var sign_x: float = width * 0.5 - 0.12
		_add_facade_box(body, Vector3(0.10, 0.62, 0.10), Vector3(sign_x, -height * 0.5 + 3.15, front_z - 0.22), iron)
		_add_facade_box(body, Vector3(0.58, 0.42, 0.13), Vector3(sign_x + 0.24, -height * 0.5 + 2.92, front_z - 0.24), brass)
	# 10. Low window-box planters add a small lived-in detail without blocking doors or glazing.
	if width >= 4.5:
		for planter_side in [-1.0, 1.0]:
			var planter_x: float = planter_side * minf(width * 0.27, 1.15)
			_add_facade_box(body, Vector3(0.62, 0.12, 0.22), Vector3(planter_x, -height * 0.5 + 3.05, front_z - 0.20), wood)
			_add_facade_box(body, Vector3(0.48, 0.10, 0.18), Vector3(planter_x, -height * 0.5 + 3.16, front_z - 0.20), _facade_material(Color(0.25, 0.34, 0.22)))


func _add_bell_street_facade_depth_pass(body: Node3D, dimensions: Vector3, front_z: float, wood: Material) -> void:
	# M075: strengthen the street-facing elevation with layered masonry and joinery.
	var width: float = dimensions.x
	var height: float = dimensions.y
	var stone := _facade_material(Color(0.58, 0.51, 0.42))
	var pale_stone := _facade_material(Color(0.70, 0.63, 0.51))
	var shadow := _facade_material(Color(0.075, 0.085, 0.085))
	var brass := _facade_material(Color(0.67, 0.51, 0.29))
	var iron := _facade_material(Color(0.13, 0.15, 0.15))

	# 1. Recessed dark window reveals sit behind the existing glazing.
	var columns: int = clampi(int(floor(width / 2.0)), 2, 5)
	var floors: int = clampi(int(floor((height - 1.0) / 2.65)), 1, 4)
	var spacing: float = width / float(columns + 1)
	for floor_index in range(floors):
		var window_y: float = -height * 0.5 + 2.55 + float(floor_index) * 2.65
		if window_y > height * 0.5 - 0.65:
			continue
		for column in range(columns):
			var window_x: float = -width * 0.5 + spacing * float(column + 1)
			if floor_index == 0 and absf(window_x) < 0.9:
				continue
			_add_facade_box(body, Vector3(0.84, 1.30, 0.075), Vector3(window_x, window_y, front_z + 0.025), shadow)
			# 2. Full-height stone jambs frame each opening.
			for jamb_side in [-1.0, 1.0]:
				_add_facade_box(body, Vector3(0.105, 1.46, 0.20), Vector3(window_x + jamb_side * 0.49, window_y, front_z - 0.12), stone)
			# 3. Deep projecting stone sills catch daylight beneath the glazing.
			_add_facade_box(body, Vector3(1.18, 0.13, 0.34), Vector3(window_x, window_y - 0.79, front_z - 0.20), pale_stone)
			# 4. A heavier lintel caps the window opening.
			_add_facade_box(body, Vector3(1.16, 0.12, 0.24), Vector3(window_x, window_y + 0.79, front_z - 0.17), stone)
			# 5. Narrow transom bars divide tall upper panes into period sash proportions.
			if floor_index > 0:
				_add_facade_box(body, Vector3(0.78, 0.055, 0.10), Vector3(window_x, window_y + 0.18, front_z - 0.205), brass)

	# 6. Layered stone plinth panels visually ground the shopfronts.
	for panel_side in [-1.0, 1.0]:
		var panel_x: float = panel_side * width * 0.27
		_add_facade_box(body, Vector3(width * 0.34, 0.62, 0.15), Vector3(panel_x, -height * 0.5 + 0.68, front_z - 0.13), stone)
		_add_facade_box(body, Vector3(width * 0.34, 0.055, 0.22), Vector3(panel_x, -height * 0.5 + 1.02, front_z - 0.19), pale_stone)

	# 7. The entrance receives a separate stone surround, keeping the door readable.
	var door_y: float = -height * 0.5 + 1.12
	for side in [-1.0, 1.0]:
		_add_facade_box(body, Vector3(0.13, 2.28, 0.24), Vector3(side * 0.68, door_y, front_z - 0.22), pale_stone)
	_add_facade_box(body, Vector3(1.48, 0.14, 0.28), Vector3(0, door_y + 1.16, front_z - 0.23), pale_stone)
	# 8. A brass address plaque sits above the entrance surround.
	_add_facade_box(body, Vector3(0.56, 0.22, 0.09), Vector3(0, door_y + 1.39, front_z - 0.27), brass)

	# 9. Compact wall lantern housings flank the doorway; emissive glass is not a light source.
	for side in [-1.0, 1.0]:
		_add_facade_box(body, Vector3(0.16, 0.42, 0.16), Vector3(side * 1.10, -height * 0.5 + 2.18, front_z - 0.25), iron)
		var lantern := MeshInstance3D.new()
		var lantern_mesh := BoxMesh.new()
		lantern_mesh.size = Vector3(0.22, 0.30, 0.18)
		lantern.mesh = lantern_mesh
		lantern.position = Vector3(side * 1.10, -height * 0.5 + 2.23, front_z - 0.34)
		var lantern_glass := StandardMaterial3D.new()
		lantern_glass.albedo_color = Color(0.82, 0.62, 0.35)
		lantern_glass.emission_enabled = true
		lantern_glass.emission = Color(0.45, 0.25, 0.10)
		lantern_glass.emission_energy_multiplier = 0.35
		lantern.material_override = lantern_glass
		body.add_child(lantern)
	# 10. A narrow brass fascia line separates the shop level from the upper masonry.
	_add_facade_box(body, Vector3(width + 0.18, 0.075, 0.22), Vector3(0, -height * 0.5 + 2.42, front_z - 0.16), brass)


func _add_bell_street_upper_window_pass(body: Node3D, dimensions: Vector3, front_z: float) -> void:
	# M079: a restrained upper-storey joinery pass; every element is visual-only.
	var width: float = dimensions.x
	var height: float = dimensions.y
	var pale := _facade_material(Color(0.72, 0.65, 0.53))
	var limestone := _facade_material(Color(0.57, 0.49, 0.39))
	var brass := _facade_material(Color(0.62, 0.46, 0.25))
	var shadow := _facade_material(Color(0.09, 0.10, 0.10))
	var iron := _facade_material(Color(0.14, 0.15, 0.15))
	var columns: int = clampi(int(floor(width / 2.0)), 2, 5)
	var floors: int = clampi(int(floor((height - 1.0) / 2.65)), 1, 4)
	var spacing: float = width / float(columns + 1)
	# Upper floors only: the shop-level door and display glazing remain untouched.
	for floor_index in range(1, floors):
		var window_y: float = -height * 0.5 + 2.55 + float(floor_index) * 2.65
		if window_y > height * 0.5 - 0.82:
			continue
		for column in range(columns):
			var window_x: float = -width * 0.5 + spacing * float(column + 1)
			# 1. A pale outer architrave gives the sash opening a stronger stone frame.
			_add_facade_box(body, Vector3(1.16, 0.10, 0.16), Vector3(window_x, window_y + 0.82, front_z - 0.22), pale)
			# 2. A narrow inner reveal adds a second shadow line.
			_add_facade_box(body, Vector3(0.90, 1.22, 0.045), Vector3(window_x, window_y, front_z - 0.245), shadow)
			# 3. Central vertical sash mullion and 4. horizontal meeting rail.
			_add_facade_box(body, Vector3(0.055, 1.12, 0.075), Vector3(window_x, window_y, front_z - 0.30), brass)
			_add_facade_box(body, Vector3(0.82, 0.055, 0.075), Vector3(window_x, window_y + 0.08, front_z - 0.30), brass)
			# 5. Projecting sill and 6. two small stone sill brackets.
			_add_facade_box(body, Vector3(1.22, 0.12, 0.30), Vector3(window_x, window_y - 0.82, front_z - 0.23), pale)
			for bracket_side in [-1.0, 1.0]:
				_add_facade_box(body, Vector3(0.12, 0.20, 0.18), Vector3(window_x + bracket_side * 0.39, window_y - 0.98, front_z - 0.20), limestone)
			# 7. A small keystone marks the head of each upper sash.
			_add_facade_box(body, Vector3(0.20, 0.20, 0.18), Vector3(window_x, window_y + 0.94, front_z - 0.25), limestone)
			# 8. A shallow apron panel grounds the window above the floor band.
			_add_facade_box(body, Vector3(0.78, 0.22, 0.10), Vector3(window_x, window_y - 1.12, front_z - 0.16), limestone)
			# 9. Selected windows receive a compact dark iron guard rail.
			if posmod(column + floor_index, 3) == 0:
				_add_facade_box(body, Vector3(0.92, 0.055, 0.10), Vector3(window_x, window_y - 0.55, front_z - 0.42), iron)
				for rail_post in range(5):
					var rail_x: float = window_x - 0.40 + float(rail_post) * 0.20
					_add_facade_box(body, Vector3(0.035, 0.34, 0.055), Vector3(rail_x, window_y - 0.38, front_z - 0.42), iron)
			# 10. Small brass corner bosses provide a final crafted joinery accent.
			for boss_side in [-1.0, 1.0]:
				_add_facade_box(body, Vector3(0.09, 0.09, 0.08), Vector3(window_x + boss_side * 0.48, window_y + 0.70, front_z - 0.31), brass)


func _add_bell_street_corner_elevation_pass(body: Node3D, dimensions: Vector3) -> void:
	# M080: finish the side elevations and wrap the masonry language around each corner.
	# The pass is central-city only, deterministic, visual-only and uses the existing facade kit.
	var width: float = dimensions.x
	var height: float = dimensions.y
	var depth: float = dimensions.z
	var pale := _facade_material(Color(0.68, 0.60, 0.48))
	var limestone := _facade_material(Color(0.52, 0.45, 0.36))
	var brass := _facade_material(Color(0.62, 0.46, 0.25))
	var iron := _facade_material(Color(0.13, 0.15, 0.15))
	var shadow := _facade_material(Color(0.09, 0.10, 0.10))
	var timber := _facade_material(Color(0.19, 0.12, 0.08))
	var variant: int = posmod(int(abs(width * 7.0 + depth * 3.0 + height)), 4)

	# 1. Full-height corner piers give the front and side walls a shared structural edge.
	for side in [-1.0, 1.0]:
		var side_value: float = float(side)
		var corner_x: float = side_value * (width * 0.5 + 0.035)
		_add_facade_box(body, Vector3(0.20, height - 0.38, 0.22), Vector3(corner_x, 0, -depth * 0.5 + 0.10), pale)
		_add_facade_box(body, Vector3(0.20, height - 0.38, 0.22), Vector3(corner_x, 0, depth * 0.5 - 0.10), pale)

		# 2. Alternating corner quoins wrap onto the side plane instead of stopping at the front.
		for course in range(5):
			var course_y: float = -height * 0.5 + 0.62 + float(course) * 0.92
			var course_z: float = -depth * 0.5 + 0.16 if course % 2 == 0 else depth * 0.5 - 0.16
			_add_facade_box(body, Vector3(0.27, 0.34, 0.34), Vector3(corner_x + side_value * 0.035, course_y, course_z), limestone)

		# 3. Brass-and-stone stringcourses turn the front elevation onto both side walls.
		for band_y in [-height * 0.5 + 2.42, height * 0.5 - 1.28]:
			_add_facade_box(body, Vector3(0.18, 0.13, depth + 0.18), Vector3(corner_x, band_y, 0), pale)
			_add_facade_box(body, Vector3(0.20, 0.045, depth + 0.20), Vector3(corner_x + side_value * 0.025, band_y - 0.10, 0), brass)

		# 4. Recessed side sash windows, each with 5. stone surrounds and 6. brass joinery.
		if depth >= 5.4:
			for floor_index in range(1, 3):
				var window_y: float = -height * 0.5 + 2.55 + float(floor_index) * 2.65
				if window_y > height * 0.5 - 0.90:
					continue
				for pane_index in range(2):
					var pane_z: float = (-0.22 if pane_index == 0 else 0.22) * depth
					var frame_x: float = side_value * (width * 0.5 + 0.055)
					_add_facade_box(body, Vector3(0.13, 1.48, 1.14), Vector3(frame_x, window_y, pane_z), pale)
					_add_facade_box(body, Vector3(0.055, 1.20, 0.88), Vector3(frame_x + side_value * 0.075, window_y, pane_z), shadow)
					_add_facade_box(body, Vector3(0.045, 1.08, 0.035), Vector3(frame_x + side_value * 0.12, window_y, pane_z), brass)
					_add_facade_box(body, Vector3(0.045, 0.055, 0.78), Vector3(frame_x + side_value * 0.12, window_y + 0.06, pane_z), brass)
					# 5. Deep sill and paired brackets visually seat each side window.
					_add_facade_box(body, Vector3(0.24, 0.12, 1.22), Vector3(frame_x + side_value * 0.06, window_y - 0.82, pane_z), limestone)
					for bracket_side in [-1.0, 1.0]:
						_add_facade_box(body, Vector3(0.16, 0.18, 0.12), Vector3(frame_x + side_value * 0.04, window_y - 0.96, pane_z + float(bracket_side) * 0.39), limestone)

		# 7. Roof coping returns down the side parapet and caps the exposed wall edge.
		_add_facade_box(body, Vector3(0.30, 0.16, depth + 0.30), Vector3(corner_x, height * 0.5 + 0.12, 0), pale)

		# 8. A rear-corner rainwater stack, shoe and offset brackets add a readable service edge.
		var rear_z: float = depth * 0.5 - 0.28
		_add_facade_box(body, Vector3(0.085, height - 0.62, 0.085), Vector3(corner_x + side_value * 0.10, 0, rear_z), iron)
		for bracket_y in [-height * 0.5 + 1.10, 0.0, height * 0.5 - 1.05]:
			_add_facade_box(body, Vector3(0.22, 0.07, 0.07), Vector3(corner_x + side_value * 0.12, bracket_y, rear_z), brass)
		_add_facade_box(body, Vector3(0.18, 0.22, 0.18), Vector3(corner_x + side_value * 0.10, -height * 0.5 + 0.52, rear_z), iron)

		# 9. Selected properties receive a recessed side service door and ventilator.
		if variant == 0 or variant == 2:
			var door_z: float = depth * 0.05
			var door_x: float = side_value * (width * 0.5 + 0.06)
			_add_facade_box(body, Vector3(0.13, 2.10, 1.12), Vector3(door_x, -height * 0.5 + 1.08, door_z), limestone)
			_add_facade_box(body, Vector3(0.055, 1.82, 0.82), Vector3(door_x + side_value * 0.08, -height * 0.5 + 1.08, door_z), timber)
			_add_facade_box(body, Vector3(0.07, 0.12, 0.92), Vector3(door_x + side_value * 0.09, -height * 0.5 + 2.08, door_z), pale)
			_add_facade_box(body, Vector3(0.045, 0.26, 0.44), Vector3(door_x + side_value * 0.10, -height * 0.5 + 0.70, door_z), iron)
			_add_facade_box(body, Vector3(0.10, 0.30, 0.62), Vector3(door_x + side_value * 0.08, -height * 0.5 + 2.42, door_z), shadow)

		# 10. A corner lantern plaque and vertical joint finish the change of facade plane.
		var lantern_y: float = -height * 0.5 + 3.15
		_add_facade_box(body, Vector3(0.12, 0.42, 0.34), Vector3(corner_x + side_value * 0.11, lantern_y, -depth * 0.5 + 0.62), iron)
		_add_facade_box(body, Vector3(0.08, 0.24, 0.20), Vector3(corner_x + side_value * 0.18, lantern_y, -depth * 0.5 + 0.62), brass)
		if variant == 1 or variant == 3:
			_add_facade_box(body, Vector3(0.045, height - 0.80, 0.045), Vector3(side_value * (width * 0.5 - 0.30), 0, 0), limestone)


func _add_bell_street_masonry_transition_pass(body: Node3D, dimensions: Vector3, front_z: float) -> void:
	# M081: articulate the joins between neighbouring commercial properties and their street-level bases.
	# Every addition is a shallow mesh attached to the existing building body.
	var width: float = dimensions.x
	var height: float = dimensions.y
	var depth: float = dimensions.z
	var stone := _facade_material(Color(0.64, 0.56, 0.45))
	var pale := _facade_material(Color(0.73, 0.66, 0.54))
	var dark := _facade_material(Color(0.12, 0.14, 0.14))
	var brass := _facade_material(Color(0.64, 0.48, 0.27))
	var shadow := _facade_material(Color(0.10, 0.105, 0.10))
	var variant: int = posmod(int(abs(width * 11.0 + height * 3.0 + depth)), 3)

	# 1. Recessed party-wall seams make each building read as an individual property.
	for side in [-1.0, 1.0]:
		var seam_x: float = float(side) * (width * 0.5 - 0.055)
		_add_facade_box(body, Vector3(0.055, height - 0.68, 0.035), Vector3(seam_x, 0, front_z - 0.145), shadow)
		# 2. Stone seam beads give the joint a fine dressed edge.
		_add_facade_box(body, Vector3(0.035, height - 0.78, 0.045), Vector3(seam_x + float(side) * 0.055, 0, front_z - 0.18), pale)

		# 3. Ground-floor plinth returns visually connect the front base to the side wall.
		_add_facade_box(body, Vector3(0.34, 0.42, 0.34), Vector3(float(side) * (width * 0.5 + 0.02), -height * 0.5 + 0.34, front_z + 0.02), stone)
		# 4. Plinth capstones create a crisp transition below the shop glazing.
		_add_facade_box(body, Vector3(0.42, 0.075, 0.40), Vector3(float(side) * (width * 0.5 + 0.02), -height * 0.5 + 0.58, front_z - 0.02), pale)

	# 5. A stepped cornice end block closes each horizontal roof band at the property edge.
	for side in [-1.0, 1.0]:
		var edge_x: float = float(side) * (width * 0.5 - 0.14)
		_add_facade_box(body, Vector3(0.38, 0.30, 0.34), Vector3(edge_x, height * 0.5 - 0.56, front_z - 0.12), stone)
		_add_facade_box(body, Vector3(0.48, 0.075, 0.42), Vector3(edge_x, height * 0.5 - 0.38, front_z - 0.16), brass)

	# 6. A continuous intermediate belt receives small end stops rather than an abrupt cutoff.
	var belt_y: float = -height * 0.5 + 2.42
	for side in [-1.0, 1.0]:
		_add_facade_box(body, Vector3(0.24, 0.16, 0.22), Vector3(float(side) * (width * 0.5 + 0.06), belt_y, front_z - 0.12), pale)

	# 7. Doorway thresholds gain dressed end stones aligned to the existing entrance opening.
	for side in [-1.0, 1.0]:
		_add_facade_box(body, Vector3(0.18, 0.24, 0.24), Vector3(float(side) * 0.72, -height * 0.5 + 0.16, front_z - 0.20), stone)

	# 8. Selected properties receive a narrow enamel address tablet beside the entrance.
	if variant != 1:
		var plaque_x: float = -width * 0.5 + 0.62
		var plaque_y: float = -height * 0.5 + 2.15
		_add_facade_box(body, Vector3(0.12, 0.42, 0.34), Vector3(plaque_x, plaque_y, front_z - 0.22), dark)
		_add_facade_box(body, Vector3(0.055, 0.30, 0.24), Vector3(plaque_x - 0.08, plaque_y, front_z - 0.26), brass)
		for line in range(3):
			_add_facade_box(body, Vector3(0.025, 0.025, 0.14), Vector3(plaque_x - 0.12, plaque_y + 0.09 - float(line) * 0.09, front_z - 0.30), pale)

	# 9. A compact wall service grille adds a practical ground-floor detail to selected blocks.
	if variant == 0:
		var grille_x: float = width * 0.5 - 0.62
		var grille_y: float = -height * 0.5 + 1.05
		_add_facade_box(body, Vector3(0.62, 0.42, 0.10), Vector3(grille_x, grille_y, front_z - 0.16), dark)
		for slat in range(5):
			_add_facade_box(body, Vector3(0.035, 0.32, 0.055), Vector3(grille_x - 0.24 + float(slat) * 0.12, grille_y, front_z - 0.22), brass)

	# 10. The parapet receives a shallow centre joint and paired cap bosses for a finished skyline seam.
	_add_facade_box(body, Vector3(0.06, 0.12, 0.34), Vector3(0, height * 0.5 + 0.22, front_z - 0.10), shadow)
	for side in [-1.0, 1.0]:
		_add_facade_box(body, Vector3(0.16, 0.16, 0.18), Vector3(float(side) * (width * 0.5 - 0.26), height * 0.5 + 0.24, front_z - 0.18), brass)


func _add_bell_street_silhouette_pass(body: Node3D, at: Vector3, dimensions: Vector3, front_z: float, stone: Material, glass: Material, wood: Material) -> void:
	# M063: a restrained set of facade, corner, roof and shop-display variants for the original town-centre block.
	var brass := _facade_material(Color(0.62, 0.47, 0.25))
	var dark := _facade_material(Color(0.13, 0.15, 0.16))
	var display_warm := _facade_material(Color(0.48, 0.31, 0.16))
	var width := dimensions.x
	var height := dimensions.y
	var depth := dimensions.z
	var variant := posmod(int(abs(at.x * 3.0 + at.z * 5.0)), 4)

	# 1. Deep shop display plinths and 2. layered display forms sit behind the existing glazing.
	if width >= 4.8:
		var columns := clampi(int(floor(width / 2.0)), 2, 4)
		var spacing := width / float(columns + 1)
		for column in range(columns):
			var wx := -width * 0.5 + spacing * float(column + 1)
			if absf(wx) < 0.85:
				continue
			_add_facade_box(body, Vector3(0.48, 0.10, 0.42), Vector3(wx, -height * 0.5 + 1.08, front_z + 0.12), wood)
			_add_facade_box(body, Vector3(0.34, 0.38, 0.20), Vector3(wx, -height * 0.5 + 1.34, front_z + 0.10), display_warm)
			_add_facade_box(body, Vector3(0.24, 0.16, 0.16), Vector3(wx, -height * 0.5 + 1.61, front_z + 0.09), brass)

	# 3. Side elevations receive recessed-looking windows and 4. continuous masonry corner quoins.
	for side in [-1.0, 1.0]:
		var side_x: float = side * (width * 0.5 + 0.035)
		for corner_step in range(3):
			_add_facade_box(body, Vector3(0.13, 0.42, 0.18), Vector3(side * (width * 0.5 - 0.08), -height * 0.5 + 0.55 + float(corner_step) * 0.52, 0), stone)
		if depth >= 5.5:
			for row in range(2):
				var side_y := -height * 0.5 + 2.75 + float(row) * 2.65
				if side_y < height * 0.5 - 0.5:
					for pane in [-1.0, 1.0]:
						var pane_z: float = pane * depth * 0.22
						_add_facade_box(body, Vector3(0.075, 1.18, 0.94), Vector3(side_x, side_y, pane_z), stone)
						_add_facade_box(body, Vector3(0.045, 0.92, 0.68), Vector3(side_x + side * 0.045, side_y, pane_z), glass)
	# 5. Side stringcourses visually tie the corner elevations to the front facade.
	_add_facade_box(body, Vector3(0.18, 0.12, depth + 0.18), Vector3(width * 0.5 + 0.04, -height * 0.5 + 2.48, 0), brass)

	# 6. Each building gets a distinct roof crown treatment without changing its collision envelope.
	var roof_y := height * 0.5 + 0.48
	if variant == 0:
		_add_facade_box(body, Vector3(width * 0.42, 0.72, 0.42), Vector3(0, roof_y + 0.28, 0), stone)
		_add_facade_box(body, Vector3(width * 0.30, 0.10, 0.48), Vector3(0, roof_y + 0.68, 0), brass)
	elif variant == 1:
		for step in range(3):
			var step_width := width * (0.72 - float(step) * 0.18)
			_add_facade_box(body, Vector3(step_width, 0.18, 0.46), Vector3(0, roof_y + float(step) * 0.18, 0), stone)
	elif variant == 2:
		for side in [-1.0, 1.0]:
			_add_facade_box(body, Vector3(0.54, 0.95, 0.62), Vector3(side * (width * 0.34), roof_y + 0.36, depth * 0.18), stone)
			_add_facade_box(body, Vector3(0.62, 0.12, 0.70), Vector3(side * (width * 0.34), roof_y + 0.86, depth * 0.18), brass)
	else:
		_add_facade_box(body, Vector3(width * 0.62, 0.24, 0.52), Vector3(0, roof_y + 0.12, 0), dark)
		_add_facade_box(body, Vector3(width * 0.48, 0.16, 0.58), Vector3(0, roof_y + 0.30, 0), stone)

	# 7. A compact chimney stack, 8. cap course and 9. paired roof vents break the repeated skyline.
	var chimney_x := -width * 0.30 if variant % 2 == 0 else width * 0.30
	_add_facade_box(body, Vector3(0.48, 1.05, 0.48), Vector3(chimney_x, height * 0.5 + 0.84, depth * 0.22), stone)
	_add_facade_box(body, Vector3(0.60, 0.12, 0.60), Vector3(chimney_x, height * 0.5 + 1.40, depth * 0.22), dark)
	for vent_side in [-1.0, 1.0]:
		_add_facade_box(body, Vector3(0.30, 0.24, 0.30), Vector3(vent_side * width * 0.22, height * 0.5 + 0.48, -depth * 0.12), dark)

	# 10. A discreet rear service band gives the buildings a finished secondary elevation.
	_add_facade_box(body, Vector3(width * 0.72, 0.10, 0.12), Vector3(0, height * 0.5 - 1.05, depth * 0.5 + 0.045), stone)


func _facade_material(tint: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.9
	return material

func _add_facade_box(parent: Node3D, dimensions: Vector3, at: Vector3, material: Material) -> void:
	var detail := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	detail.mesh = box
	detail.position = at
	detail.material_override = material
	parent.add_child(detail)


func _build_bell_street_streetscape() -> void:
	# M057: street-level public realm kit. All additions are visual-only and non-colliding.
	var curb := Color(0.43, 0.42, 0.38)
	var gutter := Color(0.20, 0.21, 0.20)
	var paving := Color(0.37, 0.36, 0.32)
	var joint := Color(0.24, 0.25, 0.24)
	var paint := Color(0.76, 0.72, 0.59)
	# Main Avenue continuous kerbs and narrow drainage channels.
	# Split kerbs around the existing zebra crossings so the crossing approaches are genuinely open.
	for z_edge in [-5.08, 7.08, 29.08, 38.92]:
		var segments := [[-50.0, -43.0], [-37.0, 39.0], [45.0, 50.0]]
		for segment in segments:
			var segment_mid: float = (float(segment[0]) + float(segment[1])) * 0.5
			var segment_length: float = float(segment[1]) - float(segment[0])
			_add_streetscape_box(Vector3(segment_mid, 0.13, z_edge), Vector3(segment_length, 0.26, 0.28), curb)
			var gutter_z: float = z_edge + (0.20 if is_equal_approx(z_edge, -5.08) or is_equal_approx(z_edge, 29.08) else -0.20)
			_add_streetscape_box(Vector3(segment_mid, 0.055, gutter_z), Vector3(segment_length, 0.035, 0.12), gutter)
	# West and east connectors: kerbs are interrupted at the north-south crosswalk.
	for x_edge in [-44.58, -35.42, 37.42, 46.58]:
		var connector_segments := [[1.0, 14.5], [20.5, 34.0]]
		for segment in connector_segments:
			var segment_mid: float = (float(segment[0]) + float(segment[1])) * 0.5
			var segment_length: float = float(segment[1]) - float(segment[0])
			_add_streetscape_box(Vector3(x_edge, 0.13, segment_mid), Vector3(0.28, 0.26, segment_length), curb)
			var gutter_x: float = x_edge + (0.20 if is_equal_approx(x_edge, -44.58) or is_equal_approx(x_edge, 37.42) else -0.20)
			_add_streetscape_box(Vector3(gutter_x, 0.055, segment_mid), Vector3(0.12, 0.035, segment_length), gutter)
	# Concrete apron strips close the small gaps between the original sidewalk planes and new kerbs.
	for z_apron in [-5.55, 7.55, 28.72, 39.28]:
		_add_flat_surface(Vector3(0, 0.046, z_apron), Vector2(100, 0.9), paving)
	for x_apron in [-45.1, -34.9, 36.95, 47.05]:
		_add_flat_surface(Vector3(x_apron, 0.046, 17.5), Vector2(0.9, 33), paving)
	# Modular sidewalk joints; the restrained dark joints sit just above the existing paving.
	for x in range(-48, 49, 4):
		for z_side in [-7.5, 9.5, 27.0, 41.0]:
			_add_streetscape_box(Vector3(float(x), 0.052, z_side), Vector3(0.035, 0.018, 2.75), joint)
	for z in range(-14, 32, 4):
		for x_side in [-33.5, -46.5, 35.5, 48.5]:
			_add_streetscape_box(Vector3(x_side, 0.052, float(z)), Vector3(1.8, 0.018, 0.035), joint)
	# Crosswalk landing pads and low-profile curb ramps at the two main junctions.
	for crossing_x in [-40.0, 42.0]:
		for z_side in [-5.45, 7.45, 28.55, 39.45]:
			_add_streetscape_box(Vector3(crossing_x, 0.075, z_side), Vector3(5.8, 0.035, 0.75), paving)
			_add_streetscape_box(Vector3(crossing_x, 0.096, z_side), Vector3(2.0, 0.018, 0.28), paint)
	for crossing_z in [17.5]:
		for x_side in [-44.9, -35.1, 37.1, 46.9]:
			_add_streetscape_box(Vector3(x_side, 0.075, crossing_z), Vector3(0.75, 0.035, 5.8), paving)
	# Period-style storm drains and manhole covers, placed outside the wheel paths.
	for at in [Vector3(-26, 0.085, -5.65), Vector3(26, 0.085, 7.65), Vector3(-12, 0.085, 28.65), Vector3(22, 0.085, 39.35)]:
		_add_streetscape_box(at, Vector3(0.72, 0.045, 0.36), Color(0.12, 0.14, 0.14))
		for slot in range(5):
			_add_streetscape_box(at + Vector3(-0.28 + float(slot) * 0.14, 0.027, 0), Vector3(0.035, 0.012, 0.27), Color(0.48, 0.49, 0.45))
	for at in [Vector3(-15, 0.09, 2.0), Vector3(15, 0.09, 0.0), Vector3(30, 0.09, 34.0)]:
		var cover := MeshInstance3D.new()
		var cover_mesh := CylinderMesh.new()
		cover_mesh.top_radius = 0.42
		cover_mesh.bottom_radius = 0.42
		cover_mesh.height = 0.055
		cover.mesh = cover_mesh
		cover.position = at
		cover.material_override = _facade_material(Color(0.24, 0.26, 0.25))
		add_child(cover)
	# Roadside parking and loading markings on the existing off-street apron.
	for bay_x in [71.0, 77.0, 83.0]:
		_add_streetscape_box(Vector3(bay_x, 0.06, 43.0), Vector3(0.12, 0.025, 5.2), paint)
	_add_streetscape_box(Vector3(77.0, 0.06, 40.45), Vector3(12.0, 0.025, 0.12), paint)
	# Low street signs with enamel panels; mounted outside the clear pedestrian line.
	_add_period_street_sign(Vector3(-48.0, 0.0, 24.6), "BELL ST")
	_add_period_street_sign(Vector3(49.0, 0.0, 24.6), "NORTHLINE")
	_add_period_street_sign(Vector3(-49.0, 0.0, -10.0), "MAIN AVE")
	# Small street furniture groupings are spaced away from shop doors and route nodes.
	_add_bench(Vector3(-29.0, 0.0, 9.0))
	_add_bench(Vector3(29.0, 0.0, 9.0))
	_add_street_bin(Vector3(-34.0, 0.0, 9.0))
	_add_street_bin(Vector3(34.0, 0.0, 9.0))
	_add_newspaper_box(Vector3(-29.0, 0.0, 26.0))
	_add_planter(Vector3(32.0, 0.0, 26.0))
	# Compact shelter at the Northline Street stop, set behind the sidewalk centreline.
	_add_bus_shelter(Vector3(7.0, 0.0, 41.0))
	# Consistent curbside lamp positions on the secondary street; emissive heads avoid new lights.
	for x in [-42.0, -14.0, 14.0, 42.0]:
		_add_streetscape_lamp(Vector3(x, 0.0, 25.0))
	# Tidy parking edge and loading-zone labels.
	_add_streetscape_box(Vector3(77.0, 0.065, 48.0), Vector3(15.0, 0.025, 0.12), paint)
	_add_streetscape_box(Vector3(69.5, 0.065, 50.0), Vector3(0.12, 0.025, 4.0), paint)
	_add_streetscape_box(Vector3(84.5, 0.065, 50.0), Vector3(0.12, 0.025, 4.0), paint)

func _add_streetscape_box(at: Vector3, dimensions: Vector3, tint: Color) -> void:
	var detail := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	detail.mesh = mesh
	detail.position = at
	detail.material_override = _facade_material(tint)
	add_child(detail)

func _add_period_street_sign(at: Vector3, wording: String) -> void:
	_add_streetscape_box(at + Vector3(0, 1.55, 0), Vector3(0.10, 3.1, 0.10), Color(0.12, 0.14, 0.15))
	_add_streetscape_box(at + Vector3(0, 2.75, 0), Vector3(1.35, 0.42, 0.12), Color(0.13, 0.27, 0.25))
	var label := Label3D.new()
	label.text = wording
	label.position = at + Vector3(0, 2.75, -0.075)
	label.font_size = 18
	label.modulate = Color(0.93, 0.87, 0.69)
	label.pixel_size = 0.008
	label.rotation.y = PI
	add_child(label)

func _add_streetscape_glass_box(at: Vector3, dimensions: Vector3) -> void:
	var panel := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	panel.mesh = mesh
	panel.position = at
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.34, 0.43, 0.44, 0.42)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.28
	panel.material_override = glass
	add_child(panel)

func _add_bus_shelter(at: Vector3) -> void:
	var iron := _facade_material(Color(0.12, 0.15, 0.16))
	_add_streetscape_box(at + Vector3(0, 1.35, 0), Vector3(2.8, 0.12, 1.25), Color(0.15, 0.17, 0.17))
	for x_side in [-1.3, 1.3]:
		_add_streetscape_box(at + Vector3(x_side, 1.25, 0.58), Vector3(0.08, 2.5, 0.08), Color(0.12, 0.15, 0.16))
		_add_streetscape_box(at + Vector3(x_side, 1.25, -0.58), Vector3(0.08, 2.5, 0.08), Color(0.12, 0.15, 0.16))
	_add_streetscape_glass_box(at + Vector3(0, 1.25, 0.58), Vector3(2.55, 2.25, 0.045))
	_add_streetscape_box(at + Vector3(0, 0.62, -0.10), Vector3(2.2, 0.14, 0.48), Color(0.25, 0.17, 0.11))
	_add_streetscape_box(at + Vector3(0, 2.62, 0), Vector3(2.95, 0.10, 1.35), Color(0.12, 0.15, 0.16))
	var route := Label3D.new()
	route.text = "BELL STREET LOOP"
	route.position = at + Vector3(0, 2.76, -0.68)
	route.font_size = 15
	route.modulate = Color(0.93, 0.86, 0.66)
	route.rotation.y = PI
	add_child(route)

func _add_streetscape_lamp(at: Vector3) -> void:
	_add_streetscape_box(at + Vector3(0, 2.0, 0), Vector3(0.12, 4.0, 0.12), Color(0.12, 0.14, 0.15))
	_add_streetscape_box(at + Vector3(0, 3.92, 0), Vector3(0.55, 0.10, 0.18), Color(0.12, 0.14, 0.15))
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(1.0, 0.77, 0.48)
	glass.emission_enabled = true
	glass.emission = Color(1.0, 0.55, 0.25)
	glass.emission_energy_multiplier = 1.2
	var globe := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.13
	sphere.height = 0.26
	globe.mesh = sphere
	globe.position = at + Vector3(0.28, 3.83, 0)
	globe.material_override = glass
	add_child(globe)


func _build_bell_street_foreground_finish() -> void:
	# M071: low-cost, non-colliding pavement details visible from the default street camera.
	var joint_material := _facade_material(Color(0.25, 0.25, 0.23))
	var inset_material := _facade_material(Color(0.39, 0.37, 0.33))
	var drain_material := _facade_material(Color(0.16, 0.17, 0.17))
	# Main Avenue footway: long stone courses and short staggered joints.
	for side in [-1.0, 1.0]:
		var footway_x: float = side * 8.9
		for row in range(9):
			var z: float = -36.0 + float(row) * 9.0
			var course := MeshInstance3D.new()
			var course_mesh := BoxMesh.new()
			course_mesh.size = Vector3(4.6, 0.025, 0.035)
			course.mesh = course_mesh
			course.position = Vector3(footway_x, 0.035, z)
			course.material_override = joint_material
			add_child(course)
			for joint in range(4):
				var seam := MeshInstance3D.new()
				var seam_mesh := BoxMesh.new()
				seam_mesh.size = Vector3(0.025, 0.026, 1.95)
				seam.mesh = seam_mesh
				seam.position = Vector3(footway_x - 1.75 + float(joint) * 1.15, 0.036, z + 4.45)
				seam.material_override = inset_material
				add_child(seam)
	# Drainage grates at regular curb intervals; purely visual and deliberately shallow.
	for z in [-27.0, -9.0, 9.0, 27.0, 45.0]:
		for side in [-1.0, 1.0]:
			var grate := MeshInstance3D.new()
			var grate_mesh := BoxMesh.new()
			grate_mesh.size = Vector3(0.62, 0.035, 0.34)
			grate.mesh = grate_mesh
			grate.position = Vector3(side * 6.45, 0.055, z)
			grate.material_override = drain_material
			add_child(grate)
			for bar in range(5):
				var rib := MeshInstance3D.new()
				var rib_mesh := BoxMesh.new()
				rib_mesh.size = Vector3(0.045, 0.04, 0.30)
				rib.mesh = rib_mesh
				rib.position = Vector3(side * 6.45 - 0.25 + float(bar) * 0.125, 0.078, z)
				rib.material_override = inset_material
				add_child(rib)
	# Recessed utility covers and subtle stone border strips around the civic approach.
	for cover_z in [-18.0, 18.0]:
		var cover := MeshInstance3D.new()
		var cover_mesh := CylinderMesh.new()
		cover_mesh.top_radius = 0.34
		cover_mesh.bottom_radius = 0.34
		cover_mesh.height = 0.035
		cover_mesh.radial_segments = 16
		cover.mesh = cover_mesh
		cover.position = Vector3(9.65, 0.05, cover_z)
		cover.material_override = drain_material
		add_child(cover)
		for ring_index in range(2):
			var ring := MeshInstance3D.new()
			var ring_mesh := TorusMesh.new()
			ring_mesh.inner_radius = 0.29 + float(ring_index) * 0.025
			ring_mesh.outer_radius = ring_mesh.inner_radius + 0.018
			ring.mesh = ring_mesh
			ring.position = Vector3(9.65, 0.073, cover_z)
			ring.material_override = inset_material
			add_child(ring)

func _build_street_details() -> void:
	_add_flat_surface(Vector3(0, 0.015, 1), Vector2(100, 12), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(0, 0.035, -7.5), Vector2(100, 3), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(0, 0.035, 9.5), Vector2(100, 3), Color(0.31, 0.30, 0.27))
	for x in range(-44, 45, 8):
		_add_flat_surface(Vector3(float(x), 0.03, 1), Vector2(3.5, 0.16), Color(0.72, 0.68, 0.52))
	for x in [-30.0, -10.0, 10.0, 30.0]:
		_add_streetlamp(Vector3(x, 0, -8.2))
	_add_bench(Vector3(-21, 0, 9.0))
	_add_bench(Vector3(23, 0, 9.0))
	_add_flat_surface(Vector3(12, 0.045, -8), Vector2(8, 5), Color(0.28, 0.27, 0.24))

func _add_flat_surface(at: Vector3, dimensions: Vector2, tint: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = dimensions
	mesh_instance.mesh = plane
	mesh_instance.position = at
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	mesh_instance.material_override = material
	add_child(mesh_instance)

func _add_streetlamp(at: Vector3) -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.07
	pole_mesh.bottom_radius = 0.11
	pole_mesh.height = 4.8
	pole.mesh = pole_mesh
	pole.position = at + Vector3(0, 2.4, 0)
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.12, 0.13, 0.14)
	pole.material_override = metal
	add_child(pole)
	var arm := MeshInstance3D.new()
	var arm_mesh := BoxMesh.new()
	arm_mesh.size = Vector3(0.85, 0.08, 0.08)
	arm.mesh = arm_mesh
	arm.position = at + Vector3(0.38, 4.65, 0)
	arm.material_override = metal
	add_child(arm)
	var bulb := MeshInstance3D.new()
	var bulb_mesh := SphereMesh.new()
	bulb_mesh.radius = 0.16
	bulb_mesh.height = 0.32
	bulb.mesh = bulb_mesh
	bulb.position = at + Vector3(0.72, 4.52, 0)
	var glow := StandardMaterial3D.new()
	glow.albedo_color = Color(1.0, 0.77, 0.48)
	glow.emission_enabled = true
	glow.emission = Color(1.0, 0.55, 0.25)
	glow.emission_energy_multiplier = 1.4
	bulb.material_override = glow
	add_child(bulb)
	var light := OmniLight3D.new()
	light.position = at + Vector3(0.72, 4.25, 0)
	light.light_color = Color(1.0, 0.72, 0.48)
	light.light_energy = 0.55
	light.omni_range = 9.0
	light.shadow_enabled = false
	add_child(light)

func _add_bench(at: Vector3) -> void:
	var seat := MeshInstance3D.new()
	var seat_mesh := BoxMesh.new()
	seat_mesh.size = Vector3(2.0, 0.16, 0.55)
	seat.mesh = seat_mesh
	seat.position = at + Vector3(0, 0.55, 0)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.28, 0.17, 0.1)
	seat.material_override = wood
	add_child(seat)
	var back := MeshInstance3D.new()
	var back_mesh := BoxMesh.new()
	back_mesh.size = Vector3(2.0, 0.65, 0.12)
	back.mesh = back_mesh
	back.position = at + Vector3(0, 0.9, -0.22)
	back.material_override = wood
	add_child(back)
	for x_offset in [-0.78, 0.78]:
		var leg := MeshInstance3D.new()
		var leg_mesh := BoxMesh.new()
		leg_mesh.size = Vector3(0.12, 0.55, 0.12)
		leg.mesh = leg_mesh
		leg.position = at + Vector3(x_offset, 0.28, 0)
		var iron := StandardMaterial3D.new()
		iron.albedo_color = Color(0.1, 0.11, 0.12)
		leg.material_override = iron
		add_child(leg)


func _build_district_expansion() -> void:
	# A connected secondary street extends the walkable district northward.
	_add_flat_surface(Vector3(0, 0.025, 34), Vector2(100, 10), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(0, 0.04, 27), Vector2(100, 3), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(0, 0.04, 41), Vector2(100, 3), Color(0.31, 0.30, 0.27))
	# Short connector joins the original avenue to the new street.
	_add_flat_surface(Vector3(-40, 0.026, 17.5), Vector2(9, 33), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(-33.5, 0.04, 17.5), Vector2(2, 33), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(-46.5, 0.04, 17.5), Vector2(2, 33), Color(0.31, 0.30, 0.27))
	for z in range(30, 40, 5):
		_add_flat_surface(Vector3(-40, 0.032, float(z)), Vector2(0.16, 2.0), Color(0.72, 0.68, 0.52))
	for x in [-30.0, 0.0, 30.0]:
		_add_streetlamp(Vector3(x, 0, 26.0))
	_add_shopfront("BELL STREET GROCERY", Vector3(-18, 0, 47), Color(0.43, 0.32, 0.20), "shop_grocery", "The Bell Street Grocery", "Fresh bread, fruit, and everyday supplies. The owner keeps the shop open late for the neighborhood.", "The grocer is arranging tomorrow's delivery. Come by again.")
	_add_shopfront("NORTHLINE BOOKS", Vector3(0, 0, 47), Color(0.25, 0.34, 0.38), "shop_books", "Northline Books", "A narrow little bookshop with travel guides, local history, and a shelf of well-worn mysteries.", "The shopkeeper is reading behind the counter. The shelves are open to browse.")
	_add_shopfront("WARD & SONS TAILOR", Vector3(18, 0, 47), Color(0.36, 0.25, 0.29), "shop_tailor", "Ward & Sons Tailor", "A family tailoring business. A hand-written sign promises careful repairs and made-to-measure coats.", "The tailor is finishing an order. The fitting room is occupied.")
	_build_clock_landmark()

func _add_shopfront(sign_text: String, at: Vector3, trim_color: Color, target_id: String, display_name: String, first_text: String, repeat_text: String) -> void:
	_add_building(at, Vector3(12, 9, 8))
	var window_material := StandardMaterial3D.new()
	window_material.albedo_color = Color(0.10, 0.18, 0.21)
	window_material.metallic = 0.12
	var trim_material := StandardMaterial3D.new()
	trim_material.albedo_color = trim_color
	var brass_material := _facade_material(Color(0.69, 0.52, 0.27))
	var stone_material := _facade_material(Color(0.49, 0.43, 0.34))
	var dark_wood := _facade_material(Color(0.18, 0.12, 0.08))
	# Continuous stone plinth and paired pilasters frame the retail frontage.
	_add_facade_box(self, Vector3(11.9, 0.34, 0.24), at + Vector3(0, 0.34, -4.12), stone_material)
	for side in [-1.0, 1.0]:
		_add_facade_box(self, Vector3(0.24, 5.4, 0.28), at + Vector3(side * 5.55, 2.72, -4.10), stone_material)
		_add_facade_box(self, Vector3(0.34, 0.22, 0.38), at + Vector3(side * 5.55, 5.35, -4.10), brass_material)
		_add_facade_box(self, Vector3(0.34, 0.22, 0.38), at + Vector3(side * 5.55, 0.18, -4.10), brass_material)
	# Display-window surrounds, sills and mullions give the glass a crafted frame.
	for side in [-1.0, 1.0]:
		var window_x: float = side * 3.45
		for edge in [-1.0, 1.0]:
			_add_facade_box(self, Vector3(0.13, 2.28, 0.18), at + Vector3(window_x + edge * 1.58, 1.65, -4.17), stone_material)
		_add_facade_box(self, Vector3(3.25, 0.14, 0.20), at + Vector3(window_x, 2.78, -4.17), stone_material)
		_add_facade_box(self, Vector3(3.25, 0.14, 0.20), at + Vector3(window_x, 0.52, -4.17), stone_material)
		_add_facade_box(self, Vector3(0.09, 2.0, 0.10), at + Vector3(window_x, 1.65, -4.22), brass_material)
		_add_facade_box(self, Vector3(3.0, 0.08, 0.10), at + Vector3(window_x, 2.15, -4.22), brass_material)
	# A striped canvas valance and small iron brackets finish the projecting awning.
	for stripe in range(9):
		var stripe_x := -5.0 + float(stripe) * 1.25
		var stripe_color := trim_color if stripe % 2 == 0 else trim_color.lightened(0.34)
		_add_facade_box(self, Vector3(1.20, 0.48, 0.08), at + Vector3(stripe_x, 2.73, -4.49), _facade_material(stripe_color))
	for side in [-1.0, 1.0]:
		_add_facade_box(self, Vector3(0.10, 0.10, 0.95), at + Vector3(side * 4.9, 2.90, -4.42), dark_wood)
		_add_facade_box(self, Vector3(0.55, 0.10, 0.10), at + Vector3(side * 4.9, 2.65, -4.08), dark_wood)
	# Backed sign panel with a narrow brass perimeter; lettering remains readable at street level.
	_add_facade_box(self, Vector3(8.8, 0.82, 0.18), at + Vector3(0, 4.22, -4.28), dark_wood)
	_add_facade_box(self, Vector3(8.95, 0.09, 0.22), at + Vector3(0, 4.68, -4.30), brass_material)
	_add_facade_box(self, Vector3(8.95, 0.09, 0.22), at + Vector3(0, 3.76, -4.30), brass_material)
	# Low display planters soften the hard shopfront edge without narrowing the pavement.
	for side in [-1.0, 1.0]:
		_add_planter(at + Vector3(side * 5.0, 0, -5.0))
	# Street-facing awning and broad display windows.
	var awning := MeshInstance3D.new()
	var awning_mesh := BoxMesh.new()
	awning_mesh.size = Vector3(11.2, 0.35, 0.8)
	awning.mesh = awning_mesh
	awning.position = at + Vector3(0, 3.0, -4.05)
	awning.material_override = trim_material
	add_child(awning)
	for side in [-1.0, 1.0]:
		var window := MeshInstance3D.new()
		var window_mesh := BoxMesh.new()
		window_mesh.size = Vector3(3.0, 2.1, 0.12)
		window.mesh = window_mesh
		window.position = at + Vector3(side * 3.45, 1.65, -4.08)
		window.material_override = window_material
		add_child(window)

	# M077: bespoke window merchandising makes the three Bell Street businesses
	# visually distinct before the player enters their interiors.
	var display_brass := _facade_material(Color(0.68, 0.52, 0.29))
	var dark_oak := _facade_material(Color(0.17, 0.11, 0.075))
	var warm_wood := _facade_material(Color(0.34, 0.22, 0.13))
	var cream := _facade_material(Color(0.78, 0.70, 0.54))
	if target_id == "shop_grocery":
		# 1. Produce display crates in the left-hand window.
		for crate_index in range(3):
			var crate_x: float = -4.18 + float(crate_index) * 0.72
			_add_facade_box(self, Vector3(0.62, 0.32, 0.42), at + Vector3(crate_x, 0.82, -4.35), warm_wood)
			# 2. Small produce mounds in three muted market colours.
			var produce := MeshInstance3D.new()
			var produce_mesh := SphereMesh.new()
			produce_mesh.radius = 0.17
			produce_mesh.height = 0.22
			produce.mesh = produce_mesh
			produce.position = at + Vector3(crate_x, 1.08, -4.39)
			var produce_mat := _facade_material([Color(0.54, 0.25, 0.13), Color(0.55, 0.43, 0.19), Color(0.35, 0.43, 0.22)][crate_index])
			produce.material_override = produce_mat
			add_child(produce)
		# 3. A small hanging produce board identifies the grocery window.
		_add_facade_box(self, Vector3(1.12, 0.58, 0.10), at + Vector3(-3.45, 1.92, -4.40), dark_oak)
		var grocery_board := Label3D.new()
		grocery_board.text = "FRESH DAILY"
		grocery_board.position = at + Vector3(-3.45, 1.92, -4.47)
		grocery_board.font_size = 13
		grocery_board.modulate = Color(0.91, 0.82, 0.62)
		grocery_board.rotation.y = PI
		add_child(grocery_board)
	elif target_id == "shop_books":
		# 4. Three horizontal bookshop shelves fill the centre display window.
		for shelf_index in range(3):
			var shelf_y: float = 0.95 + float(shelf_index) * 0.52
			_add_facade_box(self, Vector3(2.62, 0.075, 0.32), at + Vector3(-3.45, shelf_y, -4.38), dark_oak)
			# 5. Individually coloured upright spines create a recognisable book display.
			for book_index in range(7):
				var book_x: float = -4.62 + float(book_index) * 0.39
				var book_height: float = 0.28 + float((book_index + shelf_index) % 3) * 0.07
				var book_color: Color = [Color(0.32, 0.20, 0.15), Color(0.20, 0.29, 0.31), Color(0.43, 0.31, 0.17), Color(0.34, 0.27, 0.24)][posmod(book_index + shelf_index, 4)]
				_add_facade_box(self, Vector3(0.25, book_height, 0.19), at + Vector3(book_x, shelf_y + 0.04 + book_height * 0.5, -4.40), _facade_material(book_color))
		# 6. A small brass reading lamp gives the display a warm focal point.
		_add_facade_box(self, Vector3(0.08, 0.50, 0.08), at + Vector3(-2.35, 1.60, -4.42), display_brass)
		_add_facade_box(self, Vector3(0.42, 0.12, 0.30), at + Vector3(-2.35, 1.88, -4.42), cream)
	elif target_id == "shop_tailor":
		# 7. A simple tailor's display form stands behind the right-hand glazing.
		var mannequin := MeshInstance3D.new()
		var mannequin_mesh := CylinderMesh.new()
		mannequin_mesh.top_radius = 0.22
		mannequin_mesh.bottom_radius = 0.38
		mannequin_mesh.height = 1.12
		mannequin.mesh = mannequin_mesh
		mannequin.position = at + Vector3(3.45, 1.45, -4.40)
		mannequin.material_override = _facade_material(Color(0.55, 0.49, 0.39))
		add_child(mannequin)
		# 8. A dark garment rail and three hanging coat silhouettes.
		_add_facade_box(self, Vector3(2.30, 0.08, 0.08), at + Vector3(3.45, 2.32, -4.42), dark_oak)
		for hanger_index in range(3):
			var hanger_x: float = 2.70 + float(hanger_index) * 0.70
			_add_facade_box(self, Vector3(0.48, 0.78, 0.10), at + Vector3(hanger_x, 1.62, -4.43), _facade_material([Color(0.20, 0.25, 0.27), Color(0.37, 0.27, 0.20), Color(0.31, 0.30, 0.27)][hanger_index]))
		# 9. Folded fabric bolts form a low counter display.
		for bolt_index in range(3):
			_add_facade_box(self, Vector3(0.62, 0.18, 0.34), at + Vector3(2.75 + float(bolt_index) * 0.72, 0.90, -4.40), _facade_material([Color(0.38, 0.22, 0.20), Color(0.27, 0.31, 0.32), Color(0.58, 0.48, 0.34)][bolt_index]))
	# 10. A shared brass display rail visually ties the individual window exhibits together.
	_add_facade_box(self, Vector3(0.08, 1.88, 0.08), at + Vector3(0, 1.62, -4.50), display_brass)

	_add_bell_street_shop_roofline(at, posmod(int(abs(at.x / 18.0)), 3))

	var sign := Label3D.new()
	sign.text = sign_text
	sign.position = at + Vector3(0, 4.15, -4.12)
	sign.font_size = 28
	sign.modulate = Color(0.95, 0.84, 0.64)
	sign.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	sign.rotation.y = PI
	add_child(sign)
	var activity_sign := Label3D.new()
	activity_sign.text = "PREPARING FOR THE DAY"
	activity_sign.position = at + Vector3(0, 2.25, -4.16)
	activity_sign.font_size = 16
	activity_sign.modulate = Color(0.76, 0.84, 0.72)
	activity_sign.rotation.y = PI
	add_child(activity_sign)
	storefront_status_labels.append(activity_sign)
	_add_period_wall_lantern(at + Vector3(-5.15, 3.55, -4.35))
	_add_period_wall_lantern(at + Vector3(5.15, 3.55, -4.35))
	_add_world_interactable(target_id, display_name, first_text, repeat_text, Vector3(at.x, 0, at.z - 4.7), "E  BROWSE")

func _add_bell_street_shop_roofline(at: Vector3, variant: int) -> void:
	# M078: a shared roofline kit gives the three Bell Street shops individual
	# mid-century silhouettes while keeping every addition visual-only.
	var limestone := _facade_material(Color(0.61, 0.54, 0.43))
	var pale_stone := _facade_material(Color(0.72, 0.65, 0.52))
	var dark_iron := _facade_material(Color(0.13, 0.15, 0.15))
	var brick := _facade_material(Color(0.35, 0.22, 0.17))
	var brass := _facade_material(Color(0.67, 0.50, 0.27))
	var roof_y := 9.12
	# 1. Continuous coping course and 2. projecting cornice define the roof edge.
	_add_facade_box(self, Vector3(12.28, 0.16, 8.22), at + Vector3(0, roof_y, 0), pale_stone)
	_add_facade_box(self, Vector3(12.48, 0.10, 8.38), at + Vector3(0, roof_y - 0.18, 0), limestone)
	# 3. A raised central parapet creates a distinct silhouette for each shop.
	if variant == 0:
		_add_facade_box(self, Vector3(5.1, 0.72, 0.48), at + Vector3(0, roof_y + 0.40, -3.72), brick)
		_add_facade_box(self, Vector3(5.35, 0.12, 0.58), at + Vector3(0, roof_y + 0.82, -3.72), brass)
	elif variant == 1:
		for step in range(3):
			var step_width: float = 6.8 - float(step) * 1.25
			_add_facade_box(self, Vector3(step_width, 0.18, 0.50), at + Vector3(0, roof_y + 0.12 + float(step) * 0.18, -3.72), limestone)
	else:
		for side in [-1.0, 1.0]:
			_add_facade_box(self, Vector3(1.35, 0.88, 0.58), at + Vector3(side * 4.05, roof_y + 0.45, -3.68), brick)
			_add_facade_box(self, Vector3(1.52, 0.12, 0.68), at + Vector3(side * 4.05, roof_y + 0.94, -3.68), brass)
	# 4–5. Paired brick chimney stacks and separate stone rain caps.
	for chimney_side in [-1.0, 1.0]:
		var chimney_x: float = chimney_side * (3.75 if variant == 1 else 4.55)
		_add_facade_box(self, Vector3(0.58, 1.20, 0.62), at + Vector3(chimney_x, roof_y + 0.62, 2.35), brick)
		_add_facade_box(self, Vector3(0.76, 0.14, 0.78), at + Vector3(chimney_x, roof_y + 1.29, 2.35), pale_stone)
	# 6. Two low-profile roof ventilators avoid adding lights or simulation.
	for vent_side in [-1.0, 1.0]:
		var vent := MeshInstance3D.new()
		var vent_mesh := CylinderMesh.new()
		vent_mesh.top_radius = 0.18
		vent_mesh.bottom_radius = 0.28
		vent_mesh.height = 0.42
		vent_mesh.radial_segments = 8
		vent.mesh = vent_mesh
		vent.position = at + Vector3(vent_side * 2.55, roof_y + 0.25, 1.15)
		vent.material_override = dark_iron
		add_child(vent)
	# 7. A raised roof access hatch and 8. its brass pull plate add service detail.
	_add_facade_box(self, Vector3(1.12, 0.18, 1.35), at + Vector3(0, roof_y + 0.12, 0.75), dark_iron)
	_add_facade_box(self, Vector3(0.18, 0.08, 0.12), at + Vector3(0.38, roof_y + 0.25, 0.75), brass)
	# 9. Corner roof piers and 10. a small central finial finish the skyline.
	for pier_side in [-1.0, 1.0]:
		_add_facade_box(self, Vector3(0.42, 0.56, 0.48), at + Vector3(pier_side * 5.62, roof_y + 0.28, -3.75), limestone)
	var finial := MeshInstance3D.new()
	var finial_mesh := SphereMesh.new()
	finial_mesh.radius = 0.20
	finial_mesh.height = 0.42
	finial.mesh = finial_mesh
	finial.position = at + Vector3(0, roof_y + 1.12, -3.72)
	finial.material_override = brass
	add_child(finial)


func _add_period_wall_lantern(at: Vector3) -> void:
	# Small wall-mounted metal lantern; emissive glass avoids adding more real-time lights.
	var metal := _facade_material(Color(0.12, 0.13, 0.13))
	var glass := _facade_material(Color(0.78, 0.58, 0.31))
	glass.emission_enabled = true
	glass.emission = Color(0.72, 0.34, 0.12)
	glass.emission_energy_multiplier = 0.55
	_add_facade_box(self, Vector3(0.12, 0.34, 0.12), at + Vector3(0, -0.20, 0.04), metal)
	_add_facade_box(self, Vector3(0.42, 0.10, 0.26), at + Vector3(0, -0.38, -0.02), metal)
	_add_facade_box(self, Vector3(0.24, 0.34, 0.20), at + Vector3(0, -0.72, -0.02), glass)
	_add_facade_box(self, Vector3(0.34, 0.08, 0.28), at + Vector3(0, -0.91, -0.02), metal)
	_add_facade_box(self, Vector3(0.34, 0.08, 0.28), at + Vector3(0, -0.52, -0.02), metal)



func _build_bell_street_shop_identity_pass() -> void:
	# M082: finish the three original Bell Street entrances with a shared period identity kit.
	# Every element is shallow, deterministic presentation geometry; no collision or gameplay state changes.
	var stone := _facade_material(Color(0.62, 0.55, 0.44))
	var pale_stone := _facade_material(Color(0.76, 0.68, 0.54))
	var brass := _facade_material(Color(0.68, 0.51, 0.27))
	var dark_iron := _facade_material(Color(0.12, 0.14, 0.15))
	var dark_glass := _facade_material(Color(0.10, 0.18, 0.20))
	var shop_specs := [
		[-18.0, "GROCERY", "08-21", Color(0.50, 0.31, 0.18)],
		[0.0, "BOOKS", "09-20", Color(0.26, 0.37, 0.40)],
		[18.0, "TAILOR", "08-18", Color(0.43, 0.29, 0.31)]
	]
	for spec in shop_specs:
		var shop_x: float = float(spec[0])
		var trade_name: String = String(spec[1])
		var hours_text: String = String(spec[2])
		var enamel: Color = spec[3]
		var front_z := 42.42
		# 1. Paired limestone door jambs establish a deliberate entrance opening.
		for side in [-1.0, 1.0]:
			_add_streetscape_box(Vector3(shop_x + side * 1.12, 1.18, front_z), Vector3(0.18, 2.36, 0.20), stone.albedo_color)
			_add_streetscape_box(Vector3(shop_x + side * 1.12, 2.38, front_z - 0.04), Vector3(0.34, 0.16, 0.30), pale_stone.albedo_color)
		# 2. A continuous projecting lintel and 3. recessed glazed transom.
		_add_streetscape_box(Vector3(shop_x, 2.42, front_z), Vector3(2.42, 0.18, 0.24), pale_stone.albedo_color)
		_add_streetscape_box(Vector3(shop_x, 2.16, front_z - 0.045), Vector3(1.72, 0.30, 0.035), dark_glass.albedo_color)
		# 4. Brass transom muntins split the glass into three period panes.
		for mullion_x in [-0.29, 0.29]:
			_add_streetscape_box(Vector3(shop_x + mullion_x, 2.16, front_z - 0.075), Vector3(0.035, 0.28, 0.035), brass.albedo_color)
		# 5. A vertical brass pull and 6. a dark kick plate articulate the entrance leaf.
		_add_streetscape_box(Vector3(shop_x + 0.72, 1.18, front_z - 0.09), Vector3(0.055, 0.52, 0.055), brass.albedo_color)
		_add_streetscape_box(Vector3(shop_x, 0.22, front_z - 0.085), Vector3(1.70, 0.30, 0.045), dark_iron.albedo_color)
		# 7. Enamel number plaque and 8. compact opening-hours plaque sit beside the handle.
		_add_streetscape_box(Vector3(shop_x - 0.76, 1.72, front_z - 0.10), Vector3(0.34, 0.28, 0.045), enamel)
		var number_label := Label3D.new()
		number_label.text = str(int(shop_x + 24.0))
		number_label.position = Vector3(shop_x - 0.76, 1.70, front_z - 0.14)
		number_label.font_size = 14
		number_label.modulate = Color(0.97, 0.89, 0.72)
		number_label.rotation.y = PI
		add_child(number_label)
		_add_streetscape_box(Vector3(shop_x + 0.72, 1.72, front_z - 0.10), Vector3(0.58, 0.28, 0.045), dark_iron.albedo_color)
		var hours_label := Label3D.new()
		hours_label.text = hours_text
		hours_label.position = Vector3(shop_x + 0.72, 1.70, front_z - 0.14)
		hours_label.font_size = 11
		hours_label.modulate = Color(0.94, 0.86, 0.68)
		hours_label.rotation.y = PI
		add_child(hours_label)
		# 9. A small enamel trade crest gives each entrance a distinct colour identity.
		var crest := MeshInstance3D.new()
		var crest_mesh := CylinderMesh.new()
		crest_mesh.top_radius = 0.19
		crest_mesh.bottom_radius = 0.19
		crest_mesh.height = 0.07
		crest_mesh.radial_segments = 16
		crest.mesh = crest_mesh
		crest.position = Vector3(shop_x, 2.86, front_z - 0.11)
		crest.rotation_degrees.x = 90.0
		crest.material_override = _facade_material(enamel)
		add_child(crest)
		# 10. A brass caption rail anchors the lower display glazing without hiding merchandise.
		_add_streetscape_box(Vector3(shop_x, 0.42, 42.48), Vector3(3.15, 0.10, 0.08), brass.albedo_color)
		var caption := Label3D.new()
		caption.text = trade_name + "  •  EST. 1932"
		caption.position = Vector3(shop_x, 0.48, 42.39)
		caption.font_size = 10
		caption.modulate = Color(0.86, 0.78, 0.63)
		caption.rotation.y = PI
		add_child(caption)


func _build_bell_street_door_leaf_pass() -> void:
	# M083: add recognisable period timber door leaves behind the M082 entrance hardware.
	# Shallow presentation geometry only; all existing interaction points remain unchanged.
	var oak := Color(0.19, 0.12, 0.085)
	var oak_light := Color(0.29, 0.19, 0.12)
	var shadow := Color(0.075, 0.095, 0.095)
	var glass := Color(0.16, 0.25, 0.27)
	var brass := Color(0.70, 0.53, 0.29)
	var brass_dark := Color(0.43, 0.32, 0.18)
	var cream := Color(0.87, 0.80, 0.65)
	var shop_specs := [
		[-18.0, "GROCERY"],
		[0.0, "BOOKS"],
		[18.0, "TAILOR"]
	]
	for spec in shop_specs:
		var shop_x: float = float(spec[0])
		var trade_name: String = String(spec[1])
		var door_z := 42.315
		# 1. Solid stained-oak door leaf sits behind the existing brass pull and kick plate.
		_add_streetscape_box(Vector3(shop_x, 1.12, door_z), Vector3(1.62, 1.92, 0.075), oak)
		# 2. Recessed upper glazed lite, 3. oak perimeter stiles and 4. cross rail.
		_add_streetscape_box(Vector3(shop_x, 1.55, door_z - 0.043), Vector3(0.78, 0.64, 0.025), glass)
		for side in [-1.0, 1.0]:
			_add_streetscape_box(Vector3(shop_x + side * 0.46, 1.55, door_z - 0.065), Vector3(0.075, 0.78, 0.045), oak_light)
		_add_streetscape_box(Vector3(shop_x, 1.55, door_z - 0.065), Vector3(0.88, 0.075, 0.045), oak_light)
	# 5. Paired lower raised panels and 6. their narrow moulded borders.
		for panel_y in [0.55, 1.02]:
			_add_streetscape_box(Vector3(shop_x, panel_y, door_z - 0.047), Vector3(0.78, 0.34, 0.025), shadow)
			for panel_side in [-1.0, 1.0]:
				_add_streetscape_box(Vector3(shop_x + panel_side * 0.405, panel_y, door_z - 0.068), Vector3(0.035, 0.39, 0.035), oak_light)
			for rail_y in [panel_y - 0.19, panel_y + 0.19]:
				_add_streetscape_box(Vector3(shop_x, rail_y, door_z - 0.068), Vector3(0.84, 0.035, 0.035), oak_light)
		# 7. A brass push plate and key escutcheon complement the existing vertical pull.
		_add_streetscape_box(Vector3(shop_x - 0.48, 1.12, door_z - 0.075), Vector3(0.16, 0.46, 0.025), brass_dark)
		var keyhole := MeshInstance3D.new()
		var keyhole_mesh := CylinderMesh.new()
		keyhole_mesh.top_radius = 0.055
		keyhole_mesh.bottom_radius = 0.055
		keyhole_mesh.height = 0.025
		keyhole_mesh.radial_segments = 12
		keyhole.mesh = keyhole_mesh
		keyhole.position = Vector3(shop_x + 0.48, 1.12, door_z - 0.083)
		keyhole.rotation_degrees.x = 90.0
		keyhole.material_override = _facade_material(brass)
		add_child(keyhole)
		# 8. Three visible brass hinge leaves articulate the opening edge.
		for hinge_y in [0.38, 1.12, 1.84]:
			_add_streetscape_box(Vector3(shop_x - 0.79, hinge_y, door_z - 0.078), Vector3(0.11, 0.20, 0.025), brass)
		# 9. A narrow brass threshold strip bridges the stone sill and door leaf.
		_add_streetscape_box(Vector3(shop_x, 0.105, door_z - 0.035), Vector3(1.58, 0.045, 0.16), brass_dark)
		# 10. The glazed upper lite carries a restrained business name, not a new prompt.
		var glass_label := Label3D.new()
		glass_label.text = trade_name
		glass_label.position = Vector3(shop_x, 1.55, door_z - 0.09)
		glass_label.font_size = 9
		glass_label.modulate = cream
		glass_label.rotation.y = PI
		add_child(glass_label)


func _build_bell_street_display_finish_pass() -> void:
	# M084: refine the three shop-window exhibits with small period retail details.
	# Every mesh is decorative, deterministic and non-colliding.
	var oak := Color(0.19, 0.12, 0.08)
	var oak_light := Color(0.34, 0.23, 0.14)
	var brass := Color(0.68, 0.51, 0.27)
	var cream := Color(0.82, 0.75, 0.61)
	var dark := Color(0.10, 0.13, 0.14)
	var grocery_green := Color(0.30, 0.39, 0.23)
	var book_red := Color(0.40, 0.20, 0.15)
	var shop_x_values := [-18.0, 0.0, 18.0]
	for shop_index in range(3):
		var shop_x: float = shop_x_values[shop_index]
		var display_z := 42.58
		# 1. Continuous dark display plinths give the three window bays a common base.
		for side in [-1.0, 1.0]:
			_add_streetscape_box(Vector3(shop_x + side * 3.45, 0.22, display_z), Vector3(5.65, 0.12, 0.16), oak)
			# 2. Brass sill bead and 3. pale stone end returns sharpen the glazing edge.
			_add_streetscape_box(Vector3(shop_x + side * 3.45, 0.34, display_z - 0.025), Vector3(5.72, 0.035, 0.18), brass)
			_add_streetscape_box(Vector3(shop_x + side * 6.15, 1.25, display_z + 0.04), Vector3(0.12, 2.05, 0.18), cream)
		# 4. Fine brass horizontal rails divide the broad shop display into proper panes.
		for rail_y in [0.48, 2.52]:
			_add_streetscape_box(Vector3(shop_x, rail_y, display_z - 0.045), Vector3(11.85, 0.045, 0.06), brass)
		# 5. A small enamel display caption sits below the centre of each window.
		_add_streetscape_box(Vector3(shop_x, 0.62, display_z - 0.075), Vector3(1.55, 0.22, 0.045), dark)
		var caption := Label3D.new()
		caption.text = ["PROVISIONS", "NEW & USED", "MADE TO MEASURE"][shop_index]
		caption.position = Vector3(shop_x, 0.60, display_z - 0.11)
		caption.font_size = 9
		caption.modulate = cream
		caption.rotation.y = PI
		add_child(caption)
	# 6. Grocery: slatted produce-crate faces and a pair of woven-basket silhouettes.
	for crate_x in [-22.4, -20.95, -15.05, -13.6]:
		for slat_y in [0.70, 0.88, 1.06]:
			_add_streetscape_box(Vector3(crate_x, slat_y, 42.50), Vector3(0.82, 0.035, 0.08), oak_light)
	for basket_x in [-16.2, -14.9]:
		var basket := MeshInstance3D.new()
		var basket_mesh := CylinderMesh.new()
		basket_mesh.top_radius = 0.27
		basket_mesh.bottom_radius = 0.22
		basket_mesh.height = 0.34
		basket_mesh.radial_segments = 10
		basket.mesh = basket_mesh
		basket.position = Vector3(basket_x, 0.78, 42.50)
		basket.material_override = _facade_material(grocery_green)
		add_child(basket)
	# 7. Bookshop: an open-book silhouette, brass lectern stem and small title cards.
	_add_streetscape_box(Vector3(-0.95, 1.18, 42.48), Vector3(0.52, 0.045, 0.42), cream)
	_add_streetscape_box(Vector3(-0.95, 1.22, 42.46), Vector3(0.035, 0.08, 0.44), brass)
	_add_streetscape_box(Vector3(0.95, 1.12, 42.49), Vector3(0.42, 0.58, 0.06), book_red)
	_add_streetscape_box(Vector3(0.95, 1.43, 42.45), Vector3(0.46, 0.035, 0.08), brass)
	for card_x in [-4.35, -3.55, -2.75, 1.85, 2.65, 3.45]:
		_add_streetscape_box(Vector3(card_x, 2.08, 42.49), Vector3(0.38, 0.22, 0.045), cream)
	# 8. Tailor: lapel accents, buttons and a shaped plinth finish the window garments.
	for garment_x in [20.7, 21.4, 22.1]:
		_add_streetscape_box(Vector3(garment_x, 1.72, 42.48), Vector3(0.12, 0.42, 0.035), cream)
		_add_streetscape_box(Vector3(garment_x + 0.12, 1.77, 42.45), Vector3(0.045, 0.045, 0.045), brass)
	_add_streetscape_box(Vector3(21.45, 0.66, 42.50), Vector3(2.65, 0.18, 0.52), oak)
	_add_streetscape_box(Vector3(21.45, 0.77, 42.47), Vector3(2.42, 0.045, 0.42), brass)
	# 9. Three compact brass display spot housings add readable highlights without lights.
	for shop_x in shop_x_values:
		for side in [-1.0, 1.0]:
			_add_streetscape_box(Vector3(shop_x + side * 4.0, 2.72, 42.43), Vector3(0.24, 0.10, 0.18), brass)
			_add_streetscape_box(Vector3(shop_x + side * 4.0, 2.64, 42.38), Vector3(0.16, 0.045, 0.10), cream)
	# 10. Brass corner rosettes and a continuous upper bead tie the window assemblies together.
	for shop_x in shop_x_values:
		for side in [-1.0, 1.0]:
			var rosette := MeshInstance3D.new()
			var rosette_mesh := SphereMesh.new()
			rosette_mesh.radius = 0.075
			rosette_mesh.height = 0.12
			rosette.mesh = rosette_mesh
			rosette.position = Vector3(shop_x + side * 5.82, 2.55, 42.43)
			rosette.material_override = _facade_material(brass)
			add_child(rosette)
		_add_streetscape_box(Vector3(shop_x, 2.64, 42.47), Vector3(11.55, 0.035, 0.07), brass)


func _build_bell_street_shop_approach_pass() -> void:
	# M085: finish the public footway immediately outside the three Bell Street shops.
	# Geometry is shallow, deterministic and non-colliding; the bus stop remains clear.
	var paving := Color(0.39, 0.37, 0.33)
	var paving_light := Color(0.49, 0.46, 0.40)
	var joint := Color(0.23, 0.23, 0.21)
	var oak := Color(0.20, 0.13, 0.085)
	var oak_light := Color(0.34, 0.23, 0.14)
	var iron := Color(0.12, 0.14, 0.15)
	var brass := Color(0.68, 0.51, 0.27)
	var cream := Color(0.83, 0.76, 0.62)
	# 1. A continuous stone forecourt links the three shop entrances.
	_add_streetscape_box(Vector3(0, 0.052, 40.65), Vector3(60.0, 0.045, 3.7), paving)
	# 2. Narrow contrasting perimeter bands give the forecourt a deliberate edge.
	for z_edge in [38.82, 42.48]:
		_add_streetscape_box(Vector3(0, 0.079, z_edge), Vector3(60.0, 0.035, 0.09), paving_light)
	for x_edge in [-29.9, 29.9]:
		_add_streetscape_box(Vector3(x_edge, 0.079, 40.65), Vector3(0.09, 0.035, 3.7), paving_light)
	# 3. Repeated paving joints establish a human-scale module along the storefront row.
	for x in range(-28, 29, 2):
		_add_streetscape_box(Vector3(float(x), 0.079, 40.65), Vector3(0.025, 0.018, 3.45), joint)
	for z in [39.75, 41.55]:
		_add_streetscape_box(Vector3(0, 0.079, z), Vector3(59.2, 0.018, 0.025), joint)
	# 4. Individual stone landing pads make each doorway read as a separate threshold.
	for shop_x in [-18.0, 0.0, 18.0]:
		_add_streetscape_box(Vector3(shop_x, 0.092, 41.75), Vector3(2.25, 0.045, 1.05), paving_light)
		# 5. A slim brass nosing marks the front edge of each landing.
		_add_streetscape_box(Vector3(shop_x, 0.125, 41.20), Vector3(2.12, 0.025, 0.055), brass)
	# 6. Three dark-oak A-frame boards add a period retail cue without blocking the doors.
	var board_xs := [-24.8, -6.8, 24.8]
	var board_texts := ["FRESH PRODUCE", "BOOKS & MAPS", "REPAIRS & FITTINGS"]
	for board_index in range(3):
		var board_x: float = board_xs[board_index]
		_add_streetscape_box(Vector3(board_x, 0.68, 40.20), Vector3(1.05, 0.82, 0.10), oak)
		# 7. Brass inset rails and a pale chalk panel frame the hand-written message.
		_add_streetscape_box(Vector3(board_x, 0.69, 40.135), Vector3(0.88, 0.62, 0.035), cream)
		for side in [-1.0, 1.0]:
			_add_streetscape_box(Vector3(board_x + side * 0.52, 0.43, 40.23), Vector3(0.075, 0.86, 0.075), oak_light)
			_add_streetscape_box(Vector3(board_x + side * 0.43, 0.20, 40.22), Vector3(0.30, 0.06, 0.34), iron)
		var board_label := Label3D.new()
		board_label.text = board_texts[board_index]
		board_label.position = Vector3(board_x, 0.70, 40.105)
		board_label.font_size = 10
		board_label.modulate = Color(0.25, 0.24, 0.20)
		board_label.rotation.y = PI
		add_child(board_label)
	# 8. A compact iron newspaper rack sits at the far end of the public footway.
	_add_streetscape_box(Vector3(-28.2, 0.52, 41.20), Vector3(0.72, 0.95, 0.48), iron)
	_add_streetscape_box(Vector3(-28.2, 1.03, 40.94), Vector3(0.78, 0.10, 0.54), brass)
	for paper_index in range(3):
		_add_streetscape_box(Vector3(-28.43 + float(paper_index) * 0.22, 0.70, 40.91), Vector3(0.16, 0.46, 0.035), cream)
	# 9. A brass-rimmed umbrella stand adds a small everyday shopfront prop near the tailor.
	var umbrella_stand := MeshInstance3D.new()
	var stand_mesh := CylinderMesh.new()
	stand_mesh.top_radius = 0.20
	stand_mesh.bottom_radius = 0.25
	stand_mesh.height = 0.52
	stand_mesh.radial_segments = 10
	umbrella_stand.mesh = stand_mesh
	umbrella_stand.position = Vector3(28.0, 0.30, 41.55)
	umbrella_stand.material_override = _facade_material(oak)
	add_child(umbrella_stand)
	_add_streetscape_box(Vector3(28.0, 0.55, 41.55), Vector3(0.48, 0.045, 0.48), brass)
	for umbrella_index in range(3):
		var umbrella := MeshInstance3D.new()
		var umbrella_mesh := CylinderMesh.new()
		umbrella_mesh.top_radius = 0.018
		umbrella_mesh.bottom_radius = 0.018
		umbrella_mesh.height = 0.78
		umbrella.mesh = umbrella_mesh
		umbrella.position = Vector3(27.86 + float(umbrella_index) * 0.14, 0.93, 41.55)
		umbrella.material_override = _facade_material([Color(0.28,0.34,0.36), Color(0.48,0.24,0.17), Color(0.36,0.39,0.27)][umbrella_index])
		add_child(umbrella)
	# 10. Paired cast-iron bollards terminate the shop row at its outer corners.
	for bollard_x in [-31.0, 31.0]:
		_add_streetscape_box(Vector3(bollard_x, 0.38, 40.65), Vector3(0.20, 0.72, 0.20), iron)
		_add_streetscape_box(Vector3(bollard_x, 0.76, 40.65), Vector3(0.27, 0.08, 0.27), brass)


func _build_clock_landmark() -> void:
	var base := MeshInstance3D.new()
	var base_mesh := BoxMesh.new()
	base_mesh.size = Vector3(3.2, 0.7, 3.2)
	base.mesh = base_mesh
	base.position = Vector3(34, 0.35, 47)
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.39, 0.37, 0.33)
	base.material_override = stone
	add_child(base)
	var tower := MeshInstance3D.new()
	var tower_mesh := CylinderMesh.new()
	tower_mesh.top_radius = 0.85
	tower_mesh.bottom_radius = 1.15
	tower_mesh.height = 5.8
	tower.mesh = tower_mesh
	tower.position = Vector3(34, 3.55, 47)
	tower.material_override = stone
	add_child(tower)
	var clock_face := MeshInstance3D.new()
	var face_mesh := CylinderMesh.new()
	face_mesh.top_radius = 0.66
	face_mesh.bottom_radius = 0.66
	face_mesh.height = 0.12
	clock_face.mesh = face_mesh
	clock_face.position = Vector3(34, 5.2, 45.82)
	clock_face.rotation_degrees.x = -90
	var face_material := StandardMaterial3D.new()
	face_material.albedo_color = Color(0.83, 0.77, 0.63)
	clock_face.material_override = face_material
	add_child(clock_face)
	var title := Label3D.new()
	title.text = "BELL STREET"
	title.position = Vector3(34, 6.5, 45.8)
	title.font_size = 26
	title.modulate = Color(0.95, 0.84, 0.64)
	title.rotation.y = PI
	add_child(title)
	_add_world_interactable("landmark_clock", "Bell Street Clock", "The old neighborhood clock was donated by local shopkeepers. Its hands have been five minutes slow for as long as anyone can remember.", "The clock still keeps its familiar five-minute delay. People use it as a meeting point anyway.", Vector3(34, 0, 42.4), "E  INSPECT")

func _add_world_interactable(target_id: String, display_name: String, first_text: String, repeat_text: String, at: Vector3, prompt: String) -> void:
	var item := StaticBody3D.new()
	item.set_script(WORLD_INTERACTABLE_SCRIPT)
	item.set("target_id", target_id)
	item.set("display_name", display_name)
	item.set("first_text", first_text)
	item.set("repeat_text", repeat_text)
	item.set("prompt_text", prompt)
	item.position = at
	add_child(item)
	story_interactable_registry[target_id] = {
		"node": item,
		"first_text": first_text,
		"repeat_text": repeat_text
	}
	item.interacted.connect(_on_world_interaction)

func _build_ambience() -> void:
	var ambience := AMBIENCE_SCRIPT.new()
	add_child(ambience)
	var day_night := preload("res://scripts/day_night_controller.gd").new()
	day_night.name = "DayNightController"
	add_child(day_night)
	day_night.set_time_minutes(world_minutes)
	day_night_controller = day_night

func _build_npcs() -> void:
	_add_npc("Nico Bellini", "nico", "The neighborhood board has a notice about a community clean-up. Take a look and come tell me what it says.", Vector3(0, 0, 4))
	_add_npc("Rosa Moretti", "rosa", "I keep notes on everyone who comes through this neighborhood. Old habits.", Vector3(5, 0, 0))
	_add_npc("Eddie Walsh", "eddie", "The diner stays busy when the weather turns. People like a warm place to talk.", Vector3(-5, 0, 0))

func _add_npc(person_name: String, character_id: String, greeting: String, at: Vector3) -> StaticBody3D:
	var npc := StaticBody3D.new()
	npc.set_script(NPC_SCRIPT)
	npc.set("character_name", person_name)
	npc.set("character_id", character_id)
	npc.set("greeting", greeting)
	npc.position = at
	add_child(npc)
	npc.interacted.connect(_on_world_interaction)
	return npc

func _build_pedestrians() -> void:
	_add_pedestrian("Marta Klein", "pedestrian_marta", Color(0.31, 0.38, 0.43), PackedVector3Array([
		Vector3(-36, 0, -7.5), Vector3(-18, 0, -7.5), Vector3(2, 0, -7.5), Vector3(22, 0, -7.5)
	]))
	_add_pedestrian("Jonas Reed", "pedestrian_jonas", Color(0.43, 0.32, 0.24), PackedVector3Array([
		Vector3(24, 0, 9.5), Vector3(5, 0, 9.5), Vector3(-15, 0, 9.5), Vector3(-35, 0, 9.5)
	]))
	_add_pedestrian("Peter Novak", "pedestrian_peter", Color(0.34, 0.39, 0.31), PackedVector3Array([
		Vector3(-33, 0, -6.6), Vector3(-12, 0, -6.6), Vector3(9, 0, -6.6), Vector3(30, 0, -6.6)
	]))
	_add_pedestrian("Elsie Ward", "pedestrian_elsie", Color(0.43, 0.34, 0.38), PackedVector3Array([
		Vector3(32, 0, 8.6), Vector3(12, 0, 8.6), Vector3(-8, 0, 8.6), Vector3(-28, 0, 8.6)
	]))
	_add_pedestrian("Arthur Bell", "pedestrian_crossing_arthur", Color(0.38, 0.31, 0.25), PackedVector3Array([
		Vector3(42, 0, 10.5), Vector3(42, 0, 13.5), Vector3(42, 0, 21.5), Vector3(42, 0, 25.0)
	]), PackedInt32Array([2]))
	_add_pedestrian("Nora Finch", "pedestrian_crossing_nora", Color(0.34, 0.37, 0.42), PackedVector3Array([
		Vector3(-40, 0, 25.0), Vector3(-40, 0, 21.5), Vector3(-40, 0, 13.5), Vector3(-40, 0, 10.5)
	]), PackedInt32Array([2]))

func _add_pedestrian(person_name: String, person_id: String, clothing_color: Color, route: PackedVector3Array, crossing_indices: PackedInt32Array = PackedInt32Array()) -> void:
	var pedestrian := CharacterBody3D.new()
	pedestrian.set_script(PEDESTRIAN_SCRIPT)
	pedestrian.set("character_name", person_name)
	pedestrian.set("character_id", person_id)
	pedestrian.set("body_color", clothing_color)
	pedestrian.set("route", route)
	pedestrian.set("crossing_waypoint_indices", crossing_indices)
	add_child(pedestrian)
	pedestrian.interacted.connect(_on_world_interaction)

func _build_noticeboard() -> void:
	var board := StaticBody3D.new()
	board.set_script(NOTICEBOARD_SCRIPT)
	board.position = Vector3(0, 0, -5)
	add_child(board)
	board.interacted.connect(_on_world_interaction)

func _build_vehicle(player_ref: CharacterBody3D) -> void:
	var car := CharacterBody3D.new()
	car.set_script(VEHICLE_SCRIPT)
	car.position = Vector3(8, 0, 8)
	add_child(car)
	car.setup(player_ref)
	active_vehicle = car
	car.vehicle_message.connect(_show_dialogue)
	car.vehicle_status_changed.connect(_on_vehicle_status_changed)

func _build_interior(player_ref: CharacterBody3D) -> void:
	_add_room_box(Vector3(45, -0.2, 0), Vector3(12, 0.4, 10), Color(0.22, 0.19, 0.16))
	_add_interior_architecture_kit(Vector3(45, 0, 0), 12.0, 10.0, Color(0.38, 0.13, 0.075))
	_add_interior_finish(Vector3(45, 0, 0), 12.0, 10.0, Color(0.38, 0.13, 0.075))
	_add_room_box(Vector3(45, 2.0, -5), Vector3(12, 4, 0.3), Color(0.35, 0.29, 0.23))
	_add_room_box(Vector3(39, 2.0, 0), Vector3(0.3, 4, 10), Color(0.35, 0.29, 0.23))
	_add_room_box(Vector3(51, 2.0, 0), Vector3(0.3, 4, 10), Color(0.35, 0.29, 0.23))
	_add_room_box(Vector3(45, 2.0, 5), Vector3(12, 4, 0.3), Color(0.35, 0.29, 0.23))
	_add_room_box(Vector3(42.5, 0.75, -1.5), Vector3(3.5, 1.5, 1.1), Color(0.27, 0.18, 0.12))
	_add_room_box(Vector3(47.5, 0.55, 1.0), Vector3(2.0, 1.1, 1.0), Color(0.29, 0.22, 0.16))
	_add_room_box(Vector3(44.0, 0.5, 2.3), Vector3(1.0, 1.0, 1.0), Color(0.29, 0.22, 0.16))
	_add_room_box(Vector3(48.0, 0.5, -2.6), Vector3(1.0, 1.0, 1.0), Color(0.29, 0.22, 0.16))
	# Diner booths, table tops, counter details and warm practical lighting.
	for booth_x in [41.5, 48.5]:
		_add_room_box(Vector3(booth_x, 0.62, -1.6), Vector3(2.2, 1.1, 0.42), Color(0.36,0.12,0.09))
		_add_room_box(Vector3(booth_x, 0.95, -2.65), Vector3(2.2, 0.16, 0.42), Color(0.31,0.18,0.12))
		_add_room_box(Vector3(booth_x, 0.72, -0.55), Vector3(1.8, 0.12, 0.9), Color(0.34,0.24,0.16))
	_add_room_box(Vector3(45.0, 1.08, 0.2), Vector3(2.4, 0.14, 1.25), Color(0.42,0.31,0.20))
	_add_room_box(Vector3(45.0, 0.72, -3.65), Vector3(5.0, 0.22, 0.7), Color(0.20,0.13,0.09))
	_add_room_box(Vector3(45.0, 1.0, -4.65), Vector3(4.0, 1.0, 0.12), Color(0.12,0.18,0.18))
	var menu := Label3D.new()
	menu.text = "COFFEE  |  PIE  |  SOUP  |  DAILY SPECIAL"
	menu.position = Vector3(45,2.45,-4.55)
	menu.font_size = 18
	menu.modulate = Color(0.94,0.83,0.63)
	menu.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(menu)
	var diner_light := OmniLight3D.new()
	diner_light.position = Vector3(45,3.35,0)
	diner_light.light_color = Color(1.0,0.73,0.48)
	diner_light.light_energy = 0.65
	diner_light.omni_range = 10.0
	diner_light.shadow_enabled = false
	add_child(diner_light)
	var entrance := StaticBody3D.new()
	entrance.set_script(INTERIOR_PORTAL_SCRIPT)
	entrance.portal_name = "the neighborhood diner"
	entrance.target_id = "diner_entrance"
	entrance.destination_position = Vector3(45, 1.2, 2.0)
	entrance.destination_rotation_y = PI
	entrance.position = Vector3(12, 0, -8)
	add_child(entrance)
	entrance.setup(player_ref)
	entrance.interacted.connect(_on_world_interaction)
	var exit_portal := StaticBody3D.new()
	exit_portal.set_script(INTERIOR_PORTAL_SCRIPT)
	exit_portal.portal_name = "the street"
	exit_portal.target_id = "diner_exit"
	exit_portal.destination_position = Vector3(12, 1.2, -5.5)
	exit_portal.destination_rotation_y = 0.0
	exit_portal.position = Vector3(45, 0, 3.6)
	add_child(exit_portal)
	exit_portal.setup(player_ref)
	exit_portal.interacted.connect(_on_world_interaction)
	var interior_sign := Label3D.new()
	interior_sign.text = "THE NEIGHBORHOOD DINER"
	interior_sign.position = Vector3(45, 3.1, -4.7)
	interior_sign.font_size = 30
	interior_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(interior_sign)


func _build_shop_interiors(player_ref: CharacterBody3D) -> void:
	_build_shop_room("Bell Street Grocery", Vector3(-18, -18, 47), player_ref, "bread", "Fresh Bread", 5, Color(0.55, 0.36, 0.19), "A warm loaf from the neighborhood bakery. Adds a small reminder of home to your inventory.")
	_build_shop_room("Northline Books", Vector3(0, -18, 47), player_ref, "book", "Bell Street Guidebook", 8, Color(0.28, 0.39, 0.48), "A pocket guide to the district, with notes on its streets and local history.")
	_build_shop_room("Ward & Sons Tailor", Vector3(18, -18, 47), player_ref, "coat", "Wool Overcoat", 15, Color(0.31, 0.25, 0.29), "A neatly folded wool overcoat, made by the Ward family.")

func _build_shop_room(shop_name: String, room_center: Vector3, player_ref: CharacterBody3D, item_id: String, item_name: String, price: int, item_color: Color, item_description: String) -> void:
	var x := room_center.x
	var y := room_center.y
	var z := room_center.z
	_add_room_box(Vector3(x, y - 0.12, z), Vector3(12, 0.24, 10), Color(0.25, 0.22, 0.19))
	_add_interior_finish(Vector3(x, y, z), 12.0, 10.0, item_color)
	_add_room_box(Vector3(x, y + 2.0, z + 5.0), Vector3(12, 4, 0.25), Color(0.34, 0.29, 0.24))
	_add_room_box(Vector3(x - 6.0, y + 2.0, z), Vector3(0.25, 4, 10), Color(0.34, 0.29, 0.24))
	_add_room_box(Vector3(x + 6.0, y + 2.0, z), Vector3(0.25, 4, 10), Color(0.34, 0.29, 0.24))
	# The front wall is split to leave a clear doorway.
	_add_room_box(Vector3(x - 3.5, y + 2.0, z - 5.0), Vector3(5, 4, 0.25), Color(0.34, 0.29, 0.24))
	_add_room_box(Vector3(x + 3.5, y + 2.0, z - 5.0), Vector3(5, 4, 0.25), Color(0.34, 0.29, 0.24))
	_add_room_box(Vector3(x, y + 1.0, z + 1.5), Vector3(7.5, 1.0, 1.2), Color(0.28, 0.19, 0.13))
	_add_room_box(Vector3(x - 3.8, y + 0.65, z - 1.0), Vector3(1.2, 1.3, 2.2), Color(0.39, 0.29, 0.19))
	_add_room_box(Vector3(x + 3.8, y + 0.65, z - 1.0), Vector3(1.2, 1.3, 2.2), Color(0.39, 0.29, 0.19))
	# Timber shelving, display plinths and warm ceiling fixtures make the rooms read as shops.
	for shelf_z in [-2.7, 0.0, 2.7]:
		_add_room_box(Vector3(x - 4.9, y + 1.25, z + shelf_z), Vector3(1.5, 2.5, 0.35), Color(0.22,0.15,0.10))
		_add_room_box(Vector3(x + 4.9, y + 1.25, z + shelf_z), Vector3(1.5, 2.5, 0.35), Color(0.22,0.15,0.10))
	for shelf_level in range(3):
		_add_room_box(Vector3(x - 4.9, y + 0.55 + float(shelf_level) * 0.72, z + 0.0), Vector3(1.65,0.08,5.8), Color(0.38,0.27,0.17))
	var shop_light := OmniLight3D.new()
	shop_light.position = Vector3(x,y+3.4,z)
	shop_light.light_color = Color(1.0,0.79,0.56)
	shop_light.light_energy = 0.42
	shop_light.omni_range = 8.0
	shop_light.shadow_enabled = false
	add_child(shop_light)
	var sign := Label3D.new()
	sign.text = shop_name
	sign.position = Vector3(x, y + 3.35, z - 4.55)
	sign.font_size = 26
	sign.modulate = Color(0.96, 0.84, 0.65)
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(sign)
	var entrance := StaticBody3D.new()
	entrance.set_script(INTERIOR_PORTAL_SCRIPT)
	entrance.portal_name = shop_name
	entrance.target_id = "enter_" + item_id
	entrance.destination_position = Vector3(x, -16.8, 44.2)
	entrance.destination_rotation_y = PI
	entrance.position = Vector3(x, 0, 42.2)
	add_child(entrance)
	entrance.setup(player_ref)
	entrance.interacted.connect(_on_world_interaction)
	var exit_portal := StaticBody3D.new()
	exit_portal.set_script(INTERIOR_PORTAL_SCRIPT)
	exit_portal.portal_name = "the street"
	exit_portal.target_id = "exit_" + item_id
	exit_portal.destination_position = Vector3(x, 1.2, 41.0)
	exit_portal.destination_rotation_y = PI
	exit_portal.position = Vector3(x, y, z - 4.2)
	add_child(exit_portal)
	exit_portal.setup(player_ref)
	exit_portal.interacted.connect(_on_world_interaction)
	var item_display := MeshInstance3D.new()
	var item_mesh := BoxMesh.new()
	item_mesh.size = Vector3(0.8, 0.45, 0.55)
	item_display.mesh = item_mesh
	item_display.position = Vector3(x, y + 1.75, z + 0.9)
	var item_material := StandardMaterial3D.new()
	item_material.albedo_color = item_color
	item_display.material_override = item_material
	add_child(item_display)
	var counter := StaticBody3D.new()
	counter.set_script(SHOP_COUNTER_SCRIPT)
	counter.set("item_id", item_id)
	counter.set("item_name", item_name)
	counter.set("item_price", price)
	counter.set("item_description", item_description)
	counter.set("shop_manager", shop_manager)
	counter.position = Vector3(x, y, z + 0.9)
	add_child(counter)
	counter.interacted.connect(_show_dialogue)
	var keeper := StaticBody3D.new()
	keeper.set_script(SHOPKEEPER_SCRIPT)
	keeper.set("keeper_name", shop_name + " proprietor")
	keeper.set("greeting", "Welcome in. Take your time; everything on the counter is listed clearly.")
	keeper.position = Vector3(x, y, z + 3.15)
	add_child(keeper)
	keeper.interacted.connect(_show_dialogue)


func _build_public_square(player_ref: CharacterBody3D) -> void:
	# A small civic square connects the original avenue to a new public reading room.
	_add_flat_surface(Vector3(48, 0.045, -22), Vector2(28, 20), Color(0.29, 0.27, 0.23))
	# Perimeter bands and fine paving joints make the civic square read as laid stone.
	var paving_joint := Color(0.20, 0.19, 0.17)
	for x in range(36, 61, 4):
		_add_flat_surface(Vector3(float(x), 0.058, -22), Vector2(0.07, 18.5), paving_joint)
	for z in range(-30, -13, 4):
		_add_flat_surface(Vector3(48, 0.059, float(z)), Vector2(26.5, 0.07), paving_joint)
	_add_flat_surface(Vector3(48, 0.062, -31.2), Vector2(27.0, 0.22), Color(0.48, 0.42, 0.32))
	_add_flat_surface(Vector3(48, 0.062, -12.8), Vector2(27.0, 0.22), Color(0.48, 0.42, 0.32))
	_add_planter(Vector3(35.5, 0, -16.0))
	_add_planter(Vector3(60.5, 0, -16.0))
	_add_period_wall_lantern(Vector3(50, 4.0, -45.3))
	_add_flat_surface(Vector3(48, 0.06, -32), Vector2(18, 2.0), Color(0.38, 0.34, 0.28))
	_add_bench(Vector3(39, 0, -18))
	_add_bench(Vector3(57, 0, -18))
	_add_streetlamp(Vector3(36, 0, -28))
	_add_streetlamp(Vector3(60, 0, -28))
	_add_building(Vector3(50, 0, -39), Vector3(18, 9, 12))
	var civic_trim := StandardMaterial3D.new()
	civic_trim.albedo_color = Color(0.25, 0.31, 0.32)
	var civic_sign := Label3D.new()
	civic_sign.text = "BELL STREET PUBLIC READING ROOM"
	civic_sign.position = Vector3(50, 4.0, -45.15)
	civic_sign.font_size = 24
	civic_sign.modulate = Color(0.95, 0.84, 0.65)
	civic_sign.rotation.y = PI
	add_child(civic_sign)
	for side in [-1.0, 1.0]:
		var window := MeshInstance3D.new()
		var window_mesh := BoxMesh.new()
		window_mesh.size = Vector3(3.8, 2.4, 0.12)
		window.mesh = window_mesh
		window.position = Vector3(50 + side * 5.1, 1.8, -45.12)
		var glass := StandardMaterial3D.new()
		glass.albedo_color = Color(0.12, 0.20, 0.22)
		window.material_override = glass
		add_child(window)
	var entrance := StaticBody3D.new()
	entrance.set_script(INTERIOR_PORTAL_SCRIPT)
	entrance.portal_name = "the Bell Street Public Reading Room"
	entrance.target_id = "enter_reading_room"
	entrance.destination_position = Vector3(50, -16.8, -43.2)
	entrance.destination_rotation_y = PI
	entrance.position = Vector3(50, 0, -45.5)
	add_child(entrance)
	entrance.setup(player_ref)
	entrance.interacted.connect(_on_world_interaction)
	_add_world_interactable("public_square_notice", "Public square notice case", "The notice case lists the reading room hours, a neighborhood book exchange, and the next community meeting.", "The latest notice invites residents to leave a book for someone else to discover.", Vector3(42, 0, -18.5), "E  READ")
	_build_reading_room(player_ref)


func _build_bell_street_civic_square_fountain_pass() -> void:
	# M086: a restrained civic fountain gives the public square a clear focal point.
	# Every element is visual-only; the square's paths and existing interactions stay open.
	var stone := _facade_material(Color(0.53, 0.49, 0.41))
	var pale_stone := _facade_material(Color(0.69, 0.63, 0.52))
	var dark_stone := _facade_material(Color(0.25, 0.27, 0.26))
	var brass := _facade_material(Color(0.58, 0.43, 0.23))
	var water := StandardMaterial3D.new()
	water.albedo_color = Color(0.16, 0.27, 0.29, 0.88)
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.roughness = 0.28
	var center := Vector3(48.0, 0.0, -24.0)
	# 1. Low octagonal basin plinth.
	var base := MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 2.05
	base_mesh.bottom_radius = 2.18
	base_mesh.height = 0.34
	base_mesh.radial_segments = 8
	base.mesh = base_mesh
	base.position = center + Vector3(0, 0.20, 0)
	base.material_override = stone
	add_child(base)
	# 2. Pale cap course gives the basin a crisp, readable silhouette.
	var cap := MeshInstance3D.new()
	var cap_mesh := CylinderMesh.new()
	cap_mesh.top_radius = 2.10
	cap_mesh.bottom_radius = 2.10
	cap_mesh.height = 0.16
	cap_mesh.radial_segments = 8
	cap.mesh = cap_mesh
	cap.position = center + Vector3(0, 0.43, 0)
	cap.material_override = pale_stone
	add_child(cap)
	# 3. Recessed dark inner bowl.
	var bowl := MeshInstance3D.new()
	var bowl_mesh := CylinderMesh.new()
	bowl_mesh.top_radius = 1.78
	bowl_mesh.bottom_radius = 1.60
	bowl_mesh.height = 0.12
	bowl_mesh.radial_segments = 8
	bowl.mesh = bowl_mesh
	bowl.position = center + Vector3(0, 0.48, 0)
	bowl.material_override = dark_stone
	add_child(bowl)
	# 4. Still water surface, kept flat to avoid particle and transparency costs.
	var water_surface := MeshInstance3D.new()
	var water_mesh := CylinderMesh.new()
	water_mesh.top_radius = 1.48
	water_mesh.bottom_radius = 1.48
	water_mesh.height = 0.025
	water_mesh.radial_segments = 24
	water_surface.mesh = water_mesh
	water_surface.position = center + Vector3(0, 0.56, 0)
	water_surface.material_override = water
	add_child(water_surface)
	# 5. Brass inner rim.
	var rim := MeshInstance3D.new()
	var rim_mesh := TorusMesh.new()
	rim_mesh.inner_radius = 1.53
	rim_mesh.outer_radius = 1.60
	rim.mesh = rim_mesh
	rim.position = center + Vector3(0, 0.57, 0)
	rim.material_override = brass
	add_child(rim)
	# 6. Stepped central pedestal.
	var pedestal := MeshInstance3D.new()
	var pedestal_mesh := CylinderMesh.new()
	pedestal_mesh.top_radius = 0.38
	pedestal_mesh.bottom_radius = 0.56
	pedestal_mesh.height = 0.92
	pedestal_mesh.radial_segments = 8
	pedestal.mesh = pedestal_mesh
	pedestal.position = center + Vector3(0, 1.02, 0)
	pedestal.material_override = pale_stone
	add_child(pedestal)
	# 7. Small upper bowl and 8. brass finial.
	var upper_bowl := MeshInstance3D.new()
	var upper_mesh := CylinderMesh.new()
	upper_mesh.top_radius = 0.55
	upper_mesh.bottom_radius = 0.22
	upper_mesh.height = 0.24
	upper_mesh.radial_segments = 8
	upper_bowl.mesh = upper_mesh
	upper_bowl.position = center + Vector3(0, 1.58, 0)
	upper_bowl.material_override = stone
	add_child(upper_bowl)
	var finial := MeshInstance3D.new()
	var finial_mesh := SphereMesh.new()
	finial_mesh.radius = 0.16
	finial_mesh.height = 0.32
	finial.mesh = finial_mesh
	finial.position = center + Vector3(0, 1.83, 0)
	finial.material_override = brass
	add_child(finial)
	# 9. Eight shallow radial paving inlays connect the fountain to the square's paving grid.
	for spoke in range(8):
		var angle := TAU * float(spoke) / 8.0
		var inlay := MeshInstance3D.new()
		var inlay_mesh := BoxMesh.new()
		inlay_mesh.size = Vector3(0.075, 0.018, 2.65)
		inlay.mesh = inlay_mesh
		inlay.position = center + Vector3(sin(angle) * 3.25, 0.115, cos(angle) * 3.25)
		inlay.rotation.y = angle
		inlay.material_override = brass
		add_child(inlay)
	# 10. A small enamel dedication tablet faces the reading-room approach.
	var tablet := MeshInstance3D.new()
	var tablet_mesh := BoxMesh.new()
	tablet_mesh.size = Vector3(1.05, 0.48, 0.09)
	tablet.mesh = tablet_mesh
	tablet.position = center + Vector3(0, 0.88, 2.24)
	tablet.material_override = dark_stone
	add_child(tablet)
	var inscription := Label3D.new()
	inscription.text = "BELL SQUARE"
	inscription.position = center + Vector3(0, 0.91, 2.18)
	inscription.font_size = 12
	inscription.modulate = Color(0.91, 0.82, 0.63)
	inscription.rotation.y = PI
	add_child(inscription)





func _build_bell_square_reading_room_side_elevation_pass() -> void:
	# M090: finish the exposed east elevation of the public reading room.
	# The side wall is visible from the square; details remain static and non-colliding.
	var stone := Color(0.61, 0.55, 0.45)
	var pale_stone := Color(0.72, 0.66, 0.54)
	var dark_glass := Color(0.10, 0.17, 0.20)
	var brass := Color(0.58, 0.43, 0.23)
	var iron := Color(0.13, 0.15, 0.15)
	var wall_x := 59.18
	# 1. Continuous dressed-stone plinth along the exposed side elevation.
	_add_streetscape_box(Vector3(wall_x, 0.38, -39.0), Vector3(0.22, 0.52, 11.7), stone)
	# 2. Upper belt course breaks up the otherwise blank masonry plane.
	_add_streetscape_box(Vector3(wall_x, 3.42, -39.0), Vector3(0.18, 0.16, 11.8), pale_stone)
	# 3. Projecting cornice cap gives the side elevation a clear roof termination.
	_add_streetscape_box(Vector3(wall_x, 8.72, -39.0), Vector3(0.34, 0.24, 12.1), pale_stone)
	# 4. Three framed side windows establish a regular civic rhythm.
	for window_z in [-43.0, -39.0, -35.0]:
		_add_streetscape_box(Vector3(wall_x + 0.035, 5.15, window_z), Vector3(0.18, 2.02, 1.42), stone)
		# 5. Recessed dark glazing.
		_add_streetscape_box(Vector3(wall_x + 0.145, 5.18, window_z), Vector3(0.055, 1.62, 1.02), dark_glass)
		# 6. Pale projecting sill.
		_add_streetscape_box(Vector3(wall_x + 0.16, 4.12, window_z), Vector3(0.30, 0.14, 1.58), pale_stone)
		# 7. Brass vertical sash divider.
		_add_streetscape_box(Vector3(wall_x + 0.18, 5.18, window_z), Vector3(0.07, 1.58, 0.055), brass)
		# 8. Brass transom rail.
		_add_streetscape_box(Vector3(wall_x + 0.18, 5.42, window_z), Vector3(0.07, 0.055, 1.02), brass)
	# 9. Cast-iron rainwater downpipe at the rear corner.
	_add_streetscape_box(Vector3(wall_x + 0.13, 4.35, -33.35), Vector3(0.10, 8.1, 0.10), iron)
	# 10. Pipe stand-offs and a stone rain shoe complete the drainage detail.
	for bracket_y in [0.75, 2.7, 4.7, 6.8, 8.1]:
		_add_streetscape_box(Vector3(wall_x + 0.22, bracket_y, -33.35), Vector3(0.18, 0.075, 0.16), brass)
	_add_streetscape_box(Vector3(wall_x + 0.15, 0.22, -33.35), Vector3(0.28, 0.34, 0.26), stone)


func _build_bell_square_streetscape_finish_pass() -> void:
	# M089: add restrained street furniture and pedestrian-scale wayfinding to Bell Square.
	var iron := Color(0.12, 0.14, 0.15)
	var brass := Color(0.59, 0.44, 0.24)
	var stone := Color(0.52, 0.48, 0.40)
	var enamel := Color(0.15, 0.27, 0.26)
	# 1. Two compact cast-iron litter bins on the outer edge of the square.
	for x_pos in [44.0, 52.0]:
		_add_streetscape_box(Vector3(x_pos, 0.52, -30.1), Vector3(0.62, 0.98, 0.58), iron)
		# 2. Raised lid and 3. brass rim make the bins readable from the footway.
		_add_streetscape_box(Vector3(x_pos, 1.04, -30.1), Vector3(0.70, 0.10, 0.66), Color(0.18, 0.20, 0.20))
		_add_streetscape_box(Vector3(x_pos, 0.91, -29.79), Vector3(0.36, 0.045, 0.025), brass)
		# 4. Small enamel civic mark on the front face.
		_add_streetscape_box(Vector3(x_pos, 0.55, -29.795), Vector3(0.28, 0.20, 0.025), enamel)
	# 5. Four low stone bollards define the square's north approach without blocking it.
	for x_pos in [37.0, 41.0, 55.0, 59.0]:
		var bollard := MeshInstance3D.new()
		var bollard_mesh := CylinderMesh.new()
		bollard_mesh.top_radius = 0.16
		bollard_mesh.bottom_radius = 0.22
		bollard_mesh.height = 0.72
		bollard_mesh.radial_segments = 8
		bollard.mesh = bollard_mesh
		bollard.position = Vector3(x_pos, 0.36, -31.0)
		bollard.material_override = _facade_material(stone)
		add_child(bollard)
		# 6. Brass cap studs finish each bollard.
		_add_streetscape_box(Vector3(x_pos, 0.73, -31.0), Vector3(0.20, 0.045, 0.20), brass)
	# 7. A three-loop iron bicycle stand provides a practical public amenity.
	for x_pos in [53.0, 53.8, 54.6]:
		var hoop := MeshInstance3D.new()
		var hoop_mesh := TorusMesh.new()
		hoop_mesh.inner_radius = 0.25
		hoop_mesh.outer_radius = 0.31
		hoop.mesh = hoop_mesh
		hoop.position = Vector3(x_pos, 0.48, -13.7)
		hoop.rotation.x = PI * 0.5
		hoop.material_override = _facade_material(iron)
		add_child(hoop)
	# 8. Low stone wayfinding slab at the south-east approach.
	_add_streetscape_box(Vector3(59.0, 0.13, -14.0), Vector3(1.65, 0.18, 0.78), stone)
	# 9. Enamel direction panel and 10. brass title strip identify the public reading room.
	_add_streetscape_box(Vector3(59.0, 0.34, -14.0), Vector3(1.40, 0.28, 0.055), enamel)
	_add_streetscape_box(Vector3(59.0, 0.51, -14.0), Vector3(1.40, 0.045, 0.06), brass)
	var wayfinding := Label3D.new()
	wayfinding.text = "READING ROOM  >"
	wayfinding.position = Vector3(59.0, 0.34, -13.965)
	wayfinding.font_size = 10
	wayfinding.pixel_size = 0.006
	wayfinding.modulate = Color(0.94, 0.87, 0.70)
	wayfinding.rotation.y = PI
	add_child(wayfinding)


func _build_bell_square_community_civic_furniture_pass() -> void:
	# M088: finish the square as a lived-in civic space with period public information furniture.
	var iron := Color(0.12, 0.15, 0.16)
	var enamel := Color(0.16, 0.27, 0.26)
	var brass := Color(0.59, 0.44, 0.24)
	var oak := Color(0.27, 0.17, 0.11)
	var paper := Color(0.76, 0.70, 0.57)
	# 1. Recessed stone foot plinth under the existing public notice location.
	_add_streetscape_box(Vector3(42.0, 0.16, -18.5), Vector3(2.65, 0.24, 0.72), Color(0.48, 0.44, 0.37))
	# 2. Paired cast-iron uprights and 3. the enamel header establish a period notice case.
	for side in [-1.0, 1.0]:
		_add_streetscape_box(Vector3(42.0 + side * 1.18, 1.48, -18.72), Vector3(0.09, 2.55, 0.10), iron)
		_add_streetscape_box(Vector3(42.0 + side * 1.18, 2.78, -18.72), Vector3(0.22, 0.12, 0.22), brass)
	_add_streetscape_box(Vector3(42.0, 2.66, -18.72), Vector3(2.45, 0.34, 0.16), enamel)
	var header := Label3D.new()
	header.text = "BELL SQUARE NOTICES"
	header.position = Vector3(42.0, 2.64, -18.815)
	header.font_size = 16
	header.pixel_size = 0.008
	header.modulate = Color(0.94, 0.86, 0.68)
	header.rotation.y = PI
	add_child(header)
	# 4. Dark case backing and 5. three individually framed paper notices.
	_add_streetscape_box(Vector3(42.0, 1.55, -18.70), Vector3(2.30, 1.72, 0.12), iron)
	for index in range(3):
		var notice_x := 41.28 + float(index) * 0.72
		_add_streetscape_box(Vector3(notice_x, 1.62, -18.79), Vector3(0.62, 1.28, 0.035), paper)
		_add_streetscape_box(Vector3(notice_x, 2.08, -18.815), Vector3(0.48, 0.035, 0.025), enamel)
		for line in range(3):
			_add_streetscape_box(Vector3(notice_x, 1.82 - float(line) * 0.19, -18.815), Vector3(0.46 - float(line) * 0.035, 0.018, 0.025), Color(0.38, 0.34, 0.28))
	# 6. Brass lower rail and 7. a shallow protective canopy.
	_add_streetscape_box(Vector3(42.0, 0.66, -18.78), Vector3(2.42, 0.07, 0.13), brass)
	_add_streetscape_box(Vector3(42.0, 2.94, -18.66), Vector3(2.70, 0.10, 0.48), oak)
	# 8. Small cast-iron book-exchange cabinet on the quiet eastern edge of the square.
	_add_streetscape_box(Vector3(58.0, 0.78, -29.1), Vector3(1.45, 1.55, 0.72), oak)
	_add_streetscape_box(Vector3(58.0, 1.62, -29.1), Vector3(1.55, 0.12, 0.80), iron)
	_add_streetscape_box(Vector3(58.0, 0.88, -28.72), Vector3(1.12, 0.88, 0.055), Color(0.11, 0.14, 0.15))
	var exchange_label := Label3D.new()
	exchange_label.text = "BOOK EXCHANGE"
	exchange_label.position = Vector3(58.0, 1.28, -28.68)
	exchange_label.font_size = 12
	exchange_label.pixel_size = 0.007
	exchange_label.modulate = Color(0.92, 0.84, 0.65)
	exchange_label.rotation.y = PI
	add_child(exchange_label)
	# 9. Brass door pull and 10. a small enamel return-by plaque complete the cabinet.
	_add_streetscape_box(Vector3(58.0, 0.84, -28.665), Vector3(0.12, 0.20, 0.035), brass)
	_add_streetscape_box(Vector3(58.0, 0.39, -28.66), Vector3(0.82, 0.16, 0.035), enamel)
	var return_label := Label3D.new()
	return_label.text = "TAKE ONE / LEAVE ONE"
	return_label.position = Vector3(58.0, 0.38, -28.625)
	return_label.font_size = 8
	return_label.pixel_size = 0.006
	return_label.modulate = Color(0.94, 0.87, 0.70)
	return_label.rotation.y = PI
	add_child(return_label)


func _build_bell_square_fountain_surround_pass() -> void:
	# M087: complete the civic focal point with a restrained stone surround and seating.
	var center := Vector3(48.0, 0.0, -24.0)
	var pale_stone_color := Color(0.62, 0.57, 0.48)
	var warm_stone_color := Color(0.43, 0.40, 0.34)
	var dark_iron_color := Color(0.13, 0.15, 0.15)
	var brass_color := Color(0.58, 0.43, 0.23)
	var pale_stone := _facade_material(pale_stone_color)
	var warm_stone := _facade_material(warm_stone_color)
	var dark_iron := _facade_material(dark_iron_color)
	var brass := _facade_material(brass_color)
	# 1. Broad octagonal paving apron; its low profile remains flush with the square.
	var apron := MeshInstance3D.new()
	var apron_mesh := CylinderMesh.new()
	apron_mesh.top_radius = 5.05
	apron_mesh.bottom_radius = 5.05
	apron_mesh.height = 0.055
	apron_mesh.radial_segments = 8
	apron.mesh = apron_mesh
	apron.position = center + Vector3(0, 0.075, 0)
	apron.material_override = warm_stone
	add_child(apron)
	# 2. Pale perimeter torus, rotated into the horizontal ground plane.
	var outer_ring := MeshInstance3D.new()
	var outer_mesh := TorusMesh.new()
	outer_mesh.inner_radius = 4.88
	outer_mesh.outer_radius = 4.98
	outer_ring.mesh = outer_mesh
	outer_ring.position = center + Vector3(0, 0.11, 0)
	outer_ring.rotation.x = PI * 0.5
	outer_ring.material_override = pale_stone
	add_child(outer_ring)
	# 3. Fine brass inner ring separates the fountain basin from the apron.
	var inner_ring := MeshInstance3D.new()
	var inner_mesh := TorusMesh.new()
	inner_mesh.inner_radius = 2.45
	inner_mesh.outer_radius = 2.51
	inner_ring.mesh = inner_mesh
	inner_ring.position = center + Vector3(0, 0.115, 0)
	inner_ring.rotation.x = PI * 0.5
	inner_ring.material_override = brass
	add_child(inner_ring)
	# 4. Four broad approach stones align the apron with the square's main axes.
	for axis in [-1.0, 1.0]:
		_add_streetscape_box(center + Vector3(axis * 6.0, 0.095, 0), Vector3(1.65, 0.035, 2.2), pale_stone_color)
		_add_streetscape_box(center + Vector3(0, 0.095, axis * 6.0), Vector3(2.2, 0.035, 1.65), pale_stone_color)
	# 5. Two low-backed stone seats on the east and west sides of the apron.
	for side in [-1.0, 1.0]:
		var seat_x: float = center.x + side * 7.2
		_add_streetscape_box(Vector3(seat_x, 0.24, center.z), Vector3(2.1, 0.34, 0.72), warm_stone_color)
		_add_streetscape_box(Vector3(seat_x, 0.48, center.z - 0.27), Vector3(2.1, 0.18, 0.16), pale_stone_color)
		# 6. Brass end caps make the seat edges read as finished civic furniture.
		for end_sign in [-1.0, 1.0]:
			_add_streetscape_box(Vector3(seat_x + end_sign * 0.96, 0.49, center.z), Vector3(0.08, 0.055, 0.78), brass_color)
	# 7. Four compact iron drain grilles sit just outside the apron.
	for side_x in [-1.0, 1.0]:
		for side_z in [-1.0, 1.0]:
			var grate_at := center + Vector3(side_x * 5.8, 0.105, side_z * 5.8)
			_add_streetscape_box(grate_at, Vector3(0.72, 0.025, 0.48), dark_iron_color)
			# 8. Three inset bars give each grille a readable cast-iron pattern.
			for bar_index in range(3):
				_add_streetscape_box(grate_at + Vector3(-0.22 + float(bar_index) * 0.22, 0.018, 0), Vector3(0.035, 0.018, 0.40), brass_color)
	# 9. A pair of low square lantern plinths marks the north approach without adding lights.
	for side in [-1.0, 1.0]:
		var plinth := center + Vector3(side * 8.5, 0.0, -7.0)
		_add_streetscape_box(plinth + Vector3(0, 0.16, 0), Vector3(0.72, 0.32, 0.72), warm_stone_color)
		_add_streetscape_box(plinth + Vector3(0, 0.34, 0), Vector3(0.82, 0.08, 0.82), pale_stone_color)
	# 10. Small brass centre studs finish the approach stones.
	for axis in [-1.0, 1.0]:
		_add_streetscape_box(center + Vector3(axis * 6.0, 0.12, 0), Vector3(0.10, 0.025, 0.10), brass_color)
		_add_streetscape_box(center + Vector3(0, 0.12, axis * 6.0), Vector3(0.10, 0.025, 0.10), brass_color)


func _build_reading_room(player_ref: CharacterBody3D) -> void:
	var center := Vector3(50, -18, -39)
	var x := center.x
	var y := center.y
	var z := center.z
	_add_room_box(Vector3(x, y - 0.12, z), Vector3(16, 0.24, 12), Color(0.27, 0.24, 0.20))
	_add_interior_finish(Vector3(x, y, z), 16.0, 12.0, Color(0.23, 0.29, 0.31))
	_add_room_box(Vector3(x, y + 2.0, z + 6.0), Vector3(16, 4, 0.25), Color(0.34, 0.30, 0.25))
	_add_room_box(Vector3(x - 8.0, y + 2.0, z), Vector3(0.25, 4, 12), Color(0.34, 0.30, 0.25))
	_add_room_box(Vector3(x + 8.0, y + 2.0, z), Vector3(0.25, 4, 12), Color(0.34, 0.30, 0.25))
	# Split front wall leaves a clear entrance.
	_add_room_box(Vector3(x - 5.5, y + 2.0, z - 6.0), Vector3(5, 4, 0.25), Color(0.34, 0.30, 0.25))
	_add_room_box(Vector3(x + 5.5, y + 2.0, z - 6.0), Vector3(5, 4, 0.25), Color(0.34, 0.30, 0.25))
	# Reading tables and bookcases are simple collision-enabled blockout furniture.
	_add_room_box(Vector3(x - 4.5, y + 1.0, z + 1.0), Vector3(3.6, 0.25, 1.8), Color(0.31, 0.21, 0.14))
	_add_room_box(Vector3(x + 4.5, y + 1.0, z + 1.0), Vector3(3.6, 0.25, 1.8), Color(0.31, 0.21, 0.14))
	_add_room_box(Vector3(x - 6.9, y + 1.25, z - 1.5), Vector3(1.4, 2.5, 7.0), Color(0.25, 0.18, 0.13))
	_add_room_box(Vector3(x + 6.9, y + 1.25, z - 1.5), Vector3(1.4, 2.5, 7.0), Color(0.25, 0.18, 0.13))
	var room_sign := Label3D.new()
	room_sign.text = "READING ROOM  |  BOOK EXCHANGE"
	room_sign.position = Vector3(x, y + 3.2, z - 5.6)
	room_sign.font_size = 24
	room_sign.modulate = Color(0.95, 0.84, 0.65)
	room_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(room_sign)
	_add_world_interactable("reading_room_catalogue", "Reading room catalogue", "The catalogue is handwritten and carefully organized. The shelves hold local history, travel books, and well-loved novels.", "A small card asks visitors to return books to the correct shelf or leave a note for the next reader.", Vector3(x, y, z + 3.5), "E  BROWSE")
	_add_world_interactable("reading_room_exchange", "Community book exchange", "A shelf is reserved for books residents are happy to pass along. A few titles have handwritten recommendations tucked inside.", "The exchange shelf has gained another book. Someone recommends a travel journal from the top row.", Vector3(x - 4.0, y, z - 2.5), "E  INSPECT")
	var exit_portal := StaticBody3D.new()
	exit_portal.set_script(INTERIOR_PORTAL_SCRIPT)
	exit_portal.portal_name = "the public square"
	exit_portal.target_id = "exit_reading_room"
	exit_portal.destination_position = Vector3(50, 1.2, -48.0)
	exit_portal.destination_rotation_y = PI
	exit_portal.position = Vector3(x, y, z - 5.0)
	add_child(exit_portal)
	exit_portal.setup(player_ref)
	exit_portal.interacted.connect(_on_world_interaction)


func _build_residential_district(player_ref: CharacterBody3D) -> void:
	# A quieter residential lane extends Bell Street beyond the storefronts.
	_add_flat_surface(Vector3(0, 0.025, 59), Vector2(100, 10), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(0, 0.04, 52), Vector2(100, 3), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(0, 0.04, 66), Vector2(100, 3), Color(0.31, 0.30, 0.27))
	for x in range(-42, 43, 12):
		_add_flat_surface(Vector3(float(x), 0.032, 59), Vector2(4.0, 0.14), Color(0.72, 0.68, 0.52))
	_add_streetlamp(Vector3(-34, 0, 52.0))
	_add_streetlamp(Vector3(0, 0, 52.0))
	_add_streetlamp(Vector3(34, 0, 52.0))
	_build_residential_house("MILLER HOUSE", "miller", Vector3(-25, 0, 79), Vector3(88, -18, 79), player_ref, Color(0.42, 0.34, 0.27))
	_build_residential_house("PARKER APARTMENTS", "parker", Vector3(0, 0, 79), Vector3(112, -18, 79), player_ref, Color(0.30, 0.35, 0.37))
	_build_residential_house("HOLLOWAY FLATS", "holloway", Vector3(25, 0, 79), Vector3(136, -18, 79), player_ref, Color(0.39, 0.30, 0.29))
	_add_world_interactable("residential_notice", "Residential lane notice", "A small notice lists the building caretakers and quiet hours. Someone has underlined the reminder to keep the front steps clear.", "The notice is still pinned neatly beside the lane.", Vector3(0, 0, 67.2), "E  READ")


func _build_residential_residents() -> void:
	# Residents begin at home, then follow a simple shared daily routine.
	var arthur := _add_npc("Arthur Miller", "resident_arthur", "I have lived in Miller House for years. The street has changed, but the neighbors still look out for one another.", Vector3(85.5, -18, 80.5))
	var june := _add_npc("June Parker", "resident_june", "I help keep the Parker Apartments noticeboard up to date. There is always something happening in the building.", Vector3(109.5, -18, 80.5))
	var helen := _add_npc("Helen Brooks", "resident_helen", "I look after the shared spaces at Holloway Flats. A little care keeps a building feeling like home.", Vector3(133.5, -18, 80.5))
	var walter := _add_npc("Walter Price", "residential_caretaker", "Good evening. I help the residents with small building matters. The community garden is open to everyone who treats it with care.", Vector3(8, 0, 68.5))
	# A small shared green space gives the residential lane a recognizable meeting point.
	_add_bench(Vector3(40, 0, 68))
	_add_room_box(Vector3(40, 0.28, 73), Vector3(5.5, 0.56, 2.2), Color(0.29, 0.23, 0.16))
	_add_room_box(Vector3(40, 0.58, 73), Vector3(4.9, 0.12, 1.6), Color(0.25, 0.34, 0.22))
	_add_world_interactable("residential_garden", "Residential community garden", "A small shared garden cared for by the people who live along the lane. A hand-painted sign asks visitors to leave the beds tidy.", "The garden is growing steadily. Someone has added a few fresh seedlings.", Vector3(40, 0, 75), "E  INSPECT")
	_add_world_interactable("social_garden_notice", "Garden care notice", "A note from Walter asks residents to check the garden notice and make sure the shared space is ready for the weekend.", "The notice asks everyone to keep the path clear and leave the garden tidy.", Vector3(44.5, 0, 75), "E  READ NOTICE")
	_add_world_interactable("social_arthur_mail", "Miller House mailbox note", "A short handwritten note confirms the residents meeting has moved to the community garden.", "The note is still pinned neatly beside the mailbox.", Vector3(-22, 0, 72), "E  READ NOTE")
	_add_world_interactable("social_june_board", "Parker Apartments noticeboard", "The notice announces a shared building meeting and reminds residents to keep the entrance clear.", "The updated notice is still on display.", Vector3(3, 0, 72), "E  READ NOTICE")
	_add_world_interactable("social_helen_seedlings", "Holloway Flats seedling tray", "Several new seedlings are settling into the garden bed. The soil looks freshly watered.", "The seedlings look healthy and the soil is still damp.", Vector3(28, 0, 72), "E  INSPECT")
	var routines := RESIDENT_SCHEDULE_SCRIPT.new()
	routines.resident_arrived.connect(_on_resident_arrived)
	routines.phase_changed.connect(_on_resident_phase_changed)
	add_child(routines)
	routines.setup([
		{"actor": arthur, "home": Vector3(85.5, -18, 80.5), "garden": Vector3(37, 0, 70), "lane": Vector3(-3, 0, 68), "public": Vector3(48, 0, -22), "public_name": "Bell Square"},
		{"actor": june, "home": Vector3(109.5, -18, 80.5), "garden": Vector3(40, 0, 70), "lane": Vector3(2, 0, 68), "public": Vector3(48, 0, -22), "public_name": "Bell Square"},
		{"actor": helen, "home": Vector3(133.5, -18, 80.5), "garden": Vector3(43, 0, 70), "lane": Vector3(5, 0, 68), "public": Vector3(48, 0, -22), "public_name": "Bell Square"},
		{"actor": walter, "home": Vector3(8, 0, 68.5), "garden": Vector3(40, 0, 75.5), "lane": Vector3(-7, 0, 68.5), "public": Vector3(48, 0, -22), "public_name": "Bell Square"}
	])

func _build_residential_house(building_name: String, house_id: String, exterior: Vector3, interior: Vector3, player_ref: CharacterBody3D, wall_color: Color) -> void:
	_add_building(exterior, Vector3(14, 9, 12))
	var trim := StandardMaterial3D.new()
	trim.albedo_color = wall_color.darkened(0.35)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.10, 0.17, 0.20)
	for side in [-1.0, 1.0]:
		var window := MeshInstance3D.new()
		var window_mesh := BoxMesh.new()
		window_mesh.size = Vector3(3.2, 2.0, 0.12)
		window.mesh = window_mesh
		window.position = exterior + Vector3(side * 3.7, 1.2, -6.08)
		window.material_override = glass
		add_child(window)
		var sill := MeshInstance3D.new()
		var sill_mesh := BoxMesh.new()
		sill_mesh.size = Vector3(3.6, 0.16, 0.35)
		sill.mesh = sill_mesh
		sill.position = exterior + Vector3(side * 3.7, 0.12, -6.25)
		sill.material_override = trim
		add_child(sill)
	var nameplate := Label3D.new()
	nameplate.text = building_name
	nameplate.position = exterior + Vector3(0, 3.65, -6.18)
	nameplate.font_size = 25
	nameplate.modulate = Color(0.95, 0.84, 0.65)
	nameplate.rotation.y = PI
	add_child(nameplate)
	_add_world_interactable("mailbox_" + house_id, building_name + " mailbox", "A tidy mailbox with a brass nameplate. The building is quiet at this hour.", "Only a few letters have arrived today.", Vector3(exterior.x - 2.5, 0, exterior.z - 7.0), "E  INSPECT")
	var entrance := StaticBody3D.new()
	entrance.set_script(INTERIOR_PORTAL_SCRIPT)
	entrance.portal_name = building_name.to_lower()
	entrance.target_id = "enter_home_" + house_id
	entrance.destination_position = Vector3(interior.x, -16.8, interior.z + 2.8)
	entrance.destination_rotation_y = PI
	entrance.position = Vector3(exterior.x, 0, exterior.z - 7.0)
	add_child(entrance)
	entrance.setup(player_ref)
	entrance.interacted.connect(_on_world_interaction)
	_build_apartment_interior(building_name, house_id, interior, exterior, player_ref, wall_color)

func _build_apartment_interior(building_name: String, house_id: String, center: Vector3, exterior: Vector3, player_ref: CharacterBody3D, wall_color: Color) -> void:
	var x := center.x
	var y := center.y
	var z := center.z
	_add_room_box(Vector3(x, y - 0.12, z), Vector3(12, 0.24, 10), Color(0.25, 0.22, 0.19))
	_add_interior_architecture_kit(center, 12.0, 10.0, wall_color)
	_add_room_box(Vector3(x, y + 2.0, z + 5.0), Vector3(12, 4, 0.25), wall_color.darkened(0.25))
	_add_room_box(Vector3(x - 6.0, y + 2.0, z), Vector3(0.25, 4, 10), wall_color.darkened(0.25))
	_add_room_box(Vector3(x + 6.0, y + 2.0, z), Vector3(0.25, 4, 10), wall_color.darkened(0.25))
	_add_room_box(Vector3(x - 3.5, y + 2.0, z - 5.0), Vector3(5, 4, 0.25), wall_color.darkened(0.25))
	_add_room_box(Vector3(x + 3.5, y + 2.0, z - 5.0), Vector3(5, 4, 0.25), wall_color.darkened(0.25))
	# Furnished living space: sofa, low table, bed, wardrobe, and a reading lamp.
	_add_room_box(Vector3(x - 2.7, y + 0.65, z + 1.5), Vector3(3.4, 1.3, 1.0), Color(0.28, 0.20, 0.15))
	_add_room_box(Vector3(x - 2.4, y + 0.38, z - 0.4), Vector3(1.8, 0.76, 1.0), Color(0.34, 0.25, 0.17))
	_add_room_box(Vector3(x + 2.6, y + 0.42, z + 1.8), Vector3(2.8, 0.84, 3.4), Color(0.31, 0.28, 0.25))
	_add_room_box(Vector3(x + 4.6, y + 1.1, z - 2.8), Vector3(1.7, 2.2, 0.9), Color(0.25, 0.17, 0.12))
	_add_room_box(Vector3(x - 4.6, y + 1.0, z - 2.8), Vector3(1.0, 2.0, 0.9), Color(0.30, 0.23, 0.17))
	var room_sign := Label3D.new()
	room_sign.text = building_name
	room_sign.position = Vector3(x, y + 3.3, z - 4.6)
	room_sign.font_size = 25
	room_sign.modulate = Color(0.95, 0.84, 0.65)
	room_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(room_sign)
	_add_world_interactable("inspect_home_" + house_id, "Apartment interior", "A modest, lived-in home. The furniture has been arranged to make the small room feel welcoming.", "The room is quiet, with the familiar sounds of the neighborhood outside.", Vector3(x, y, z + 0.2), "E  LOOK AROUND")
	var exit_portal := StaticBody3D.new()
	exit_portal.set_script(INTERIOR_PORTAL_SCRIPT)
	exit_portal.portal_name = "the residential lane"
	exit_portal.target_id = "exit_home_" + house_id
	exit_portal.destination_position = Vector3(exterior.x, 1.2, exterior.z - 9.0)
	exit_portal.destination_rotation_y = PI
	exit_portal.position = Vector3(x, y, z - 4.2)
	add_child(exit_portal)
	exit_portal.setup(player_ref)
	exit_portal.interacted.connect(_on_world_interaction)

func _build_errand_pickup() -> void:
	_add_world_interactable("errand_parcel", "Sealed neighborhood parcel", "A small parcel with Rosa’s delivery note attached. It is ready to be collected.", "The parcel has already been collected.", Vector3(7.5, 0, 4.0), "E  COLLECT")


func _add_interior_architecture_kit(center: Vector3, room_width: float, room_depth: float, accent: Color) -> void:
	# M058 shared period-room finish: all trim and fittings are non-colliding meshes.
	var x := center.x
	var y := center.y
	var z := center.z
	var trim := Color(0.19, 0.14, 0.10)
	var panel := accent.darkened(0.30)
	var plaster := accent.lightened(0.18)
	# Skirting and picture-rail courses on the side and rear walls.
	for side in [-1.0, 1.0]:
		_add_room_visual_box(Vector3(x + side * (room_width * 0.5 - 0.16), y + 0.18, z), Vector3(0.12, 0.24, room_depth - 0.38), trim)
		_add_room_visual_box(Vector3(x + side * (room_width * 0.5 - 0.16), y + 3.55, z), Vector3(0.16, 0.12, room_depth - 0.38), trim)
		# Repeated lower wall panels add scale without expensive textures.
		for panel_z in [-room_depth * 0.24, 0.0, room_depth * 0.24]:
			_add_room_visual_box(Vector3(x + side * (room_width * 0.5 - 0.105), y + 1.05, z + panel_z), Vector3(0.035, 1.25, 1.55), panel)
	_add_room_visual_box(Vector3(x, y + 0.18, z + room_depth * 0.5 - 0.16), Vector3(room_width - 0.35, 0.24, 0.12), trim)
	_add_room_visual_box(Vector3(x, y + 3.55, z + room_depth * 0.5 - 0.16), Vector3(room_width - 0.35, 0.12, 0.16), trim)
	# Ceiling cross-beams, kept shallow so they do not reduce usable headroom.
	for beam_x in [-room_width * 0.30, room_width * 0.30]:
		_add_room_visual_box(Vector3(x + beam_x, y + 3.82, z), Vector3(0.14, 0.18, room_depth - 0.30), trim)
	# Three framed local prints on the rear wall.
	for frame_x in [-room_width * 0.28, 0.0, room_width * 0.28]:
		_add_room_visual_box(Vector3(x + frame_x, y + 2.45, z + room_depth * 0.5 - 0.30), Vector3(1.25, 0.92, 0.07), trim)
		_add_room_visual_box(Vector3(x + frame_x, y + 2.45, z + room_depth * 0.5 - 0.255), Vector3(1.05, 0.72, 0.025), plaster)
	# Low radiator beneath the wall art, away from the centre circulation line.
	_add_room_visual_box(Vector3(x, y + 0.58, z + room_depth * 0.5 - 0.32), Vector3(minf(room_width * 0.42, 4.8), 0.72, 0.22), Color(0.43, 0.43, 0.39))
	for fin in range(9):
		var fin_x := x - minf(room_width * 0.19, 2.1) + float(fin) * minf(room_width * 0.38, 4.2) / 8.0
		_add_room_visual_box(Vector3(fin_x, y + 0.58, z + room_depth * 0.5 - 0.18), Vector3(0.055, 0.62, 0.045), Color(0.28, 0.29, 0.27))
	# Ceiling pendant with warm emissive glass: no additional realtime light.
	_add_room_visual_box(Vector3(x, y + 3.60, z), Vector3(0.045, 0.34, 0.045), trim)
	var pendant := MeshInstance3D.new()
	var pendant_mesh := SphereMesh.new()
	pendant_mesh.radius = 0.19
	pendant_mesh.height = 0.38
	pendant.mesh = pendant_mesh
	pendant.position = Vector3(x, y + 3.38, z)
	var pendant_material := StandardMaterial3D.new()
	pendant_material.albedo_color = Color(1.0, 0.78, 0.48)
	pendant_material.emission_enabled = true
	pendant_material.emission = Color(1.0, 0.48, 0.18)
	pendant_material.emission_energy_multiplier = 0.8
	pendant.material_override = pendant_material
	add_child(pendant)
	# Floor border gives the room a finished perimeter while leaving its central route clear.
	_add_room_visual_box(Vector3(x, y + 0.035, z - room_depth * 0.5 + 0.38), Vector3(room_width - 0.75, 0.025, 0.07), trim)
	_add_room_visual_box(Vector3(x, y + 0.035, z + room_depth * 0.5 - 0.38), Vector3(room_width - 0.75, 0.025, 0.07), trim)

func _add_room_visual_box(at: Vector3, dimensions: Vector3, tint: Color) -> void:
	var detail := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	detail.mesh = mesh
	detail.position = at
	detail.material_override = _facade_material(tint)
	add_child(detail)


func _add_interior_finish(center: Vector3, room_width: float, room_depth: float, rug_tint: Color) -> void:
	# Shared non-colliding finish details for the Bell Street interior set.
	var trim_material := _facade_material(Color(0.20, 0.15, 0.11))
	var rug_material := _facade_material(rug_tint)
	var rug := MeshInstance3D.new()
	var rug_mesh := PlaneMesh.new()
	rug_mesh.size = Vector2(room_width * 0.48, room_depth * 0.42)
	rug.mesh = rug_mesh
	rug.position = center + Vector3(0, 0.025, 0.9)
	rug.material_override = rug_material
	add_child(rug)
	_add_interior_architecture_kit(center, room_width, room_depth, rug_tint)
	for side in [-1.0, 1.0]:
		var side_skirt := MeshInstance3D.new()
		var side_mesh := BoxMesh.new()
		side_mesh.size = Vector3(0.10, 0.20, room_depth - 0.35)
		side_skirt.mesh = side_mesh
		side_skirt.position = center + Vector3(side * (room_width * 0.5 - 0.12), 0.12, 0)
		side_skirt.material_override = trim_material
		add_child(side_skirt)
		var side_cornice := MeshInstance3D.new()
		var cornice_mesh := BoxMesh.new()
		cornice_mesh.size = Vector3(0.18, 0.16, room_depth - 0.3)
		side_cornice.mesh = cornice_mesh
		side_cornice.position = center + Vector3(side * (room_width * 0.5 - 0.12), 3.82, 0)
		side_cornice.material_override = trim_material
		add_child(side_cornice)
	for front in [-1.0, 1.0]:
		var back_skirt := MeshInstance3D.new()
		var back_mesh := BoxMesh.new()
		back_mesh.size = Vector3(room_width - 0.35, 0.20, 0.10)
		back_skirt.mesh = back_mesh
		back_skirt.position = center + Vector3(0, 0.12, front * (room_depth * 0.5 - 0.12))
		back_skirt.material_override = trim_material
		add_child(back_skirt)
	var ceiling_rosette := MeshInstance3D.new()
	var rosette_mesh := CylinderMesh.new()
	rosette_mesh.top_radius = 0.42
	rosette_mesh.bottom_radius = 0.42
	rosette_mesh.height = 0.06
	ceiling_rosette.mesh = rosette_mesh
	ceiling_rosette.position = center + Vector3(0, 3.78, 0)
	ceiling_rosette.material_override = _facade_material(Color(0.68, 0.59, 0.43))
	add_child(ceiling_rosette)




func _build_bell_street_interior_detail_pass() -> void:
	# M059: room-specific finishing props. All are visual-only and leave existing collision,
	# portals, counter targets, NPC positions and the central circulation lanes untouched.
	var timber := Color(0.19, 0.12, 0.08)
	var brass := Color(0.62, 0.47, 0.24)
	var cream := Color(0.78, 0.68, 0.50)
	var glass := Color(0.22, 0.34, 0.34)
	# 1. Grocery: distinct produce crates and stacked dry-goods parcels on the side displays.
	for x in [-22.85, -13.15]:
		for z in [44.9, 47.0, 49.1]:
			_add_interior_detail_box(Vector3(x, -17.12, z), Vector3(0.72, 0.42, 0.72), Color(0.43, 0.27, 0.13))
			_add_interior_detail_box(Vector3(x, -16.88, z), Vector3(0.58, 0.035, 0.58), Color(0.59, 0.43, 0.22))
	_add_interior_detail_box(Vector3(-18, -16.92, 49.65), Vector3(1.0, 0.28, 0.42), Color(0.49, 0.34, 0.17))
	# 2. Bookshop: readable book spines on three shelf tiers, with a small catalogue lectern.
	for tier in range(3):
		for book in range(7):
			var book_x := -2.9 + float(book) * 0.88
			var book_h := 0.34 + float((book + tier) % 3) * 0.07
			_add_interior_detail_box(Vector3(book_x, -17.38 + float(tier) * 0.72, 49.72), Vector3(0.46, book_h, 0.16), [Color(0.35,0.18,0.12), Color(0.18,0.27,0.34), Color(0.43,0.34,0.18)][(book + tier) % 3])
	_add_interior_detail_box(Vector3(1.8, -17.35, 44.4), Vector3(0.72, 0.82, 0.62), timber)
	_add_interior_detail_box(Vector3(1.8, -16.92, 44.4), Vector3(0.92, 0.08, 0.78), brass)
	# 3. Tailor: garment rail, hanging coats and a cloth-cutting work surface.
	_add_interior_detail_box(Vector3(18, -16.55, 44.25), Vector3(4.1, 0.10, 0.12), brass)
	for garment in range(4):
		var gx := 16.55 + float(garment) * 0.96
		_add_interior_detail_box(Vector3(gx, -17.15, 44.25), Vector3(0.58, 1.05, 0.18), [Color(0.18,0.22,0.27), Color(0.35,0.24,0.18), Color(0.28,0.18,0.22), Color(0.42,0.37,0.29)][garment])
		_add_interior_detail_box(Vector3(gx, -16.55, 44.25), Vector3(0.36, 0.08, 0.10), brass)
	_add_interior_detail_box(Vector3(21.8, -17.25, 49.0), Vector3(2.0, 0.10, 1.4), Color(0.43,0.34,0.24))
	# 4. Diner: counter stools and compact tabletop service pieces, away from the entry aisle.
	for stool_x in [42.8, 45.0, 47.2]:
		_add_interior_detail_box(Vector3(stool_x, 0.36, -3.65), Vector3(0.62, 0.12, 0.62), timber)
		_add_interior_detail_box(Vector3(stool_x, 0.66, -3.65), Vector3(0.12, 0.52, 0.12), brass)
	for table_x in [41.5, 48.5]:
		_add_interior_detail_box(Vector3(table_x, 1.20, -0.55), Vector3(0.28, 0.12, 0.22), Color(0.78,0.72,0.58))
		_add_interior_detail_box(Vector3(table_x + 0.42, 1.20, -0.55), Vector3(0.18, 0.12, 0.18), brass)
	# 5. Café: glazed pastry case, coffee urn and cup stack on the existing service counter.
	_add_interior_detail_box(Vector3(78.0, -16.72, -16.8), Vector3(2.2, 0.62, 0.72), glass)
	_add_interior_detail_box(Vector3(78.0, -16.38, -16.8), Vector3(2.0, 0.06, 0.64), cream)
	_add_interior_detail_box(Vector3(85.2, -16.82, -16.8), Vector3(0.48, 0.76, 0.48), Color(0.23,0.24,0.23))
	for cup in range(3):
		_add_interior_detail_box(Vector3(86.1 + float(cup) * 0.28, -17.10, -16.8), Vector3(0.20, 0.28, 0.20), cream)
	# 6. Reading room: labelled shelf bays and brass-shaded table lamps.
	for side in [-1.0, 1.0]:
		for bay in range(5):
			var book_z := -42.0 + float(bay) * 1.25
			_add_interior_detail_box(Vector3(50 + side * 6.88, -17.55, book_z), Vector3(0.12, 0.52, 0.72), [Color(0.30,0.18,0.12), Color(0.19,0.27,0.30), Color(0.39,0.31,0.19)][bay % 3])
	for lamp_x in [45.5, 54.5]:
		_add_interior_detail_box(Vector3(lamp_x, -16.72, -38.0), Vector3(0.12, 0.50, 0.12), timber)
		_add_interior_detail_box(Vector3(lamp_x, -16.43, -38.0), Vector3(0.42, 0.18, 0.42), brass)
	# 7. Civic office: pigeonhole labels, parcel trays and a public writing ledge.
	for row in range(3):
		for col in range(5):
			_add_interior_detail_box(Vector3(86.4 + float(col) * 0.30, -17.20 + float(row) * 0.66, -51.5), Vector3(0.22, 0.10, 0.08), [cream, brass, Color(0.35,0.43,0.40)][row])
	_add_interior_detail_box(Vector3(77.5, -17.12, -51.3), Vector3(1.45, 0.12, 0.58), Color(0.42,0.33,0.22))
	_add_interior_detail_box(Vector3(77.5, -16.92, -51.3), Vector3(0.88, 0.08, 0.40), cream)
	# 8. Apartments: quilt, bedside drawer and small kitchen worktop in each existing home.
	for center_x in [85.5, 109.5, 133.5]:
		_add_interior_detail_box(Vector3(center_x + 2.6, -17.48, 82.3), Vector3(2.48, 0.10, 3.05), Color(0.48,0.39,0.30))
		_add_interior_detail_box(Vector3(center_x + 4.15, -17.45, 79.2), Vector3(0.62, 0.58, 0.62), timber)
		_add_interior_detail_box(Vector3(center_x - 4.5, -17.28, 79.0), Vector3(1.35, 0.12, 1.15), Color(0.43,0.38,0.30))
	# 9. Consistent portal thresholds and timber jambs clarify entry/exit transitions in core rooms.
	var door_centers := [
		Vector3(-18,-18,42), Vector3(0,-18,42), Vector3(18,-18,42),
		Vector3(45,0,-5), Vector3(50,-18,-45), Vector3(82,-18,-25),
		Vector3(82,-18,-55)
	]
	for door in door_centers:
		_add_interior_detail_box(door + Vector3(-1.10, 1.85, 0.0), Vector3(0.12, 3.7, 0.16), timber)
		_add_interior_detail_box(door + Vector3(1.10, 1.85, 0.0), Vector3(0.12, 3.7, 0.16), timber)
		_add_interior_detail_box(door + Vector3(0, 3.72, 0.0), Vector3(2.32, 0.14, 0.18), brass)
		_add_interior_detail_box(door + Vector3(0, 0.035, 0.18), Vector3(2.0, 0.07, 0.55), Color(0.38,0.31,0.23))
	# 10. Interior window treatment: slim timber mullions and sills for public-room glazing.
	for window in [Vector3(44.9, -16.95, -44.98), Vector3(55.1, -16.95, -44.98), Vector3(77.0, -16.95, -25.98), Vector3(87.0, -16.95, -25.98), Vector3(77.0, -16.95, -55.98), Vector3(87.0, -16.95, -55.98)]:
		_add_interior_detail_box(window, Vector3(0.08, 2.15, 0.10), timber)
		_add_interior_detail_box(window + Vector3(0, -0.90, -0.02), Vector3(3.6, 0.12, 0.24), brass)


func _add_interior_detail_box(at: Vector3, dimensions: Vector3, tint: Color) -> void:
	var detail := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	detail.mesh = mesh
	detail.position = at
	detail.material_override = _facade_material(tint)
	add_child(detail)

func _add_room_box(at: Vector3, dimensions: Vector3, tint: Color) -> void:
	var body := StaticBody3D.new()
	body.position = at
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	mesh.material_override = material
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	add_child(body)

func _toggle_social_panel() -> void:
	social_panel.visible = not social_panel.visible
	if social_panel.visible:
		_on_relationships_changed()

func _on_relationships_changed() -> void:
	if social_label != null and social_manager != null:
		social_label.text = social_manager.get_relationship_summary() + "\n\nR  CLOSE"

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	hud_layer = layer
	var status_panel := PanelContainer.new()
	status_panel.position = Vector2(16, 14)
	status_panel.custom_minimum_size = Vector2(320, 0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.025, 0.032, 0.040, 0.78)
	panel_style.border_color = Color(0.58, 0.47, 0.31, 0.72)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(5)
	panel_style.content_margin_left = 12
	panel_style.content_margin_right = 12
	panel_style.content_margin_top = 9
	panel_style.content_margin_bottom = 9
	status_panel.add_theme_stylebox_override("panel", panel_style)
	var status_stack := VBoxContainer.new()
	status_stack.add_theme_constant_override("separation", 2)
	status_panel.add_child(status_stack)

	var district_title := Label.new()
	district_title.text = "EMPIRE BAY  /  BELL STREET"
	district_title.add_theme_font_size_override("font_size", 12)
	district_title.add_theme_color_override("font_color", Color(0.91, 0.77, 0.53))
	status_stack.add_child(district_title)

	var controls := Label.new()
	controls.text = "WASD MOVE  SHIFT RUN  C CROUCH  E USE  J JOURNAL  M MAP  F1 INFO"
	controls.add_theme_font_size_override("font_size", 11)
	controls.add_theme_color_override("font_color", Color(0.82, 0.78, 0.69))
	status_stack.add_child(controls)

	wallet_label = Label.new()
	wallet_label.add_theme_font_size_override("font_size", 18)
	wallet_label.add_theme_color_override("font_color", Color(0.96, 0.84, 0.59))
	status_stack.add_child(wallet_label)
	stamina_label = Label.new()
	stamina_label.text = "STAMINA  100%"
	stamina_label.add_theme_font_size_override("font_size", 12)
	status_stack.add_child(stamina_label)
	world_clock_label = Label.new()
	world_clock_label.text = "08:00 AM  |  BELL STREET"
	world_clock_label.add_theme_font_size_override("font_size", 12)
	status_stack.add_child(world_clock_label)
	location_label = Label.new()
	location_label.text = "POSITION  |  X 0   Z 8"
	location_label.add_theme_font_size_override("font_size", 12)
	status_stack.add_child(location_label)
	navigation_status_label = Label.new()
	navigation_status_label.text = "ROUTE  |  No destination selected."
	navigation_status_label.add_theme_font_size_override("font_size", 12)
	status_stack.add_child(navigation_status_label)
	chapter_status_label = Label.new()
	chapter_status_label.text = "STORY  |  The Bell Street Archive"
	chapter_status_label.add_theme_font_size_override("font_size", 12)
	chapter_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_stack.add_child(chapter_status_label)

	schedule_label = Label.new()
	schedule_label.add_theme_font_size_override("font_size", 12)
	status_stack.add_child(schedule_label)

	activity_label = Label.new()
	activity_label.add_theme_font_size_override("font_size", 12)
	activity_label.text = "NEIGHBORHOOD  |  The street is settling into its routine."
	status_stack.add_child(activity_label)

	transit_label = Label.new()
	transit_label.add_theme_font_size_override("font_size", 12)
	transit_label.text = "TRANSIT  |  Bell Street Loop is in service."
	status_stack.add_child(transit_label)

	traffic_label = Label.new()
	traffic_label.add_theme_font_size_override("font_size", 12)
	traffic_label.text = "TRAFFIC  |  Local traffic is moving normally."
	status_stack.add_child(traffic_label)

	signal_label = Label.new()
	signal_label.add_theme_font_size_override("font_size", 12)
	signal_label.text = "SIGNALS  |  Traffic lights operating."
	status_stack.add_child(signal_label)

	railway_label = Label.new()
	railway_label.add_theme_font_size_override("font_size", 12)
	railway_label.text = "RAIL  |  Northline passenger service preparing."
	status_stack.add_child(railway_label)

	retail_logistics_label = Label.new()
	retail_logistics_label.add_theme_font_size_override("font_size", 12)
	retail_logistics_label.text = "RETAIL  |  Warehouse supply network standing by."
	status_stack.add_child(retail_logistics_label)
	hud_detail_labels = [schedule_label, activity_label, transit_label, traffic_label, signal_label, railway_label, retail_logistics_label]
	for detail_label in hud_detail_labels:
		detail_label.visible = false
	layer.add_child(status_panel)
	interaction_prompt_label = Label.new()
	interaction_prompt_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	interaction_prompt_label.offset_left = -140
	interaction_prompt_label.offset_top = -82
	interaction_prompt_label.offset_right = 140
	interaction_prompt_label.offset_bottom = -46
	interaction_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	interaction_prompt_label.add_theme_font_size_override("font_size", 18)
	interaction_prompt_label.add_theme_color_override("font_color", Color(0.98, 0.85, 0.61))
	interaction_prompt_label.visible = false
	layer.add_child(interaction_prompt_label)
	vehicle_status_label = Label.new()
	vehicle_status_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	vehicle_status_label.offset_left = -340
	vehicle_status_label.offset_top = -58
	vehicle_status_label.offset_right = -24
	vehicle_status_label.offset_bottom = -24
	vehicle_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	vehicle_status_label.add_theme_font_size_override("font_size", 16)
	vehicle_status_label.text = "VEHICLE  |  PARKED"
	layer.add_child(vehicle_status_label)

	dialogue_panel = PanelContainer.new()
	dialogue_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	dialogue_panel.offset_left = 24
	dialogue_panel.offset_top = -166
	dialogue_panel.offset_right = -24
	dialogue_panel.offset_bottom = -22
	dialogue_panel.visible = false
	var dialogue_margin := MarginContainer.new()
	_set_margins(dialogue_margin, 16)
	dialogue_panel.add_child(dialogue_margin)
	dialogue_label = Label.new()
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.add_theme_font_size_override("font_size", 19)
	dialogue_margin.add_child(dialogue_label)
	layer.add_child(dialogue_panel)

	journal_panel = PanelContainer.new()
	journal_panel.position = Vector2(700, 48)
	journal_panel.size = Vector2(550, 620)
	journal_panel.visible = false
	var journal_margin := MarginContainer.new()
	_set_margins(journal_margin, 14)
	journal_panel.add_child(journal_margin)
	var journal_stack := VBoxContainer.new()
	journal_stack.add_theme_constant_override("separation", 8)
	journal_margin.add_child(journal_stack)
	var journal_heading := Label.new()
	journal_heading.text = "EMPIRE BAY  |  FIELD JOURNAL"
	journal_heading.add_theme_font_size_override("font_size", 20)
	journal_heading.add_theme_color_override("font_color", Color(0.91, 0.77, 0.53))
	journal_stack.add_child(journal_heading)
	var journal_hint := Label.new()
	journal_hint.text = "MISSIONS  •  CAMPAIGN  •  NEIGHBORS  •  DELIVERIES"
	journal_hint.add_theme_font_size_override("font_size", 11)
	journal_stack.add_child(journal_hint)
	var journal_scroll := ScrollContainer.new()
	journal_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	journal_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	journal_stack.add_child(journal_scroll)
	objective_label = Label.new()
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	objective_label.add_theme_font_size_override("font_size", 15)
	journal_scroll.add_child(objective_label)
	var journal_footer := Label.new()
	journal_footer.text = "J  CLOSE JOURNAL"
	journal_footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	journal_footer.add_theme_font_size_override("font_size", 11)
	journal_stack.add_child(journal_footer)
	layer.add_child(journal_panel)

	inventory_panel = PanelContainer.new()
	inventory_panel.position = Vector2(900, 285)
	inventory_panel.size = Vector2(340, 210)
	inventory_panel.visible = false
	var inventory_margin := MarginContainer.new()
	_set_margins(inventory_margin, 14)
	inventory_panel.add_child(inventory_margin)
	inventory_label = Label.new()
	inventory_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inventory_label.add_theme_font_size_override("font_size", 16)
	inventory_margin.add_child(inventory_label)
	layer.add_child(inventory_panel)

	social_panel = PanelContainer.new()
	social_panel.position = Vector2(500, 145)
	social_panel.size = Vector2(430, 390)
	social_panel.visible = false
	var social_margin := MarginContainer.new()
	_set_margins(social_margin, 16)
	social_panel.add_child(social_margin)
	social_label = Label.new()
	social_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	social_label.add_theme_font_size_override("font_size", 17)
	social_margin.add_child(social_label)
	layer.add_child(social_panel)
	_build_story_choice_ui(layer)
	add_child(layer)


func _build_story_choice_ui(layer: CanvasLayer) -> void:
	story_choice_panel = PanelContainer.new()
	story_choice_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	story_choice_panel.position = Vector2(-270, -120)
	story_choice_panel.custom_minimum_size = Vector2(540, 240)
	story_choice_panel.visible = false
	story_choice_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	var margin := MarginContainer.new()
	_set_margins(margin, 18)
	story_choice_panel.add_child(margin)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 12)
	margin.add_child(stack)
	var heading := Label.new()
	heading.name = "ChoiceHeading"
	heading.add_theme_font_size_override("font_size", 20)
	heading.add_theme_color_override("font_color", Color(0.91, 0.77, 0.53))
	stack.add_child(heading)
	var prompt := Label.new()
	prompt.name = "ChoicePrompt"
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt.add_theme_font_size_override("font_size", 15)
	stack.add_child(prompt)
	var options := HBoxContainer.new()
	options.name = "ChoiceOptions"
	options.add_theme_constant_override("separation", 10)
	stack.add_child(options)
	layer.add_child(story_choice_panel)

func _present_story_choice(definition: Dictionary) -> void:
	if definition.is_empty() or story_choice_panel == null:
		return
	story_choice_panel.get_node("MarginContainer/VBoxContainer/ChoiceHeading").text = String(definition["title"])
	story_choice_panel.get_node("MarginContainer/VBoxContainer/ChoicePrompt").text = String(definition["prompt"])
	var options: HBoxContainer = story_choice_panel.get_node("MarginContainer/VBoxContainer/ChoiceOptions")
	for child in options.get_children():
		child.queue_free()
	for option in definition["options"]:
		var button := Button.new()
		button.text = String(option["label"])
		button.custom_minimum_size = Vector2(245, 64)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_select_story_choice.bind(String(definition["id"]), String(option["id"])))
		options.add_child(button)
	story_choice_panel.visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _select_story_choice(decision_id: String, choice_id: String) -> void:
	if story_consequence_manager == null or not story_consequence_manager.choose(decision_id, choice_id):
		return
	story_choice_panel.visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_show_dialogue("Decision recorded. Its consequences will appear later in the Town Chronicle.")
	_save_checkpoint(false)
	_refresh_journal()

func _refresh_story_world_state() -> void:
	if story_consequence_manager == null:
		return
	var effects: Array[Dictionary] = story_consequence_manager.get_world_effects()
	if chapter_manager != null:
		chapter_manager.set_story_decisions(story_consequence_manager.decisions)
	_refresh_public_story_records()
	for effect in effects:
		if social_manager != null:
			social_manager.apply_story_influence(
				String(effect["event_id"]),
				String(effect["character_id"]),
				int(effect["points"]),
				String(effect["memory"])
			)
	if activity_manager != null:
		activity_manager.set_story_events(effects)

func _refresh_public_story_records() -> void:
	if story_consequence_manager == null:
		return
	for target_id in story_interactable_registry:
		var entry: Dictionary = story_interactable_registry[target_id]
		var item: Node = entry.get("node")
		if item == null or not is_instance_valid(item):
			continue
		var first_text := String(entry.get("first_text", ""))
		var repeat_text := String(entry.get("repeat_text", ""))
		var public_record: String = story_consequence_manager.get_public_record(String(target_id))
		if not public_record.is_empty():
			var update: String = "\n\nPUBLIC CHRONICLE UPDATE: " + public_record
			first_text += update
			repeat_text += update
		item.set("first_text", first_text)
		item.set("repeat_text", repeat_text)

func _on_story_decisions_changed(_summary: String) -> void:
	_refresh_story_world_state()
	_refresh_journal()

func _toggle_hud_details() -> void:
	hud_details_visible = not hud_details_visible
	for detail_label in hud_detail_labels:
		detail_label.visible = hud_details_visible

func _set_margins(container: MarginContainer, amount: int) -> void:
	for side in ["left", "right", "top", "bottom"]:
		container.add_theme_constant_override("margin_" + side, amount)

func _show_dialogue(text: String) -> void:
	dialogue_label.text = text
	dialogue_panel.visible = true

func _queue_errand_message(message: String) -> void:
	call_deferred("_show_dialogue", message)

func _on_world_interaction(target_id: String, _response: String) -> void:
	var standing_before := int(community_profile_manager.get("standing_points")) if community_profile_manager != null else 0
	mission_manager.register_interaction(target_id)
	errand_manager.register_interaction(target_id)
	social_manager.register_interaction(target_id)
	freight_manager.register_interaction(target_id)
	retail_logistics_manager.register_interaction(target_id)
	chapter_manager.register_interaction(target_id)
	var callback_text: String = story_consequence_manager.consume_callback(target_id) if story_consequence_manager != null else ""
	if not callback_text.is_empty():
		_queue_errand_message(callback_text)
	var story_choice: Dictionary = story_consequence_manager.get_decision_for_trigger(target_id) if story_consequence_manager != null else {}
	if not story_choice.is_empty():
		call_deferred("_present_story_choice", story_choice)
	if community_profile_manager != null and int(community_profile_manager.get("standing_points")) != standing_before:
		_save_checkpoint(false)
	_refresh_journal()

func _on_progression_event(event_id: String, points: int, reason: String) -> void:
	if community_profile_manager != null:
		community_profile_manager.award(event_id, points, reason)

func _on_profile_changed(_summary: String) -> void:
	_refresh_journal()

func _on_profile_rank_advanced(_title: String, message: String) -> void:
	_queue_errand_message(message)

func _on_mission_changed(_title: String, _objective: String) -> void:
	_refresh_journal()

func _on_mission_finished(message: String) -> void:
	_show_dialogue(message)
	_save_checkpoint(false)

func _on_chapter_message(message: String) -> void:
	_queue_errand_message(message)
	if (message.begins_with("Chapter ") and message.contains(" completed.")) or message.begins_with("The Town Chronicle is complete."):
		_save_checkpoint(false)

func _save_checkpoint(notify: bool = false) -> void:
	if save_manager == null or player == null or mission_manager == null:
		return
	save_manager.save_game(player, mission_manager, shop_manager, errand_manager, social_manager, freight_manager, retail_logistics_manager, navigation_manager, chapter_manager, notify, community_profile_manager, story_consequence_manager)

func _quit_game() -> void:
	_save_checkpoint(false)
	get_tree().quit()

func _toggle_journal() -> void:
	journal_panel.visible = not journal_panel.visible
	if journal_panel.visible:
		_refresh_journal()

func _refresh_journal() -> void:
	if objective_label == null:
		return
	var sections: Array[String] = ["EMPIRE BAY  |  FIELD NOTES"]
	if chapter_manager != null:
		sections.append("\n━━━━━━━━━━━━━━━━━━━━\nSTORY CAMPAIGN\n" + chapter_manager.get_journal_summary())
	if community_profile_manager != null:
		sections.append("\n━━━━━━━━━━━━━━━━━━━━\n" + community_profile_manager.get_journal_summary())
	if story_consequence_manager != null:
		sections.append("\n━━━━━━━━━━━━━━━━━━━━\n" + story_consequence_manager.get_journal_summary())
	if mission_manager != null:
		sections.append("\n━━━━━━━━━━━━━━━━━━━━\n" + mission_manager.get_journal_summary())
	if errand_manager != null:
		sections.append("\n━━━━━━━━━━━━━━━━━━━━\n" + errand_manager.get_journal_summary())
	if social_manager != null:
		sections.append("\n━━━━━━━━━━━━━━━━━━━━\n" + social_manager.get_journal_summary())
	if community_calendar_manager != null:
		sections.append("\n━━━━━━━━━━━━━━━━━━━━\n" + community_calendar_manager.get_journal_summary())
	if pedestrian_life_manager != null:
		sections.append("\n━━━━━━━━━━━━━━━━━━━━\n" + pedestrian_life_manager.get_journal_summary())
	var resident_routine_notes: Array[String] = []
	for routine_manager in get_tree().get_nodes_in_group("resident_schedules"):
		if is_instance_valid(routine_manager) and routine_manager.has_method("get_journal_summary"):
			resident_routine_notes.append(routine_manager.get_journal_summary())
	if not resident_routine_notes.is_empty():
		sections.append("\n━━━━━━━━━━━━━━━━━━━━\n" + "\n\n".join(resident_routine_notes))
	if freight_manager != null:
		sections.append("\n━━━━━━━━━━━━━━━━━━━━\n" + freight_manager.get_journal_summary())
	if retail_logistics_manager != null:
		sections.append("\n━━━━━━━━━━━━━━━━━━━━\n" + retail_logistics_manager.get_journal_summary())
	if navigation_manager != null:
		var discovered: Array = navigation_manager.get("discovered")
		var waypoint_text := "No active waypoint."
		if player != null and not String(navigation_manager.get("waypoint_id")).is_empty():
			waypoint_text = navigation_manager.get_waypoint_summary(player.global_position)
		sections.append("\n━━━━━━━━━━━━━━━━━━━━\nEXPLORATION\nRegions discovered: %d / %d\n%s" % [
			discovered.size(), navigation_manager.get_locations().size(), waypoint_text
		])
	sections.append("\n━━━━━━━━━━━━━━━━━━━━\nCONTROLS\nE interact  |  J journal  |  R relationships  |  M map\nF5 save  |  F9 load  |  Esc pause")
	objective_label.text = "\n".join(sections)

func _on_cash_changed(amount: int) -> void:
	if wallet_label != null:
		wallet_label.text = "WALLET   $%d" % amount

func _on_pedestrian_encounter_reported(message: String, _first_id: String, _second_id: String) -> void:
	if activity_manager != null:
		activity_manager.queue_priority_event(message)
	if activity_label != null:
		activity_label.text = "NEIGHBORHOOD  |  " + message
	_refresh_journal()

func _on_resident_arrived(character_id: String, location_name: String) -> void:
	if community_calendar_manager != null:
		community_calendar_manager.register_attendee(character_id, location_name)
	if activity_label != null:
		var display_name := character_id.replace("_", " ").capitalize()
		activity_label.text = "COMMUNITY  |  %s has arrived at %s" % [display_name, location_name]

func _on_resident_phase_changed(phase_name: String) -> void:
	if schedule_label != null:
		schedule_label.text = "RESIDENTS  |  " + phase_name.to_upper()
	if activity_manager != null:
		activity_manager.set_phase(phase_name)
	var storefront_text := "PREPARING FOR THE DAY"
	if phase_name == "Gathering in the garden":
		storefront_text = "NEIGHBORHOOD HOURS  |  OPEN"
	elif phase_name == "Around the residential lane":
		storefront_text = "LATE SHOPPING  |  OPEN"
	elif phase_name == "At a community place":
		storefront_text = "COMMUNITY HOURS  |  OPEN"
	for status_sign in storefront_status_labels:
		if is_instance_valid(status_sign):
			status_sign.text = storefront_text

func _on_world_activity_changed(message: String) -> void:
	if activity_label != null:
		activity_label.text = "NEIGHBORHOOD  |  " + message

func _on_community_event_announced(title: String, location: String, description: String) -> void:
	if activity_label != null:
		activity_label.text = "TOWN CALENDAR  |  %s — %s" % [title, location]
	if activity_manager != null:
		activity_manager.queue_priority_event("%s is active at %s. %s" % [title, location, description])
	if dialogue_label != null and dialogue_panel != null and dialogue_panel.visible:
		return
	_refresh_journal()

func _on_community_event_started(event_data: Dictionary) -> void:
	for schedule_manager in get_tree().get_nodes_in_group("resident_schedules"):
		if is_instance_valid(schedule_manager):
			schedule_manager.set_calendar_event(event_data)
	_refresh_journal()

func _on_community_event_ended(event_id: String) -> void:
	for schedule_manager in get_tree().get_nodes_in_group("resident_schedules"):
		if is_instance_valid(schedule_manager):
			schedule_manager.clear_calendar_event(event_id)
	if activity_label != null:
		activity_label.text = "TOWN CALENDAR  |  The current gathering has concluded."
	_refresh_journal()

func _on_inventory_changed(summary: String) -> void:
	if inventory_label != null:
		inventory_label.text = "INVENTORY\n\n" + summary + "\n\nPress I to close."

func _toggle_inventory() -> void:
	inventory_panel.visible = not inventory_panel.visible


func _build_town_cafe(player_ref: CharacterBody3D) -> void:
	# The café extends the civic square eastward without adding a heavy new district.
	_add_flat_surface(Vector3(68, 0.05, -22), Vector2(14, 12), Color(0.32, 0.29, 0.24))
	_add_flat_surface(Vector3(75, 0.045, -22), Vector2(8, 4), Color(0.29, 0.27, 0.23))
	_add_building(Vector3(82, 0, -20), Vector3(16, 9, 12))
	var awning := MeshInstance3D.new()
	var awning_mesh := BoxMesh.new()
	awning_mesh.size = Vector3(13.5, 0.42, 0.9)
	awning.mesh = awning_mesh
	awning.position = Vector3(82, 3.0, -26.25)
	var awning_material := StandardMaterial3D.new()
	awning_material.albedo_color = Color(0.43, 0.20, 0.14)
	awning.material_override = awning_material
	add_child(awning)
	var cafe_sign := Label3D.new()
	cafe_sign.text = "THE CORNER CUP"
	cafe_sign.position = Vector3(82, 4.15, -26.18)
	cafe_sign.font_size = 34
	cafe_sign.modulate = Color(0.98, 0.83, 0.62)
	cafe_sign.rotation.y = PI
	add_child(cafe_sign)
	for side in [-1.0, 1.0]:
		var window := MeshInstance3D.new()
		var window_mesh := BoxMesh.new()
		window_mesh.size = Vector3(3.8, 2.5, 0.12)
		window.mesh = window_mesh
		window.position = Vector3(82 + side * 5.0, 1.75, -26.12)
		var glass := StandardMaterial3D.new()
		glass.albedo_color = Color(0.10, 0.18, 0.19)
		window.material_override = glass
		add_child(window)
	var entrance := StaticBody3D.new()
	entrance.set_script(INTERIOR_PORTAL_SCRIPT)
	entrance.portal_name = "The Corner Cup café"
	entrance.target_id = "enter_corner_cup"
	entrance.destination_position = Vector3(82, -16.8, -23.2)
	entrance.destination_rotation_y = PI
	entrance.position = Vector3(82, 0, -26.5)
	add_child(entrance)
	entrance.setup(player_ref)
	entrance.interacted.connect(_on_world_interaction)
	_build_cafe_interior(player_ref)
	_add_npc("Clara Bennett", "cafe_clara", "I keep the town calendar here. The café is where people catch up on the small things that make a neighborhood feel like home.", Vector3(62, 0, -17))
	_add_npc("Samuel Price", "cafe_samuel", "I stop here after the morning paper. The reading room and this square have made the east end feel lively again.", Vector3(68, -18, -17))


func _build_cafe_interior(player_ref: CharacterBody3D) -> void:
	var x := 82.0
	var y := -18.0
	var z := -20.0
	var wall := Color(0.36, 0.27, 0.21)
	_add_room_box(Vector3(x, y - 0.12, z), Vector3(14, 0.24, 10), Color(0.29, 0.23, 0.18))
	_add_interior_finish(Vector3(x, y, z), 14.0, 10.0, Color(0.43, 0.23, 0.13))
	_add_room_box(Vector3(x, y + 2.0, z + 5.0), Vector3(14, 4, 0.25), wall)
	_add_room_box(Vector3(x - 7.0, y + 2.0, z), Vector3(0.25, 4, 10), wall)
	_add_room_box(Vector3(x + 7.0, y + 2.0, z), Vector3(0.25, 4, 10), wall)
	# Split the street-facing wall around the entrance.
	_add_room_box(Vector3(x - 5.0, y + 2.0, z - 5.0), Vector3(4, 4, 0.25), wall)
	_add_room_box(Vector3(x + 5.0, y + 2.0, z - 5.0), Vector3(4, 4, 0.25), wall)
	# Counter, display case, and two compact seating areas.
	_add_room_box(Vector3(x, y + 0.65, z + 3.2), Vector3(8.5, 1.3, 1.0), Color(0.25, 0.15, 0.10))
	_add_room_box(Vector3(x - 4.2, y + 1.15, z + 2.3), Vector3(1.4, 0.55, 0.8), Color(0.52, 0.35, 0.20))
	for table_x in [x - 3.4, x + 3.4]:
		_add_room_box(Vector3(table_x, y + 0.95, z - 1.0), Vector3(2.0, 0.18, 1.5), Color(0.34, 0.22, 0.14))
		_add_room_box(Vector3(table_x - 0.65, y + 0.45, z - 2.0), Vector3(0.75, 0.9, 0.75), Color(0.25, 0.18, 0.13))
		_add_room_box(Vector3(table_x + 0.65, y + 0.45, z - 2.0), Vector3(0.75, 0.9, 0.75), Color(0.25, 0.18, 0.13))
	var interior_sign := Label3D.new()
	interior_sign.text = "THE CORNER CUP  |  COFFEE & CONVERSATION"
	interior_sign.position = Vector3(x, y + 3.2, z - 4.6)
	interior_sign.font_size = 22
	interior_sign.modulate = Color(0.98, 0.83, 0.62)
	interior_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(interior_sign)
	_add_world_interactable("corner_cup_menu", "Corner Cup menu", "Today's simple menu lists coffee, tea, warm bread, and a rotating soup. The prices are written in chalk beside the counter.", "The menu changes with the season, but the owner keeps the familiar favorites.", Vector3(x - 2.0, y, z + 2.0), "E  READ MENU")
	_add_world_interactable("corner_cup_calendar", "Town café community calendar", "A community calendar lists the reading room discussion, a neighborhood music evening, and a Saturday market.", "Someone has added a note about the next public meeting. The calendar is open to everyone.", Vector3(x + 4.8, y, z - 3.0), "E  READ")
	_add_npc("Miriam Cole", "cafe_miriam", "Welcome to The Corner Cup. Take a seat if you like; the regulars are always happy to share the latest neighborhood news.", Vector3(82, y, z + 1.8))
	var exit_portal := StaticBody3D.new()
	exit_portal.set_script(INTERIOR_PORTAL_SCRIPT)
	exit_portal.portal_name = "the public square"
	exit_portal.target_id = "exit_corner_cup"
	exit_portal.destination_position = Vector3(82, 1.2, -29.0)
	exit_portal.destination_rotation_y = PI
	exit_portal.position = Vector3(x, y, z - 4.2)
	add_child(exit_portal)
	exit_portal.setup(player_ref)
	exit_portal.interacted.connect(_on_world_interaction)


func _build_town_services(player_ref: CharacterBody3D) -> void:
	# A compact civic service building gives the public square a practical destination.
	_add_flat_surface(Vector3(72, 0.045, -38), Vector2(3.0, 30.0), Color(0.34, 0.31, 0.27))
	_add_flat_surface(Vector3(82, 0.05, -57), Vector2(18, 5), Color(0.30, 0.28, 0.24))
	_add_building(Vector3(82, 0, -50), Vector3(16, 9, 12))
	var trim := StandardMaterial3D.new()
	trim.albedo_color = Color(0.22, 0.29, 0.30)
	var sign := Label3D.new()
	sign.text = "BELL STREET POST & CIVIC OFFICE"
	sign.position = Vector3(82, 4.1, -56.15)
	sign.font_size = 23
	sign.modulate = Color(0.96, 0.85, 0.67)
	sign.rotation.y = PI
	add_child(sign)
	for side in [-1.0, 1.0]:
		var window := MeshInstance3D.new()
		var pane := BoxMesh.new()
		pane.size = Vector3(3.0, 2.2, 0.12)
		window.mesh = pane
		window.position = Vector3(82 + side * 5.0, 1.8, -56.1)
		var glass := StandardMaterial3D.new()
		glass.albedo_color = Color(0.12, 0.19, 0.20)
		window.material_override = glass
		add_child(window)
	var entrance := StaticBody3D.new()
	entrance.set_script(INTERIOR_PORTAL_SCRIPT)
	entrance.portal_name = "the Bell Street Post & Civic Office"
	entrance.target_id = "enter_civic_office"
	entrance.destination_position = Vector3(82, -16.8, -53.0)
	entrance.destination_rotation_y = PI
	entrance.position = Vector3(82, 0, -56.5)
	add_child(entrance)
	entrance.setup(player_ref)
	entrance.interacted.connect(_on_world_interaction)
	_build_civic_office_interior(player_ref)
	_add_world_interactable("civic_office_dropbox", "Public post box", "A sturdy blue post box stands outside the civic office. The collection notice lists the afternoon round.", "The collection notice is unchanged. Letters are gathered on the afternoon round.", Vector3(74, 0, -55.0), "E  INSPECT")
	var thomas := _add_npc("Thomas Gray", "civic_courier", "I carry letters and notices between the shops, the civic office, and the homes along Bell Street. You learn a lot about a town from its mail.", Vector3(69, 0, -31))
	var ada := _add_npc("Ada Finch", "town_news_vendor", "The morning paper has the council notes, market announcements, and a short piece about the new reading room.", Vector3(62, 0, -24))
	var civic_routine := RESIDENT_SCHEDULE_SCRIPT.new()
	civic_routine.resident_arrived.connect(_on_resident_arrived)
	add_child(civic_routine)
	civic_routine.setup([
		{"actor": thomas, "home": Vector3(69, 0, -31), "garden": Vector3(72, 0, -43), "lane": Vector3(78, 0, -29)},
		{"actor": ada, "home": Vector3(62, 0, -24), "garden": Vector3(47, 0, -22), "lane": Vector3(65, 0, -34)}
	])


func _build_civic_office_interior(player_ref: CharacterBody3D) -> void:
	var x := 82.0
	var y := -18.0
	var z := -50.0
	var wall := Color(0.32, 0.34, 0.32)
	_add_room_box(Vector3(x, y - 0.12, z), Vector3(14, 0.24, 10), Color(0.27, 0.25, 0.21))
	_add_interior_finish(Vector3(x, y, z), 14.0, 10.0, Color(0.18, 0.25, 0.27))
	_add_room_box(Vector3(x, y + 2.0, z + 5.0), Vector3(14, 4, 0.25), wall)
	_add_room_box(Vector3(x - 7.0, y + 2.0, z), Vector3(0.25, 4, 10), wall)
	_add_room_box(Vector3(x + 7.0, y + 2.0, z), Vector3(0.25, 4, 10), wall)
	# Split the street-facing wall to preserve a clear portal entrance.
	_add_room_box(Vector3(x - 5.0, y + 2.0, z - 5.0), Vector3(4, 4, 0.25), wall)
	_add_room_box(Vector3(x + 5.0, y + 2.0, z - 5.0), Vector3(4, 4, 0.25), wall)
	# Service counter, mail sorting shelves, and a small public waiting area.
	_add_room_box(Vector3(x, y + 0.7, z + 2.7), Vector3(8.5, 1.4, 1.0), Color(0.25, 0.17, 0.12))
	_add_room_box(Vector3(x + 4.8, y + 1.3, z - 1.5), Vector3(2.0, 2.6, 4.5), Color(0.24, 0.20, 0.15))
	_add_room_box(Vector3(x - 4.5, y + 0.55, z - 1.5), Vector3(2.8, 0.18, 1.2), Color(0.34, 0.24, 0.16))
	_add_room_box(Vector3(x - 4.5, y + 0.45, z - 3.0), Vector3(0.8, 0.9, 0.8), Color(0.25, 0.18, 0.13))
	var interior_sign := Label3D.new()
	interior_sign.text = "POST & CIVIC OFFICE"
	interior_sign.position = Vector3(x, y + 3.2, z - 4.6)
	interior_sign.font_size = 25
	interior_sign.modulate = Color(0.96, 0.85, 0.67)
	interior_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(interior_sign)
	_add_world_interactable("civic_service_board", "Civic service information", "The board lists office hours, public meeting dates, parcel collection guidance, and the next neighborhood notice deadline.", "The office board has the latest meeting and collection information.", Vector3(x - 4.2, y, z - 3.8), "E  READ")
	_add_world_interactable("civic_mail_shelves", "Mail sorting shelves", "Rows of labeled pigeonholes hold outgoing notices for local shops and nearby homes. The courier keeps the shelves in order.", "The mail is sorted into its neighborhood routes.", Vector3(x + 4.8, y, z - 1.5), "E  INSPECT")
	_add_npc("Evelyn Ward", "civic_clerk", "Good day. I handle the public notices and parcel enquiries. The information board has the current office hours and meeting dates.", Vector3(x, y, z + 1.0))
	var exit_portal := StaticBody3D.new()
	exit_portal.set_script(INTERIOR_PORTAL_SCRIPT)
	exit_portal.portal_name = "the public square"
	exit_portal.target_id = "exit_civic_office"
	exit_portal.destination_position = Vector3(82, 1.2, -59.0)
	exit_portal.destination_rotation_y = PI
	exit_portal.position = Vector3(x, y, z - 4.2)
	add_child(exit_portal)
	exit_portal.setup(player_ref)
	exit_portal.interacted.connect(_on_world_interaction)


func _build_market_district() -> void:
	# The open-air market fills the remaining Bell Street commercial frontage.
	_add_flat_surface(Vector3(51, 0.045, 47), Vector2(30, 15), Color(0.34, 0.31, 0.26))
	_add_flat_surface(Vector3(51, 0.052, 39.0), Vector2(30, 2.5), Color(0.30, 0.29, 0.25))
	_add_flat_surface(Vector3(51, 0.052, 55.0), Vector2(30, 2.5), Color(0.30, 0.29, 0.25))
	_add_streetlamp(Vector3(37, 0, 42))
	_add_streetlamp(Vector3(65, 0, 42))
	_add_bench(Vector3(51, 0, 54))
	_add_market_stall("BELL STREET PRODUCE", Vector3(41, 0, 47), Color(0.39, 0.27, 0.16), "market_produce", "Produce stall", "Crates display apples, pears, carrots, and greens delivered from nearby farms. A small chalkboard lists the day's seasonal selection.", "The produce seller is sorting the next crate. Fresh deliveries arrive each morning.")
	_add_market_stall("FLOWER & GARDEN", Vector3(51, 0, 47), Color(0.37, 0.25, 0.28), "market_flowers", "Flower and garden stall", "Buckets of cut flowers sit beside seed packets and small gardening tools. The seller knows which plants thrive in the local climate.", "The flower buckets have been refreshed. A handwritten card recommends the hardy late-season varieties.")
	_add_market_stall("HOUSEHOLD GOODS", Vector3(61, 0, 47), Color(0.24, 0.32, 0.34), "market_household", "Household goods stall", "The stall carries simple household wares: folded linens, jars, brushes, and small kitchen items.", "The stallholder has rearranged the display and put out a few new kitchen items.")
	_add_world_interactable("market_noticeboard", "Market noticeboard", "The market board lists stallholders, delivery days, and the Saturday community market. A note reminds visitors to keep the central walkway clear.", "The board has the week's delivery schedule and the next market-day announcement.", Vector3(69, 0, 48), "E  READ")
	_add_npc("George Bell", "market_produce_vendor", "Morning. I bring the produce in from the farms outside town. The best things are usually the simplest and freshest.", Vector3(41, 0, 43.5))
	_add_npc("Lydia Hart", "market_flower_vendor", "Welcome. These flowers came in at first light. I also keep seeds for anyone starting a window box or garden bed.", Vector3(51, 0, 43.5))
	_add_npc("Frank Doyle", "market_goods_vendor", "Have a look around. Most of these useful little things are made nearby, and I can tell you where they came from.", Vector3(61, 0, 43.5))
	# Two lightweight walking loops create foot traffic around, rather than through, the stalls.
	_add_pedestrian("Nora Ellis", "market_pedestrian_nora", Color(0.37, 0.34, 0.40), PackedVector3Array([
		Vector3(34, 0, 54.5), Vector3(47, 0, 54.5), Vector3(66, 0, 54.5), Vector3(72, 0, 48), Vector3(66, 0, 41.5), Vector3(47, 0, 41.5), Vector3(34, 0, 47)
	]))
	_add_pedestrian("Peter Shaw", "market_pedestrian_peter", Color(0.29, 0.37, 0.34), PackedVector3Array([
		Vector3(70, 0, 52), Vector3(66, 0, 56), Vector3(45, 0, 56), Vector3(35, 0, 50), Vector3(35, 0, 43), Vector3(49, 0, 42), Vector3(68, 0, 43)
	]))



func _build_parking_and_roadside_details() -> void:
	# Small off-street bays sit beyond the public-district and market walkways.
	_build_parking_bay(Vector3(92, 0, -38), 12.0, 8.0, [
		{"offset": -3.3, "color": Color(0.34, 0.37, 0.39), "taxi": false},
		{"offset": 3.3, "color": Color(0.72, 0.66, 0.48), "taxi": true}
	])
	_build_parking_bay(Vector3(77, 0, 48), 16.0, 8.0, [
		{"offset": -4.2, "color": Color(0.37, 0.22, 0.18), "taxi": false},
		{"offset": 4.2, "color": Color(0.20, 0.29, 0.34), "taxi": false}
	])
	_build_parking_bay(Vector3(72, 0, 74), 14.0, 8.0, [
		{"offset": 0.0, "color": Color(0.28, 0.34, 0.27), "taxi": false}
	])
	_add_street_bin(Vector3(63, 0, -17))
	_add_street_bin(Vector3(68, 0, 54))
	_add_newspaper_box(Vector3(76, 0, -30))
	_add_planter(Vector3(35, 0, -17))
	_add_planter(Vector3(61, 0, -17))
	_add_bollard_row(Vector3(29, 0, 42), 4)


func _build_parking_bay(center: Vector3, width: float, depth: float, vehicles: Array) -> void:
	_add_flat_surface(center + Vector3(0, 0.035, 0), Vector2(width, depth), Color(0.12, 0.13, 0.13))
	# Painted perimeter and individual stall dividers.
	for side in [-1.0, 1.0]:
		_add_flat_surface(center + Vector3(side * (width * 0.5 - 0.08), 0.07, 0), Vector2(0.12, depth - 0.4), Color(0.78, 0.75, 0.65))
		_add_flat_surface(center + Vector3(0, 0.07, side * (depth * 0.5 - 0.08)), Vector2(width - 0.3, 0.12), Color(0.78, 0.75, 0.65))
	for divider in range(1, vehicles.size()):
		var x_offset := -width * 0.5 + width * float(divider) / float(vehicles.size())
		_add_flat_surface(center + Vector3(x_offset, 0.072, 0), Vector2(0.10, depth - 0.5), Color(0.78, 0.75, 0.65))
	for vehicle_data in vehicles:
		var parked := PARKED_VEHICLE_SCRIPT.new()
		parked.set("paint_color", vehicle_data["color"])
		parked.set("marked_taxi", vehicle_data["taxi"])
		parked.position = center + Vector3(vehicle_data["offset"], 0.08, 0)
		add_child(parked)
	_add_parking_sign(center + Vector3(width * 0.5 + 0.8, 0, -depth * 0.5 + 1.0))


func _add_parking_sign(at: Vector3) -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.045
	pole_mesh.bottom_radius = 0.055
	pole_mesh.height = 2.4
	pole.mesh = pole_mesh
	pole.position = at + Vector3(0, 1.2, 0)
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.15, 0.16, 0.16)
	pole.material_override = metal
	add_child(pole)
	var sign := MeshInstance3D.new()
	var sign_mesh := BoxMesh.new()
	sign_mesh.size = Vector3(0.72, 0.72, 0.10)
	sign.mesh = sign_mesh
	sign.position = at + Vector3(0, 2.35, 0)
	var sign_material := StandardMaterial3D.new()
	sign_material.albedo_color = Color(0.16, 0.28, 0.37)
	sign.material_override = sign_material
	add_child(sign)
	var lettering := Label3D.new()
	lettering.text = "P"
	lettering.position = at + Vector3(0, 2.35, -0.061)
	lettering.font_size = 38
	lettering.modulate = Color(0.96, 0.96, 0.88)
	lettering.rotation.y = PI
	add_child(lettering)


func _add_street_bin(at: Vector3) -> void:
	var bin := MeshInstance3D.new()
	var bin_mesh := CylinderMesh.new()
	bin_mesh.top_radius = 0.42
	bin_mesh.bottom_radius = 0.36
	bin_mesh.height = 0.95
	bin.mesh = bin_mesh
	bin.position = at + Vector3(0, 0.48, 0)
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.20, 0.25, 0.24)
	bin.material_override = metal
	add_child(bin)
	var lid := MeshInstance3D.new()
	var lid_mesh := CylinderMesh.new()
	lid_mesh.top_radius = 0.43
	lid_mesh.bottom_radius = 0.43
	lid_mesh.height = 0.10
	lid.mesh = lid_mesh
	lid.position = at + Vector3(0, 0.98, 0)
	lid.material_override = metal
	add_child(lid)


func _add_newspaper_box(at: Vector3) -> void:
	_add_room_box(at + Vector3(0, 0.85, 0), Vector3(0.72, 1.7, 0.62), Color(0.30, 0.22, 0.15))
	var header := MeshInstance3D.new()
	var header_mesh := BoxMesh.new()
	header_mesh.size = Vector3(0.76, 0.22, 0.66)
	header.mesh = header_mesh
	header.position = at + Vector3(0, 1.78, 0)
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.48, 0.18, 0.13)
	header.material_override = red
	add_child(header)
	var label := Label3D.new()
	label.text = "DAILY NEWS"
	label.position = at + Vector3(0, 1.82, -0.34)
	label.font_size = 12
	label.modulate = Color(0.96, 0.87, 0.68)
	label.rotation.y = PI
	add_child(label)


func _add_planter(at: Vector3) -> void:
	_add_room_box(at + Vector3(0, 0.28, 0), Vector3(2.2, 0.56, 1.1), Color(0.34, 0.23, 0.16))
	var soil := MeshInstance3D.new()
	var soil_mesh := BoxMesh.new()
	soil_mesh.size = Vector3(1.95, 0.12, 0.86)
	soil.mesh = soil_mesh
	soil.position = at + Vector3(0, 0.62, 0)
	var earth := StandardMaterial3D.new()
	earth.albedo_color = Color(0.20, 0.16, 0.11)
	soil.material_override = earth
	add_child(soil)
	for offset in [-0.55, 0.0, 0.55]:
		var shrub := MeshInstance3D.new()
		var shrub_mesh := SphereMesh.new()
		shrub_mesh.radius = 0.36
		shrub_mesh.height = 0.62
		shrub.mesh = shrub_mesh
		shrub.position = at + Vector3(offset, 0.94, 0)
		var leaves := StandardMaterial3D.new()
		leaves.albedo_color = Color(0.20, 0.32, 0.19)
		shrub.material_override = leaves
		add_child(shrub)


func _add_bollard_row(start: Vector3, count: int) -> void:
	for i in range(count):
		var bollard := MeshInstance3D.new()
		var bollard_mesh := CylinderMesh.new()
		bollard_mesh.top_radius = 0.13
		bollard_mesh.bottom_radius = 0.16
		bollard_mesh.height = 0.85
		bollard.mesh = bollard_mesh
		bollard.position = start + Vector3(float(i) * 1.5, 0.43, 0)
		var stone := StandardMaterial3D.new()
		stone.albedo_color = Color(0.29, 0.30, 0.29)
		bollard.material_override = stone
		add_child(bollard)


func _build_service_station(player_ref: CharacterBody3D) -> void:
	# A small roadside station extends the town west without adding a heavy new district.
	_add_flat_surface(Vector3(-70, 0.025, 1), Vector2(40, 12), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(-70, 0.04, -7.5), Vector2(40, 3), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(-70, 0.04, 9.5), Vector2(40, 3), Color(0.31, 0.30, 0.27))
	for x in [-86.0, -78.0, -70.0, -62.0, -54.0]:
		_add_flat_surface(Vector3(x, 0.032, 1), Vector2(3.5, 0.16), Color(0.72, 0.68, 0.52))
	_add_flat_surface(Vector3(-74, 0.03, -12.5), Vector2(9, 15), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(-74, 0.045, -23), Vector2(26, 25), Color(0.22, 0.23, 0.22))
	_add_flat_surface(Vector3(-74, 0.06, -35.4), Vector2(26, 1.2), Color(0.36, 0.34, 0.29))
	_add_streetlamp(Vector3(-91, 0, -8))
	_add_streetlamp(Vector3(-57, 0, -8))

	# Office and workshop sit on opposite sides of a shared forecourt.
	_add_building(Vector3(-84, 0, -31), Vector3(12, 7, 10))
	_add_building(Vector3(-64, 0, -31), Vector3(12, 7, 10))
	_add_room_box(Vector3(-84, 3.8, -36.1), Vector3(5.0, 1.2, 0.18), Color(0.18, 0.27, 0.30))
	_add_room_box(Vector3(-64, 2.0, -36.12), Vector3(7.5, 4.0, 0.18), Color(0.16, 0.18, 0.18))
	_add_room_box(Vector3(-64, 4.15, -36.0), Vector3(8.2, 0.28, 0.35), Color(0.65, 0.61, 0.50))
	_add_room_box(Vector3(-64, 1.6, -36.0), Vector3(8.2, 0.18, 0.35), Color(0.65, 0.61, 0.50))

	var station_sign := Label3D.new()
	station_sign.text = "NORTHLINE SERVICE"
	station_sign.position = Vector3(-84, 4.0, -36.25)
	station_sign.font_size = 24
	station_sign.modulate = Color(0.96, 0.84, 0.64)
	station_sign.rotation.y = PI
	add_child(station_sign)
	var garage_sign := Label3D.new()
	garage_sign.text = "SERVICE BAY"
	garage_sign.position = Vector3(-64, 4.5, -36.25)
	garage_sign.font_size = 22
	garage_sign.modulate = Color(0.96, 0.84, 0.64)
	garage_sign.rotation.y = PI
	add_child(garage_sign)

	# A simple canopy and two visual fuel pumps make the forecourt readable.
	_add_room_box(Vector3(-74, 4.0, -19), Vector3(15, 0.28, 8), Color(0.20, 0.27, 0.29))
	for x in [-80.0, -68.0]:
		for z in [-22.0, -16.0]:
			_add_room_box(Vector3(x, 2.0, z), Vector3(0.16, 4.0, 0.16), Color(0.15, 0.16, 0.16))
	_add_service_pump(Vector3(-78, 0, -19), "station_pump_regular", "Regular pump", "The regular pump is clean and operational. A small sign lists the station's posted service hours.", "The regular pump is ready for the next visitor.")
	_add_service_pump(Vector3(-70, 0, -19), "station_pump_premium", "Premium pump", "The premium pump has a separate nozzle and a faded price board. The station attendant handles all forecourt enquiries.", "The premium pump is available during station hours.")
	_add_world_interactable("station_service_board", "Northline service board", "The board lists forecourt hours, the workshop's inspection schedule, and a note asking drivers to keep the entrance clear.", "The service board still lists the workshop hours and inspection schedule.", Vector3(-74, 0, -9.8), "E  READ")
	_add_world_interactable("station_workshop_door", "Workshop service entrance", "The workshop handles routine vehicle inspections and general maintenance. The mechanic can explain the service schedule inside.", "The workshop is open for routine inspections and general maintenance.", Vector3(-64, 0, -36.4), "E  INSPECT")

	var entrance := StaticBody3D.new()
	entrance.set_script(INTERIOR_PORTAL_SCRIPT)
	entrance.portal_name = "the Northline Service office"
	entrance.target_id = "enter_service_station"
	entrance.destination_position = Vector3(-84, -16.8, -29.0)
	entrance.destination_rotation_y = PI
	entrance.position = Vector3(-84, 0, -36.5)
	add_child(entrance)
	entrance.setup(player_ref)
	entrance.interacted.connect(_on_world_interaction)
	_build_service_station_interior(player_ref)


func _add_service_pump(at: Vector3, target_id: String, display_name: String, first_text: String, repeat_text: String) -> void:
	_add_room_box(at + Vector3(0, 0.68, 0), Vector3(0.9, 1.36, 0.72), Color(0.70, 0.68, 0.59))
	_add_room_box(at + Vector3(0, 1.43, 0), Vector3(0.78, 0.18, 0.62), Color(0.18, 0.25, 0.28))
	_add_room_box(at + Vector3(0, 1.02, -0.38), Vector3(0.48, 0.30, 0.04), Color(0.08, 0.12, 0.13))
	var hose := MeshInstance3D.new()
	var hose_mesh := TorusMesh.new()
	hose_mesh.inner_radius = 0.045
	hose_mesh.outer_radius = 0.075
	hose.mesh = hose_mesh
	hose.position = at + Vector3(0.55, 0.95, 0.05)
	hose.rotation_degrees.x = 90
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color(0.055, 0.06, 0.06)
	hose.material_override = rubber
	add_child(hose)
	_add_world_interactable(target_id, display_name, first_text, repeat_text, at + Vector3(0, 0, -0.8), "E  INSPECT")


func _build_service_station_interior(player_ref: CharacterBody3D) -> void:
	var x := -84.0
	var y := -18.0
	var z := -31.0
	var wall := Color(0.32, 0.34, 0.33)
	_add_room_box(Vector3(x, y - 0.12, z), Vector3(10, 0.24, 12), Color(0.27, 0.25, 0.21))
	_add_interior_architecture_kit(Vector3(x, y, z), 10.0, 12.0, wall)
	_add_room_box(Vector3(x, y + 2.0, z + 6.0), Vector3(10, 4, 0.25), wall)
	_add_room_box(Vector3(x - 5.0, y + 2.0, z), Vector3(0.25, 4, 12), wall)
	_add_room_box(Vector3(x + 5.0, y + 2.0, z), Vector3(0.25, 4, 12), wall)
	# Split the street-facing wall to leave a clear entrance.
	_add_room_box(Vector3(x - 3.5, y + 2.0, z - 6.0), Vector3(3, 4, 0.25), wall)
	_add_room_box(Vector3(x + 3.5, y + 2.0, z - 6.0), Vector3(3, 4, 0.25), wall)
	_add_room_box(Vector3(x, y + 0.72, z + 2.0), Vector3(6.8, 1.44, 0.9), Color(0.24, 0.17, 0.12))
	_add_room_box(Vector3(x - 3.6, y + 1.2, z - 1.0), Vector3(1.0, 2.4, 2.8), Color(0.22, 0.23, 0.22))
	_add_room_box(Vector3(x + 3.6, y + 1.2, z - 1.0), Vector3(1.0, 2.4, 2.8), Color(0.22, 0.23, 0.22))
	var sign := Label3D.new()
	sign.text = "NORTHLINE SERVICE  |  OFFICE"
	sign.position = Vector3(x, y + 3.25, z - 5.6)
	sign.font_size = 20
	sign.modulate = Color(0.96, 0.84, 0.64)
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(sign)
	_add_world_interactable("service_station_counter", "Workshop service counter", "The mechanic's schedule lists routine inspections, tire checks, and general maintenance appointments. The station is a neighborhood stop for local drivers.", "The service counter is quiet between appointments. The mechanic can answer questions about the workshop.", Vector3(x, y, z + 1.2), "E  ASK")
	_add_world_interactable("service_station_records", "Workshop service records", "A ledger records ordinary maintenance visits from residents and delivery drivers. The entries are neatly organized by date.", "The ledger contains the latest routine inspection entries.", Vector3(x - 3.5, y, z - 1.0), "E  READ")
	_add_npc("Leon Mercer", "service_mechanic", "Welcome to Northline Service. I handle routine inspections and general vehicle maintenance. The service board outside lists the workshop hours.", Vector3(x, y, z - 2.5))
	var exit_portal := StaticBody3D.new()
	exit_portal.set_script(INTERIOR_PORTAL_SCRIPT)
	exit_portal.portal_name = "the Northline Service forecourt"
	exit_portal.target_id = "exit_service_station"
	exit_portal.destination_position = Vector3(-84, 1.2, -39.0)
	exit_portal.destination_rotation_y = PI
	exit_portal.position = Vector3(x, y, z - 5.0)
	add_child(exit_portal)
	exit_portal.setup(player_ref)
	exit_portal.interacted.connect(_on_world_interaction)


func _build_traffic_controls() -> void:
	# Two controlled junctions coordinate vehicle signals and marked pedestrian crossings.
	traffic_signal_controller = TRAFFIC_SIGNAL_SCRIPT.new()
	traffic_signal_controller.set("signal_positions", PackedVector3Array([
		Vector3(47.2, 0, 8.0), Vector3(47.2, 0, 27.0), Vector3(-48.0, 0, 27.0)
	]))
	add_child(traffic_signal_controller)
	traffic_signal_controller.signal_state_changed.connect(_on_signal_state_changed)
	for pedestrian in get_tree().get_nodes_in_group("pedestrian_actor"):
		pedestrian.set("crossing_signal_controller", traffic_signal_controller)
	_add_crosswalk_horizontal(42.0, 1.0)
	_add_crosswalk_horizontal(-40.0, 1.0)
	_add_crosswalk_horizontal(42.0, 34.0)
	_add_crosswalk_horizontal(-40.0, 34.0)
	_add_crosswalk_vertical(42.0, 17.5)
	_add_crosswalk_vertical(-40.0, 17.5)


func _add_crosswalk_horizontal(center_x: float, center_z: float) -> void:
	# White transverse bars across an east-west carriageway.
	for offset in range(-5, 6):
		_add_flat_surface(Vector3(center_x + float(offset) * 0.72, 0.065, center_z), Vector2(0.34, 8.0), Color(0.78, 0.77, 0.69))


func _add_crosswalk_vertical(center_x: float, center_z: float) -> void:
	# White transverse bars across a north-south connector.
	for offset in range(-5, 6):
		_add_flat_surface(Vector3(center_x, 0.065, center_z + float(offset) * 0.72), Vector2(8.0, 0.34), Color(0.78, 0.77, 0.69))


func _on_retail_logistics_changed(message: String) -> void:
	if retail_logistics_label != null:
		retail_logistics_label.text = "RETAIL  |  " + message


func _on_signal_state_changed(message: String) -> void:
	if signal_label != null:
		signal_label.text = "SIGNALS  |  " + message


func _build_traffic() -> void:
	# The route follows the existing avenue, both north-south connectors, and Bell Street.
	var traffic := TRAFFIC_SCRIPT.new()
	traffic.set("route_points", PackedVector3Array([
		Vector3(-43, 0, -2.2), Vector3(0, 0, -2.2), Vector3(43, 0, -2.2),
		Vector3(44, 0, 1), Vector3(44, 0, 17.5), Vector3(44, 0, 30.0),
		Vector3(0, 0, 30.0), Vector3(-42, 0, 30.0),
		Vector3(-42, 0, 17.5), Vector3(-42, 0, 1)
	]))
	traffic.set("vehicle_start_indices", PackedInt32Array([0, 3, 6, 8]))
	traffic.set("controlled_waypoint_indices", PackedInt32Array([3, 4, 6]))
	traffic.set("signal_controller", traffic_signal_controller)
	traffic.set("vehicle_colors", [
		Color(0.42, 0.18, 0.14),
		Color(0.18, 0.27, 0.34),
		Color(0.48, 0.42, 0.28),
		Color(0.22, 0.31, 0.25)
	])
	add_child(traffic)
	traffic.traffic_status_changed.connect(_on_traffic_status_changed)


func _on_traffic_status_changed(message: String) -> void:
	if traffic_label != null:
		traffic_label.text = "TRAFFIC  |  " + message


func _build_public_transport() -> void:
	# A compact loop follows the existing main avenue, connector, and secondary street.
	# A matching east-side connector closes the route between the two existing streets.
	_add_flat_surface(Vector3(42, 0.026, 17.5), Vector2(9, 33), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(35.5, 0.04, 17.5), Vector2(2, 33), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(48.5, 0.04, 17.5), Vector2(2, 33), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(0, 0.048, -7.5), Vector2(4.0, 2.2), Color(0.31, 0.30, 0.27))
	_add_bus_stop("MAIN AVENUE", Vector3(0, 0, -7.5), "bus_stop_main", "Main Avenue stop", "The Bell Street Loop stops here beside the main avenue. Buses run continuously between the avenue, market square, and Northline Street.", "The next Bell Street Loop bus will arrive after its circuit of the district.")
	_add_bus_stop("MARKET SQUARE", Vector3(42, 0, 38), "bus_stop_market", "Market Square stop", "This stop serves the open-air market and the east end of Bell Street. The route connects the market with the main avenue and west connector.", "The market stop remains in service. Check the route board for the loop's stops.")
	_add_bus_stop("NORTHLINE STREET", Vector3(0, 0, 38), "bus_stop_northline", "Northline Street stop", "The Northline Street stop is a short walk from the public square, reading room, and civic buildings.", "The Northline Street stop serves the public district throughout the day.")
	_add_bus_stop("WEST CONNECTOR", Vector3(-46, 0, 34), "bus_stop_west", "West Connector stop", "The west connector stop links the secondary street with the original avenue. The bus returns along the same neighborhood loop.", "The west connector remains part of the regular Bell Street Loop.")
	var bus = TOWN_BUS_SCRIPT.new()
	bus.set("route_points", PackedVector3Array([
		Vector3(-40, 0, 1), Vector3(0, 0, 1), Vector3(38, 0, 1),
		Vector3(42, 0, 17.5), Vector3(42, 0, 34), Vector3(0, 0, 34),
		Vector3(-40, 0, 34), Vector3(-40, 0, 17.5)
	]))
	bus.set("stop_names", {
		1: "Main Avenue",
		4: "Market Square",
		5: "Northline Street",
		6: "West Connector"
	})
	add_child(bus)
	bus.route_status_changed.connect(_on_transit_status_changed)


func _add_bus_stop(stop_name: String, at: Vector3, target_id: String, display_name: String, first_text: String, repeat_text: String) -> void:
	# Open-sided shelter: posts, bench, roof, and a readable route marker.
	var x := at.x
	var z := at.z
	_add_room_box(Vector3(x, 1.45, z), Vector3(0.14, 2.9, 0.14), Color(0.13, 0.15, 0.16))
	_add_room_box(Vector3(x + 2.6, 1.45, z), Vector3(0.14, 2.9, 0.14), Color(0.13, 0.15, 0.16))
	_add_room_box(Vector3(x + 1.3, 3.0, z), Vector3(3.0, 0.18, 2.0), Color(0.20, 0.25, 0.27))
	_add_room_box(Vector3(x + 1.3, 0.55, z + 0.35), Vector3(2.2, 0.14, 0.55), Color(0.28, 0.19, 0.12))
	var marker := Label3D.new()
	marker.text = "BUS  |  " + stop_name
	marker.position = Vector3(x + 1.3, 2.35, z - 0.9)
	marker.font_size = 19
	marker.modulate = Color(0.96, 0.86, 0.66)
	marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(marker)
	_add_world_interactable(target_id, display_name, first_text, repeat_text, Vector3(x + 1.3, 0, z - 1.6), "E  READ ROUTE")


func _on_transit_status_changed(message: String) -> void:
	if transit_label != null:
		transit_label.text = "TRANSIT  |  " + message

func _add_market_stall(stall_name: String, center: Vector3, canopy_color: Color, target_id: String, display_name: String, first_text: String, repeat_text: String) -> void:
	# Four simple supports and a flat canopy keep the stalls inexpensive to render.
	var x := center.x
	var z := center.z
	var post_color := Color(0.19, 0.16, 0.13)
	for offset_x in [-2.7, 2.7]:
		for offset_z in [-1.8, 1.8]:
			_add_room_box(Vector3(x + offset_x, 1.45, z + offset_z), Vector3(0.12, 2.9, 0.12), post_color)
	_add_room_box(Vector3(x, 3.0, z), Vector3(5.8, 0.22, 4.0), canopy_color)
	# Cloth edge valance and corner caps make each stall read as a fabric market canopy.
	for stripe in range(7):
		var stripe_x := -2.5 + float(stripe) * 0.83
		var stripe_tint := canopy_color.lightened(0.28) if stripe % 2 == 0 else canopy_color.darkened(0.12)
		_add_room_box(Vector3(x + stripe_x, 2.78, z - 1.96), Vector3(0.78, 0.42, 0.12), stripe_tint)
	for side in [-1.0, 1.0]:
		_add_room_box(Vector3(x + side * 2.76, 2.80, z), Vector3(0.12, 0.42, 3.8), canopy_color.darkened(0.12))
	# Crate stacks, small hanging board and counter trim provide distinct retail silhouettes.
	for crate_index in range(3):
		var crate := MeshInstance3D.new()
		var crate_mesh := BoxMesh.new()
		crate_mesh.size = Vector3(0.72, 0.52, 0.58)
		crate.mesh = crate_mesh
		crate.position = Vector3(x - 1.65 + float(crate_index) * 1.65, 1.72, z + 0.10)
		var crate_material := _facade_material(Color(0.38, 0.25, 0.14).lerp(canopy_color, 0.18))
		crate.material_override = crate_material
		add_child(crate)
	_add_room_box(Vector3(x, 2.28, z - 2.12), Vector3(3.8, 0.10, 0.12), Color(0.16, 0.12, 0.09))
	_add_room_box(Vector3(x, 0.18, z - 1.55), Vector3(5.4, 0.12, 0.92), canopy_color.darkened(0.25))
	_add_room_box(Vector3(x, 0.72, z - 1.55), Vector3(5.2, 1.35, 0.85), Color(0.29, 0.19, 0.12))
	_add_room_box(Vector3(x - 1.55, 1.55, z - 1.55), Vector3(1.0, 0.42, 0.75), canopy_color.lightened(0.22))
	_add_room_box(Vector3(x, 1.55, z - 1.55), Vector3(1.0, 0.42, 0.75), canopy_color.lightened(0.22))
	_add_room_box(Vector3(x + 1.55, 1.55, z - 1.55), Vector3(1.0, 0.42, 0.75), canopy_color.lightened(0.22))
	var sign := Label3D.new()
	sign.text = stall_name
	sign.position = Vector3(x, 2.45, z - 2.05)
	sign.font_size = 18
	sign.modulate = Color(0.98, 0.87, 0.68)
	sign.rotation.y = PI
	add_child(sign)
	_add_world_interactable(target_id, display_name, first_text, repeat_text, Vector3(x, 0, z - 2.8), "E  BROWSE")


func _build_outskirts(player_ref: CharacterBody3D) -> void:
	# A narrow rural spur leaves the west end of Main Avenue and reaches a small hamlet.
	_add_flat_surface(Vector3(-90, 0.025, 35), Vector2(10, 70), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(-97, 0.04, 35), Vector2(2.2, 70), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(-83, 0.04, 35), Vector2(2.2, 70), Color(0.31, 0.30, 0.27))
	for z in range(8, 66, 9):
		_add_flat_surface(Vector3(-90, 0.034, float(z)), Vector2(0.16, 3.2), Color(0.68, 0.64, 0.51))
	# The settlement lane turns east toward the farmhouse, store, and barn.
	_add_flat_surface(Vector3(-60, 0.026, 68), Vector2(60, 8), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(-60, 0.04, 62.5), Vector2(60, 2), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(-60, 0.04, 73.5), Vector2(60, 2), Color(0.31, 0.30, 0.27))
	for x in [-82.0, -73.0, -64.0, -55.0, -46.0, -37.0]:
		_add_flat_surface(Vector3(x, 0.034, 68), Vector2(3.0, 0.14), Color(0.68, 0.64, 0.51))
	_add_streetlamp(Vector3(-96, 0, 55))
	_add_streetlamp(Vector3(-38, 0, 62))

	# Simple roadside trees and low fence runs frame the transition to open country.
	for tree_at in [
		Vector3(-98, 0, 20), Vector3(-98, 0, 39), Vector3(-98, 0, 58),
		Vector3(-81, 0, 18), Vector3(-81, 0, 42), Vector3(-81, 0, 57),
		Vector3(-78, 0, 91), Vector3(-48, 0, 94), Vector3(-29, 0, 91)
	]:
		_add_rural_tree(tree_at)
	_add_rural_fence(Vector3(-79, 0, 88), 5, 3.0)
	_add_rural_fence(Vector3(-44, 0, 88), 4, 3.0)

	# Three small buildings establish a readable settlement silhouette.
	_add_building(Vector3(-70, 0, 82), Vector3(12, 7, 10))
	_add_building(Vector3(-52, 0, 82), Vector3(11, 6, 9))
	_add_building(Vector3(-34, 0, 82), Vector3(14, 7, 11))
	_add_room_box(Vector3(-70, 3.85, 76.85), Vector3(5.2, 0.55, 0.22), Color(0.34, 0.19, 0.13))
	_add_room_box(Vector3(-52, 3.35, 77.25), Vector3(5.0, 0.45, 0.22), Color(0.23, 0.29, 0.25))
	_add_room_box(Vector3(-34, 3.85, 76.35), Vector3(7.0, 0.55, 0.22), Color(0.30, 0.22, 0.16))
	_add_world_interactable("northline_hamlet_store", "Northline General Store", "A small country store serving the farms and scattered homes beyond Bell Street. The hand-written board lists groceries, lamp oil, and weekly delivery days.", "The general store is quiet between deliveries. The owner keeps a chalk list of supplies by the door.", Vector3(-52, 0, 76.0), "E  INSPECT")
	_add_world_interactable("northline_hamlet_barn", "Old Northline Barn", "The barn is used for storing tools, seed sacks, and equipment for the nearby fields. A weathered notice asks visitors to keep the lane clear.", "The barn doors are shut for the evening. The equipment is stored inside.", Vector3(-34, 0, 75.8), "E  INSPECT")
	_add_world_interactable("northline_hamlet_sign", "Northline Hamlet sign", "The painted wooden sign marks the edge of Northline Hamlet. Beyond it, the road continues toward the farms and open countryside.", "The sign points toward the farms beyond the settlement.", Vector3(-88, 0, 64), "E  READ")

	# A modest well and cultivated plot act as the settlement's central landmark.
	_add_room_box(Vector3(-60, 0.18, 91), Vector3(2.2, 0.36, 2.2), Color(0.34, 0.33, 0.29))
	var well_ring := MeshInstance3D.new()
	var well_mesh := CylinderMesh.new()
	well_mesh.top_radius = 0.95
	well_mesh.bottom_radius = 1.05
	well_mesh.height = 1.1
	well_ring.mesh = well_mesh
	well_ring.position = Vector3(-60, 0.9, 91)
	var well_stone := StandardMaterial3D.new()
	well_stone.albedo_color = Color(0.39, 0.38, 0.34)
	well_ring.material_override = well_stone
	add_child(well_ring)
	_add_world_interactable("northline_village_well", "Old village well", "The stone well predates the newer buildings. Residents still gather here to exchange news and leave small notes for one another.", "The old well remains the hamlet's familiar meeting point.", Vector3(-60, 0, 88.8), "E  INSPECT")
	_add_flat_surface(Vector3(-49, 0.025, 94), Vector2(18, 8), Color(0.20, 0.25, 0.16))
	for row in range(3):
		for column in range(5):
			_add_room_box(Vector3(-55 + float(column) * 2.4, 0.16, 91.5 + float(row) * 1.6), Vector3(0.12, 0.18, 0.75), Color(0.30, 0.37, 0.20))

	# Enterable farmhouse with a separate lightweight interior and return portal.
	var entrance := StaticBody3D.new()
	entrance.set_script(INTERIOR_PORTAL_SCRIPT)
	entrance.portal_name = "the Northline farmhouse"
	entrance.target_id = "enter_northline_farmhouse"
	entrance.destination_position = Vector3(-70, -16.8, 82)
	entrance.destination_rotation_y = PI
	entrance.position = Vector3(-70, 0, 76.4)
	add_child(entrance)
	entrance.setup(player_ref)
	entrance.interacted.connect(_on_world_interaction)
	_build_northline_farmhouse_interior(player_ref)

	_add_npc("Mabel Carter", "northline_resident_mabel", "Morning. The road is quiet most days, but the busier town keeps the general store supplied. Make yourself at home around the hamlet.", Vector3(-63, 0, 70))
	_add_npc("Elias Ford", "northline_resident_elias", "I look after the barn and the small field. The old well is where everyone catches up on local news.", Vector3(-39, 0, 70))


func _add_rural_tree(at: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.22
	trunk_mesh.bottom_radius = 0.34
	trunk_mesh.height = 3.2
	trunk.mesh = trunk_mesh
	trunk.position = at + Vector3(0, 1.6, 0)
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.25, 0.18, 0.12)
	trunk.material_override = bark
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.65
	crown_mesh.height = 3.0
	crown.mesh = crown_mesh
	crown.position = at + Vector3(0, 3.8, 0)
	var leaves := StandardMaterial3D.new()
	leaves.albedo_color = Color(0.19, 0.29, 0.17)
	crown.material_override = leaves
	add_child(crown)


func _add_rural_fence(start: Vector3, post_count: int, spacing: float) -> void:
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.30, 0.22, 0.15)
	for i in range(post_count):
		var x := start.x + float(i) * spacing
		var post := MeshInstance3D.new()
		var post_mesh := BoxMesh.new()
		post_mesh.size = Vector3(0.16, 1.15, 0.16)
		post.mesh = post_mesh
		post.position = Vector3(x, 0.58, start.z)
		post.material_override = wood
		add_child(post)
	for rail_y in [0.42, 0.88]:
		var rail := MeshInstance3D.new()
		var rail_mesh := BoxMesh.new()
		rail_mesh.size = Vector3(float(post_count - 1) * spacing, 0.12, 0.10)
		rail.mesh = rail_mesh
		rail.position = Vector3(start.x + float(post_count - 1) * spacing * 0.5, rail_y, start.z)
		rail.material_override = wood
		add_child(rail)


func _build_northline_farmhouse_interior(player_ref: CharacterBody3D) -> void:
	var center := Vector3(-70, -18, 82)
	var wall := Color(0.34, 0.31, 0.26)
	_add_room_box(center + Vector3(0, -0.12, 0), Vector3(10, 0.24, 12), Color(0.25, 0.22, 0.18))
	_add_room_box(center + Vector3(0, 2.0, 6.0), Vector3(10, 4, 0.25), wall)
	_add_room_box(center + Vector3(-5.0, 2.0, 0), Vector3(0.25, 4, 12), wall)
	_add_room_box(center + Vector3(5.0, 2.0, 0), Vector3(0.25, 4, 12), wall)
	_add_room_box(center + Vector3(-3.5, 2.0, -6.0), Vector3(3, 4, 0.25), wall)
	_add_room_box(center + Vector3(3.5, 2.0, -6.0), Vector3(3, 4, 0.25), wall)
	_add_room_box(center + Vector3(-2.6, 0.7, -1.2), Vector3(3.0, 1.4, 1.0), Color(0.29, 0.20, 0.14))
	_add_room_box(center + Vector3(2.5, 0.55, 1.7), Vector3(2.0, 1.1, 1.0), Color(0.28, 0.22, 0.16))
	_add_room_box(center + Vector3(2.5, 0.55, -2.4), Vector3(2.0, 1.1, 1.0), Color(0.28, 0.22, 0.16))
	_add_room_box(center + Vector3(-2.8, 0.65, 3.0), Vector3(1.2, 1.3, 0.8), Color(0.24, 0.25, 0.22))
	_add_world_interactable("northline_farmhouse_note", "Farmhouse kitchen note", "A note on the kitchen table lists the week's market deliveries and reminds the household to check on the garden before the next rain.", "The note still lists the weekly deliveries and garden chores.", center + Vector3(0, 0, 0.5), "E  READ")
	var exit_portal := StaticBody3D.new()
	exit_portal.set_script(INTERIOR_PORTAL_SCRIPT)
	exit_portal.portal_name = "Northline Hamlet lane"
	exit_portal.target_id = "exit_northline_farmhouse"
	exit_portal.destination_position = Vector3(-70, 1.2, 74.5)
	exit_portal.destination_rotation_y = PI
	exit_portal.position = center + Vector3(0, 0, -5.0)
	add_child(exit_portal)
	exit_portal.setup(player_ref)
	exit_portal.interacted.connect(_on_world_interaction)


func _build_farmland(player_ref: CharacterBody3D) -> void:
	# A farm track continues east from the hamlet behind its buildings, avoiding the residential lane.
	_add_flat_surface(Vector3(48, 0.026, 96), Vector2(156, 7), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(48, 0.04, 91.8), Vector2(156, 1.5), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(48, 0.04, 100.2), Vector2(156, 1.5), Color(0.31, 0.30, 0.27))
	for x in range(-24, 125, 12):
		_add_flat_surface(Vector3(float(x), 0.034, 96), Vector2(3.0, 0.14), Color(0.68, 0.64, 0.51))
	_add_streetlamp(Vector3(4, 0, 88))
	_add_streetlamp(Vector3(88, 0, 88))
	_add_streetlamp(Vector3(126, 0, 88))

	# Open fields are low-cost colored surfaces with simple crop rows.
	_add_flat_surface(Vector3(28, 0.018, 119), Vector2(56, 36), Color(0.20, 0.27, 0.16))
	_add_flat_surface(Vector3(94, 0.018, 119), Vector2(56, 36), Color(0.24, 0.29, 0.17))
	for row in range(8):
		var z := 105.0 + float(row) * 4.0
		_add_flat_surface(Vector3(28, 0.038, z), Vector2(50, 0.22), Color(0.34, 0.38, 0.20))
		_add_flat_surface(Vector3(94, 0.038, z), Vector2(50, 0.22), Color(0.34, 0.38, 0.20))
	for x in range(8):
		_add_rural_tree(Vector3(67 + float(x % 4) * 5.0, 0, 107 + float(x / 4) * 18.0))
	_add_rural_fence(Vector3(0, 0, 139), 10, 3.0)
	_add_rural_fence(Vector3(87, 0, 139), 10, 3.0)

	# A compact orchard and packing shed add a distinct destination at the far end of the track.
	for row in range(3):
		for column in range(5):
			var tree_x := 76.0 + float(column) * 6.0
			var tree_z := 112.0 + float(row) * 7.0
			_add_rural_tree(Vector3(tree_x, 0, tree_z))
	_add_building(Vector3(126, 0, 113), Vector3(13, 6, 11))
	_add_room_box(Vector3(126, 3.35, 107.35), Vector3(7.0, 0.45, 0.22), Color(0.29, 0.24, 0.16))
	_add_world_interactable("northline_farm_shed", "Northline farm packing shed", "The packing shed stores crates, baskets, and tools used during the harvest. A slate board lists the week's collection schedule.", "The collection board is updated when the next produce wagon is due.", Vector3(126, 0, 106.2), "E  INSPECT")
	_add_world_interactable("northline_crop_fields", "Northline crop fields", "Rows of seasonal crops stretch across the fields. The farmer keeps the paths clear for the harvest and checks the irrigation channels each morning.", "The crop rows are growing steadily. The next field inspection is noted on the shed board.", Vector3(28, 0, 101), "E  INSPECT")
	_add_world_interactable("northline_orchard", "Northline orchard", "The orchard is planted in tidy rows, with small wooden markers identifying each variety. Harvest baskets are stacked beside the track.", "The orchard is quiet until the next picking day.", Vector3(91, 0, 105), "E  INSPECT")
	_add_world_interactable("northline_track_sign", "Farm track sign", "The sign points toward the Northline crop fields, orchard, and packing shed. The track is maintained by the surrounding farms.", "The farm track continues east toward the orchard and packing shed.", Vector3(8, 0, 96), "E  READ")

	# A short farm-lane spur links the main track to a dedicated produce collection yard.
	_add_flat_surface(Vector3(109, 0.028, 103), Vector2(7, 14), Color(0.12, 0.13, 0.12))
	_add_flat_surface(Vector3(104.8, 0.04, 103), Vector2(1.1, 13), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(113.2, 0.04, 103), Vector2(1.1, 13), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(109, 0.035, 110), Vector2(13, 9), Color(0.27, 0.25, 0.20))
	_add_flat_surface(Vector3(109, 0.052, 105.5), Vector2(10, 0.18), Color(0.76, 0.68, 0.48))
	_add_flat_surface(Vector3(109, 0.052, 114.5), Vector2(10, 0.18), Color(0.76, 0.68, 0.48))

	# Stacked produce crates and a sorting table are visual-only to keep the yard inexpensive.
	_add_rural_crate(Vector3(105.5, 0, 109.0), Color(0.36, 0.23, 0.12))
	_add_rural_crate(Vector3(105.5, 0, 110.5), Color(0.43, 0.29, 0.15))
	_add_rural_crate(Vector3(107.2, 0, 109.0), Color(0.32, 0.25, 0.15))
	_add_rural_crate(Vector3(107.2, 0, 110.5), Color(0.39, 0.27, 0.13))
	_add_room_box(Vector3(112.2, 0.65, 110.8), Vector3(2.8, 1.3, 1.0), Color(0.31, 0.22, 0.13))
	_add_world_interactable("northline_produce_delivery", "Northline produce collection", "The collection yard is where farm crates are weighed, sorted, and loaded for the Bell Street Market. Today's board lists apples, greens, and root vegetables for the next town delivery.", "The next produce wagon is due after the morning sorting round. Empty crates are stacked beside the weighing table.", Vector3(109, 0, 106.8), "E  READ")

	var graham := _add_npc("Graham Pike", "northline_farmer_graham", "I help coordinate the fields and orchard. The packing shed keeps the harvest organized before the produce goes into town.", Vector3(112, 0, 96))
	var iris := _add_npc("Iris Bell", "northline_orchard_iris", "The orchard takes patience. We keep the rows tidy and leave the best fruit for the market deliveries.", Vector3(84, 0, 96))
	var rural_schedule := RESIDENT_SCHEDULE_SCRIPT.new()
	rural_schedule.resident_arrived.connect(_on_resident_arrived)
	rural_schedule.setup([
		{"actor": graham, "home": Vector3(112, 0, 96), "garden": Vector3(109, 0, 108), "lane": Vector3(96, 0, 96)},
		{"actor": iris, "home": Vector3(84, 0, 96), "garden": Vector3(92, 0, 113), "lane": Vector3(84, 0, 103)}
	])
	add_child(rural_schedule)


func _build_riverside_country(player_ref: CharacterBody3D) -> void:
	# Willow Run follows the eastern fields. Its shallow channel is a visual surface,
	# while the existing farm track receives a raised bridge deck across it.
	_add_flat_surface(Vector3(60, 0.026, 97), Vector2(8, 86), Color(0.12, 0.25, 0.29))
	_add_flat_surface(Vector3(54.8, 0.035, 97), Vector2(2.2, 86), Color(0.35, 0.34, 0.27))
	_add_flat_surface(Vector3(65.2, 0.035, 97), Vector2(2.2, 86), Color(0.35, 0.34, 0.27))

	# A simple timber-and-stone bridge preserves the farm track connection.
	_add_flat_surface(Vector3(60, 0.20, 96), Vector2(22, 10), Color(0.29, 0.27, 0.23))
	_add_flat_surface(Vector3(60, 0.225, 91.35), Vector2(20, 0.22), Color(0.68, 0.59, 0.43))
	_add_flat_surface(Vector3(60, 0.225, 100.65), Vector2(20, 0.22), Color(0.68, 0.59, 0.43))
	for x in [51.0, 55.0, 59.0, 63.0, 67.0, 71.0]:
		_add_flat_surface(Vector3(x, 0.235, 96), Vector2(0.16, 8.7), Color(0.43, 0.32, 0.22))
	_add_room_box(Vector3(54, -0.8, 96), Vector3(1.8, 2.2, 8.5), Color(0.35, 0.34, 0.31))
	_add_room_box(Vector3(66, -0.8, 96), Vector3(1.8, 2.2, 8.5), Color(0.35, 0.34, 0.31))
	_add_world_interactable("willow_run_bridge", "Willow Run bridge", "The timber deck carries the Northline farm track over Willow Run. Stone supports keep the crossing above the seasonal water.", "The bridge remains the main farm-track crossing between the western fields and the orchard road.", Vector3(60, 0, 90.5), "E  INSPECT")

	# A narrow riverside footpath, resting place, and local landmarks make the waterway a destination.
	_add_flat_surface(Vector3(49.2, 0.045, 97), Vector2(2.2, 78), Color(0.43, 0.39, 0.30))
	_add_flat_surface(Vector3(49.2, 0.052, 65), Vector2(9, 8), Color(0.34, 0.32, 0.25))
	_add_bench(Vector3(46.8, 0, 65))
	_add_streetlamp(Vector3(45.5, 0, 67))
	_add_rural_tree(Vector3(45.5, 0, 76))
	_add_rural_tree(Vector3(45.5, 0, 116))
	_add_rural_tree(Vector3(45.5, 0, 128))
	_add_world_interactable("willow_run_waterway", "Willow Run waterway", "Willow Run winds down from the northern hills and supplies the surrounding farms. Smooth stones and reeds mark the shallow banks.", "The water moves slowly beneath the bridge. The riverside path continues north and south along the western bank.", Vector3(50.5, 0, 73), "E  INSPECT")
	_add_world_interactable("willow_bend_rest", "Willow Bend rest stop", "A quiet stopping place beside the water, used by farm workers walking between the hamlet and the fields.", "The bench looks out over Willow Run and the old bridge.", Vector3(49.2, 0, 62), "E  INSPECT")
	_add_world_interactable("northline_river_marker", "Northline riverside marker", "A painted waymarker identifies the Willow Run footpath and the bridge crossing toward the orchard and produce yard.", "The marker points back toward Northline Hamlet and east toward the farm track.", Vector3(49.2, 0, 124), "E  READ")


func _build_lakeside_settlement(player_ref: CharacterBody3D) -> void:
	# A quiet lake and its access lane sit west of the farm fields, inside the expanded countryside.
	_add_flat_surface(Vector3(-111, 0.026, 113), Vector2(34, 28), Color(0.10, 0.23, 0.28))
	_add_flat_surface(Vector3(-111, 0.035, 97.5), Vector2(40, 2.4), Color(0.36, 0.34, 0.27))
	_add_flat_surface(Vector3(-111, 0.035, 128.5), Vector2(40, 2.4), Color(0.36, 0.34, 0.27))

	# A compact dirt-and-gravel lane links the existing hamlet road to the lake shore.
	_add_flat_surface(Vector3(-103, 0.03, 83), Vector2(7, 32), Color(0.20, 0.19, 0.16))
	_add_flat_surface(Vector3(-108, 0.04, 98), Vector2(17, 2.0), Color(0.34, 0.31, 0.25))
	_add_flat_surface(Vector3(-103, 0.04, 67), Vector2(7, 3.0), Color(0.20, 0.19, 0.16))
	_add_rural_fence(Vector3(-119, 0, 83), 6, 2.5)
	_add_rural_tree(Vector3(-126, 0, 88))
	_add_rural_tree(Vector3(-128, 0, 119))
	_add_rural_tree(Vector3(-91, 0, 126))

	# Lakeside cabins and a small working hut form a separate rural destination.
	_add_building(Vector3(-91, 0, 105), Vector3(10, 6, 9))
	_add_room_box(Vector3(-91, 3.15, 100.35), Vector3(6.5, 0.35, 0.22), Color(0.28, 0.20, 0.14))
	_add_world_interactable("willow_lake_cabin", "Willow Lake cabin", "The small lakeside cabin belongs to a family who help maintain the shore path. A weathered notice lists the quiet hours and local walking routes.", "The cabin is kept tidy, with a fresh route notice pinned beside the door.", Vector3(-91, 0, 99.8), "E  INSPECT")
	_add_building(Vector3(-124, 0, 103), Vector3(8, 5, 7))
	_add_world_interactable("willow_lake_fishing_hut", "Lakeside fishing hut", "The hut stores baskets, oars, and simple shoreline equipment. Its owner asks visitors to leave the dock clear for the small boats.", "The fishing hut is quiet. A handwritten tide and weather note hangs by the door.", Vector3(-124, 0, 99.2), "E  INSPECT")

	# Timber dock: surface, side rails, support posts, and a simple visual-only rowboat.
	_add_flat_surface(Vector3(-111, 0.18, 112), Vector2(4.2, 15), Color(0.31, 0.23, 0.16))
	for x in [-113.0, -109.0]:
		for z in [106.0, 110.0, 114.0, 118.0]:
			_add_room_box(Vector3(x, -0.35, z), Vector3(0.22, 1.1, 0.22), Color(0.25, 0.18, 0.12))
	for z in [104.8, 119.2]:
		_add_room_box(Vector3(-111, 0.48, z), Vector3(4.2, 0.16, 0.18), Color(0.43, 0.31, 0.20))
	for plank in range(7):
		_add_flat_surface(Vector3(-111, 0.285, 106.5 + float(plank) * 1.8), Vector2(3.8, 0.12), Color(0.48, 0.35, 0.22))
	_add_room_box(Vector3(-116.5, 0.48, 115.5), Vector3(3.8, 0.12, 1.5), Color(0.23, 0.20, 0.16))
	_add_room_box(Vector3(-116.5, 0.9, 115.5), Vector3(2.6, 0.75, 0.85), Color(0.30, 0.22, 0.15))
	_add_world_interactable("willow_lake_dock", "Willow Lake boat dock", "The narrow timber dock is used for short, calm-water trips and shoreline maintenance. The rowboat is tied up until the weather clears.", "The rowboat remains secured beside the dock. The lake is calm, and the shore path is open.", Vector3(-111, 0, 102.5), "E  INSPECT")

	# Scenic seating, a route board, and a small visual boat complete the lakeside stop.
	_add_bench(Vector3(-96, 0, 117))
	_add_streetlamp(Vector3(-95, 0, 112))
	_add_world_interactable("willow_lake_overlook", "Willow Lake overlook", "From this rise the whole lake is visible, with the Northline hills beyond the far bank. The path loops back toward the hamlet.", "The overlook is a peaceful place to watch the light move across the water.", Vector3(-96, 0, 121), "E  LOOK")
	_add_world_interactable("willow_lake_route_board", "Willow Lake route board", "The board marks the lakeside cabin, fishing hut, public dock, and the connecting path back to Northline Hamlet.", "The route board still points back toward the hamlet and along the lake shore.", Vector3(-103, 0, 94), "E  READ")

	var boat_hull := MeshInstance3D.new()
	var hull_mesh := BoxMesh.new()
	hull_mesh.size = Vector3(2.0, 0.38, 4.8)
	boat_hull.mesh = hull_mesh
	boat_hull.position = Vector3(-116.5, 0.12, 122.5)
	boat_hull.rotation.y = -0.18
	var hull_material := StandardMaterial3D.new()
	hull_material.albedo_color = Color(0.28, 0.20, 0.14)
	boat_hull.material_override = hull_material
	add_child(boat_hull)
	var seat := MeshInstance3D.new()
	var seat_mesh := BoxMesh.new()
	seat_mesh.size = Vector3(1.4, 0.18, 0.25)
	seat.mesh = seat_mesh
	seat.position = Vector3(-116.5, 0.42, 122.5)
	seat.material_override = hull_material
	add_child(seat)

	var fisherman := _add_npc("Caleb Turner", "willow_lake_caleb", "I keep the dock in order and look after the little rowboat. The lake is best enjoyed slowly; the shore path has a fine view of the hills.", Vector3(-101, 0, 109))
	var caretaker := _add_npc("Nora Whitaker", "willow_lake_nora", "I maintain the cabin and the route board. Visitors are welcome as long as they leave the dock clear and respect the quiet shore.", Vector3(-94, 0, 103))
	var lakeside_schedule := RESIDENT_SCHEDULE_SCRIPT.new()
	lakeside_schedule.resident_arrived.connect(_on_resident_arrived)
	lakeside_schedule.setup([
		{"actor": fisherman, "home": Vector3(-101, 0, 109), "garden": Vector3(-111, 0, 102), "lane": Vector3(-96, 0, 117), "public": Vector3(-111, 0, 134), "public_name": "Willow Lake"},
		{"actor": caretaker, "home": Vector3(-94, 0, 103), "garden": Vector3(-96, 0, 121), "lane": Vector3(-103, 0, 94), "public": Vector3(-111, 0, 134), "public_name": "Willow Lake"}
	])
	add_child(lakeside_schedule)



func _build_willow_lake_recreation(player_ref: CharacterBody3D) -> void:
	# A low-impact recreation loop follows the western shore and connects to the existing lake paths.
	_add_flat_surface(Vector3(-132.5, 0.045, 113), Vector2(2.8, 30), Color(0.35, 0.33, 0.27))
	_add_flat_surface(Vector3(-121.5, 0.05, 131.5), Vector2(22, 2.8), Color(0.35, 0.33, 0.27))
	_add_flat_surface(Vector3(-132.5, 0.055, 98.5), Vector2(8, 3.0), Color(0.35, 0.33, 0.27))
	_add_flat_surface(Vector3(-132.5, 0.055, 128.5), Vector2(8, 3.0), Color(0.35, 0.33, 0.27))

	# Trail markers and resting points make the lakeside loop easy to follow.
	for marker_z in [101.0, 109.0, 117.0, 125.0]:
		_add_room_box(Vector3(-134.1, 0.72, marker_z), Vector3(0.18, 1.44, 0.18), Color(0.27, 0.22, 0.15))
		_add_room_box(Vector3(-134.1, 1.48, marker_z), Vector3(0.62, 0.28, 0.12), Color(0.66, 0.57, 0.37))
	_add_bench(Vector3(-130.0, 0, 108))
	_add_bench(Vector3(-130.0, 0, 124))
	_add_streetlamp(Vector3(-136.0, 0, 105))
	_add_streetlamp(Vector3(-136.0, 0, 127))

	# A small birdwatching shelter and interpretive board sit back from the water.
	_add_flat_surface(Vector3(-136.0, 0.04, 117), Vector2(6, 7), Color(0.25, 0.29, 0.22))
	_add_room_box(Vector3(-136.0, 2.55, 117), Vector3(5.5, 0.2, 6.5), Color(0.24, 0.22, 0.17))
	for support_x in [-138.4, -133.6]:
		for support_z in [114.2, 119.8]:
			_add_room_box(Vector3(support_x, 1.25, support_z), Vector3(0.14, 2.5, 0.14), Color(0.25, 0.20, 0.14))
	_add_world_interactable("willow_lake_bird_hide", "Willow Lake birdwatching shelter", "The sheltered viewing point looks across the quiet western edge of the lake. A small guide identifies common shoreline birds and asks visitors to observe from the path.", "The birdwatching shelter remains a quiet place to observe the lake without disturbing the shoreline.", Vector3(-136, 0, 121), "E  LOOK")
	_add_world_interactable("willow_lake_nature_board", "Willow Lake nature guide", "The nature guide describes the lake's reed beds, seasonal birdlife, and the importance of keeping the shore clean. The marked loop connects the cabin path, west-bank shelter, and north-shore rest area.", "The nature guide still marks the public walking loop and the lakeside viewing points.", Vector3(-126.5, 0, 132), "E  READ")

	# North-shore recreation green with a picnic table and open-air community notice point.
	_add_flat_surface(Vector3(-111, 0.035, 134.5), Vector2(23, 7), Color(0.25, 0.31, 0.21))
	_add_room_box(Vector3(-111, 0.62, 134.5), Vector3(2.4, 0.16, 1.2), Color(0.30, 0.22, 0.14))
	for leg_x in [-111.8, -110.2]:
		for leg_z in [134.1, 134.9]:
			_add_room_box(Vector3(leg_x, 0.3, leg_z), Vector3(0.12, 0.6, 0.12), Color(0.22, 0.18, 0.13))
	_add_bench(Vector3(-119, 0, 134))
	_add_bench(Vector3(-103, 0, 134))
	_add_world_interactable("willow_lake_recreation_green", "Willow Lake recreation green", "A small public green provides space for a quiet picnic and a pause along the lakeside walking loop. Please keep the path open for other visitors.", "The recreation green is maintained as a shared resting place for walkers and families.", Vector3(-111, 0, 137), "E  INSPECT")
	_add_world_interactable("willow_lake_loop_marker", "Willow Lake walking loop", "The marked loop follows the west bank, joins the north-shore rest area, and returns along the existing cabin and dock paths. Benches and the birdwatching shelter are placed along the route.", "The loop remains open. Follow the small wooden markers back toward the cabin and hamlet access lane.", Vector3(-132.5, 0, 94.5), "E  READ")

	var caretaker := _add_npc("Olivia Marsh", "willow_lake_recreation_olivia", "I help keep the lakeside paths and picnic green tidy. The west-bank loop is an easy walk, and the birdwatching shelter is a good place to pause.", Vector3(-130, 0, 113))
	var visitor := _add_npc("George Ellis", "willow_lake_walker_george", "I come out here for the lake loop. The benches and viewing shelter make it a pleasant route, and the nature guide explains what lives along the shore.", Vector3(-111, 0, 134))
	var recreation_schedule := RESIDENT_SCHEDULE_SCRIPT.new()
	recreation_schedule.resident_arrived.connect(_on_resident_arrived)
	recreation_schedule.setup([
		{"actor": caretaker, "home": Vector3(-130, 0, 113), "garden": Vector3(-111, 0, 134), "lane": Vector3(-136, 0, 117)},
		{"actor": visitor, "home": Vector3(-111, 0, 134), "garden": Vector3(-130, 0, 124), "lane": Vector3(-130, 0, 108)}
	])
	add_child(recreation_schedule)


func _build_woodland_trail(player_ref: CharacterBody3D) -> void:
	# A narrow woodland lane branches west from the Northline Hamlet road.
	_add_flat_surface(Vector3(-108, 0.03, 35), Vector2(40, 6), Color(0.19, 0.18, 0.15))
	_add_flat_surface(Vector3(-128, 0.032, 59), Vector2(6, 48), Color(0.19, 0.18, 0.15))
	_add_flat_surface(Vector3(-128, 0.045, 82), Vector2(15, 8), Color(0.31, 0.29, 0.23))
	_add_flat_surface(Vector3(-117, 0.05, 76), Vector2(12, 12), Color(0.28, 0.27, 0.21))
	_add_flat_surface(Vector3(-128, 0.05, 46), Vector2(12, 10), Color(0.30, 0.28, 0.22))

	# Dense but inexpensive tree placement frames the trail and keeps a clear walking corridor.
	for z in range(35, 91, 8):
		_add_rural_tree(Vector3(-136, 0, float(z)))
		_add_rural_tree(Vector3(-120, 0, float(z) + 3.0))
	for z in [43.0, 57.0, 71.0, 85.0]:
		_add_rural_tree(Vector3(-113, 0, z))
		_add_rural_tree(Vector3(-139, 0, z + 4.0))
	_add_rural_fence(Vector3(-116, 0, 39), 5, 2.0)
	_add_streetlamp(Vector3(-122, 0, 48))
	_add_bench(Vector3(-116.5, 0, 77))

	# A small ranger cabin serves as the trail's staffed information point.
	_add_building(Vector3(-119, 0, 48), Vector3(9, 5.5, 8))
	_add_room_box(Vector3(-119, 2.9, 43.85), Vector3(6.5, 0.3, 0.2), Color(0.29, 0.20, 0.13))
	_add_world_interactable("northline_ranger_cabin", "Northline ranger cabin", "The cabin is a base for maintaining the woodland paths. A simple map shows the forest loop, clearing, and return route to the hamlet.", "The ranger cabin remains open as an information point. The trail map is kept up to date.", Vector3(-119, 0, 43.2), "E  INSPECT")
	_add_world_interactable("northline_woodland_trail", "Northline woodland trail", "A marked footpath winds between the trees. Small wooden markers help walkers follow the loop without disturbing the surrounding woodland.", "The woodland path continues north toward the clearing and bends back toward the ranger cabin.", Vector3(-128, 0, 61), "E  INSPECT")
	_add_world_interactable("northline_forest_clearing", "Forest clearing", "The trees open onto a quiet clearing with a bench and a view of the surrounding hills. It is a popular resting point for walkers.", "The clearing is quiet. The trail markers point back toward the ranger cabin and Northline Hamlet.", Vector3(-117, 0, 76), "E  LOOK")
	_add_world_interactable("northline_woodland_waymarker", "Woodland route marker", "The marker identifies the ranger cabin, forest clearing, and the connecting path back to Northline Hamlet.", "The route marker points south toward the hamlet and north toward the forest clearing.", Vector3(-128, 0, 84), "E  READ")

	var ranger := _add_npc("Martin Hale", "northline_ranger_martin", "I look after the woodland paths and keep the route markers in order. The clearing is a good place to pause before heading back to the hamlet.", Vector3(-119, 0, 53))
	var guide := _add_npc("Sylvia Reed", "northline_woodland_sylvia", "I walk the forest loop most mornings. The trees make a welcome break from the open fields and busy market road.", Vector3(-116, 0, 75))
	var woodland_schedule := RESIDENT_SCHEDULE_SCRIPT.new()
	woodland_schedule.resident_arrived.connect(_on_resident_arrived)
	woodland_schedule.setup([
		{"actor": ranger, "home": Vector3(-119, 0, 53), "garden": Vector3(-117, 0, 76), "lane": Vector3(-128, 0, 61)},
		{"actor": guide, "home": Vector3(-116, 0, 75), "garden": Vector3(-128, 0, 84), "lane": Vector3(-119, 0, 53)}
	])
	add_child(woodland_schedule)


func _build_mountain_lodge(player_ref: CharacterBody3D) -> void:
	# A winding gravel road climbs the western edge of the map to a hilltop lodge.
	_add_flat_surface(Vector3(-88, 0.035, 20), Vector2(8, 34), Color(0.20, 0.19, 0.16))
	_add_flat_surface(Vector3(-95, 0.045, 4), Vector2(22, 8), Color(0.23, 0.21, 0.18))
	_add_flat_surface(Vector3(-103, 0.055, -12), Vector2(8, 30), Color(0.23, 0.21, 0.18))
	_add_flat_surface(Vector3(-111, 0.065, -26), Vector2(24, 8), Color(0.23, 0.21, 0.18))
	_add_flat_surface(Vector3(-122, 0.075, -43), Vector2(8, 30), Color(0.23, 0.21, 0.18))
	_add_flat_surface(Vector3(-128, 0.09, -58), Vector2(22, 8), Color(0.25, 0.23, 0.19))
	_add_flat_surface(Vector3(-128, 0.095, -76), Vector2(8, 28), Color(0.25, 0.23, 0.19))
	_add_flat_surface(Vector3(-128, 0.11, -90), Vector2(24, 8), Color(0.29, 0.27, 0.22))

	# Hillside vegetation and simple roadside markers frame the ascent.
	for z in [10.0, -3.0, -18.0, -34.0, -50.0, -68.0, -84.0]:
		_add_rural_tree(Vector3(-113, 0, z))
		_add_rural_tree(Vector3(-139, 0, z + 5.0))
	_add_rural_fence(Vector3(-119, 0, -7), 5, 2.0)
	_add_rural_fence(Vector3(-137, 0, -55), 4, 2.0)
	_add_streetlamp(Vector3(-121, 0, -18))
	_add_streetlamp(Vector3(-121, 0, -61))
	_add_world_interactable("northline_mountain_road", "Northline mountain road", "The gravel road climbs in a series of bends toward the ridge lodge. Painted markers identify the lower woodland turn and the upper lookout.", "The mountain road remains open. Take the marked bends slowly and follow the lodge signs.", Vector3(-103, 0, -22), "E  READ")

	# Hilltop lodge and overlook occupy a small plateau within the existing ground boundary.
	_add_flat_surface(Vector3(-128, 0.13, -91), Vector2(34, 25), Color(0.36, 0.33, 0.27))
	_add_building(Vector3(-128, 0, -93), Vector3(14, 7, 11))
	_add_room_box(Vector3(-128, 3.65, -98.4), Vector3(10, 0.35, 0.2), Color(0.28, 0.20, 0.13))
	_add_flat_surface(Vector3(-128, 0.16, -76), Vector2(20, 12), Color(0.39, 0.36, 0.29))
	_add_bench(Vector3(-120, 0, -76))
	_add_bench(Vector3(-136, 0, -76))
	_add_streetlamp(Vector3(-118, 0, -83))
	_add_world_interactable("northline_hilltop_lookout", "Northline hilltop lookout", "The ridge opens onto a broad view of the valley, the farm fields, Willow Run, and the distant lake. A simple timber rail marks the safe edge of the viewing area.", "The lookout remains quiet. The valley and the Northline countryside are visible below.", Vector3(-128, 0, -70), "E  LOOK")
	_add_world_interactable("northline_lodge_notice", "Ridgeview Lodge notice", "The lodge notice lists walking routes, visitor hours, and a reminder to keep the hilltop paths clear.", "The lodge notice is unchanged. The lower road leads back toward the woodland and hamlet.", Vector3(-128, 0, -86), "E  READ")
	_add_world_interactable("northline_lodge_veranda", "Ridgeview Lodge veranda", "The veranda has a few chairs and a sheltered view across the valley. Visitors often stop here after the climb.", "The veranda is a sheltered place to rest before returning down the mountain road.", Vector3(-119, 0, -91), "E  INSPECT")

	# A small decorative signpost and lodge staff make the ridge feel inhabited.
	_add_room_box(Vector3(-139, 1.1, -70), Vector3(0.18, 2.2, 0.18), Color(0.27, 0.20, 0.13))
	_add_room_box(Vector3(-137.8, 1.8, -70), Vector3(2.4, 0.12, 0.5), Color(0.48, 0.37, 0.22))
	var host := _add_npc("Eleanor Finch", "ridgeview_host_eleanor", "Welcome to Ridgeview Lodge. The road is a little winding, but the lookout makes the climb worthwhile. There is a route board by the veranda.", Vector3(-122, 0, -89))
	var walker := _add_npc("Daniel Cross", "ridgeview_walker_daniel", "I come up here for the view whenever the weather is clear. The woodland trail below is a pleasant way back to Northline.", Vector3(-136, 0, -74))
	var ridge_schedule := RESIDENT_SCHEDULE_SCRIPT.new()
	ridge_schedule.resident_arrived.connect(_on_resident_arrived)
	ridge_schedule.setup([
		{"actor": host, "home": Vector3(-122, 0, -89), "garden": Vector3(-128, 0, -76), "lane": Vector3(-119, 0, -91)},
		{"actor": walker, "home": Vector3(-136, 0, -74), "garden": Vector3(-128, 0, -70), "lane": Vector3(-128, 0, -86)}
	])
	add_child(ridge_schedule)



func _build_ridgeview_wildlife_reserve(player_ref: CharacterBody3D) -> void:
	# A signed footpath branches from the existing mountain road to a protected meadow.
	_add_flat_surface(Vector3(-102, 0.045, -26), Vector2(22, 2.8), Color(0.39, 0.35, 0.27))
	_add_flat_surface(Vector3(-91, 0.05, -43), Vector2(2.8, 34), Color(0.39, 0.35, 0.27))
	_add_flat_surface(Vector3(-91, 0.055, -61), Vector2(2.8, 10), Color(0.39, 0.35, 0.27))
	_add_flat_surface(Vector3(-98, 0.055, -74), Vector2(14, 2.8), Color(0.39, 0.35, 0.27))
	_add_flat_surface(Vector3(-91, 0.055, -84), Vector2(2.8, 20), Color(0.39, 0.35, 0.27))
	_add_flat_surface(Vector3(-81, 0.055, -74), Vector2(20, 2.8), Color(0.39, 0.35, 0.27))
	_add_flat_surface(Vector3(-81, 0.055, -66), Vector2(2.8, 16), Color(0.39, 0.35, 0.27))

	# Meadow habitat, shallow pond, and a planted woodland edge.
	_add_flat_surface(Vector3(-91, 0.025, -73), Vector2(25, 23), Color(0.22, 0.31, 0.19))
	_add_flat_surface(Vector3(-97, 0.04, -77), Vector2(6.5, 4.2), Color(0.12, 0.25, 0.29))
	for tree_at in [
		Vector3(-105, 0, -64), Vector3(-103, 0, -84), Vector3(-96, 0, -88),
		Vector3(-82, 0, -87), Vector3(-74, 0, -79), Vector3(-74, 0, -62),
		Vector3(-101, 0, -60), Vector3(-84, 0, -59)
	]:
		_add_rural_tree(tree_at)
	_add_rural_fence(Vector3(-105, 0, -88), 5, 3.0)
	_add_rural_fence(Vector3(-75, 0, -57), 5, 2.0)

	# Raised observation deck and a quiet, sheltered wildlife viewing point.
	_add_room_box(Vector3(-80, 0.28, -74), Vector3(7.0, 0.42, 5.0), Color(0.31, 0.23, 0.15))
	for support_x in [-82.8, -77.2]:
		for support_z in [-75.8, -72.2]:
			_add_room_box(Vector3(support_x, -0.42, support_z), Vector3(0.18, 1.0, 0.18), Color(0.24, 0.18, 0.12))
	for rail_x in [-83.3, -76.7]:
		_add_room_box(Vector3(rail_x, 1.05, -74), Vector3(0.12, 1.1, 4.8), Color(0.28, 0.20, 0.13))
	_add_bench(Vector3(-80, 0.5, -74))
	_add_world_interactable("ridgeview_reserve_observation_deck", "Ridgeview reserve observation deck", "The raised deck overlooks the meadow and pond. Visitors are asked to keep voices low and observe wildlife from the marked platform.", "The observation deck remains open. The best views are from the marked platform, away from the pond edge.", Vector3(-80, 0, -70.8), "E  OBSERVE")

	_add_flat_surface(Vector3(-101, 0.045, -75), Vector2(6, 7), Color(0.29, 0.30, 0.22))
	_add_room_box(Vector3(-101, 2.4, -75), Vector3(5.5, 0.18, 6.5), Color(0.25, 0.21, 0.16))
	for support_x in [-103.3, -98.7]:
		for support_z in [-77.6, -72.4]:
			_add_room_box(Vector3(support_x, 1.2, support_z), Vector3(0.14, 2.4, 0.14), Color(0.24, 0.19, 0.13))
	_add_world_interactable("ridgeview_wildlife_hide", "Meadow wildlife hide", "This screened shelter gives visitors a quiet view toward the pond and meadow. The reserve guide asks everyone to remain behind the viewing rail and leave animals undisturbed.", "The hide is a quiet observation point. Please keep the approach clear and leave the habitat undisturbed.", Vector3(-101, 0, -70.8), "E  LOOK")
	_add_world_interactable("ridgeview_reserve_habitat", "Meadow and pond habitat", "The reserve protects a small pond, grassland, and woodland edge. The habitat guide explains how reeds, wildflowers, and native trees provide food and shelter for local wildlife.", "The habitat remains protected. The marked loop links the pond, meadow, observation deck, and woodland edge.", Vector3(-91, 0, -80.8), "E  READ")
	_add_world_interactable("ridgeview_reserve_survey", "Community wildlife survey board", "The volunteer survey records bird sightings, seasonal plant changes, and pond conditions. Visitors can contribute observations by noting the date, location, and species they recognise without disturbing the animals.", "The survey board is ready for new sightings. Volunteers review observations during the weekly nature walk.", Vector3(-91, 0, -59.2), "E  READ")
	_add_bench(Vector3(-91, 0, -86))
	_add_streetlamp(Vector3(-106, 0, -70))
	_add_streetlamp(Vector3(-72, 0, -72))

	# Small, static low-poly birds provide inexpensive visual wildlife without simulation overhead.
	_add_reserve_bird(Vector3(-96, 1.05, -80), Color(0.38, 0.43, 0.39))
	_add_reserve_bird(Vector3(-88, 1.25, -84), Color(0.54, 0.43, 0.29))
	_add_reserve_bird(Vector3(-76, 2.0, -61), Color(0.36, 0.43, 0.48))
	_add_reserve_bird(Vector3(-104, 1.8, -63), Color(0.49, 0.48, 0.37))
	_add_world_interactable("ridgeview_reserve_trail", "Ridgeview nature trail", "The short loop follows the meadow edge and links both observation points. Keep to the marked path, give wildlife room, and take all litter back to the visitor centre.", "The reserve loop remains open. The observation deck and screened hide are connected by the marked meadow path.", Vector3(-91, 0, -65.5), "E  READ")

	var volunteer := _add_npc("Elise Porter", "ridgeview_reserve_volunteer", "I help with the weekly wildlife survey and keep the observation points tidy. The pond hide is best visited quietly, especially in the morning.", Vector3(-91, 0, -71))
	var naturalist := _add_npc("Ben Carter", "ridgeview_reserve_naturalist", "I lead occasional nature walks here. We look for birdlife, identify meadow plants, and record what we see without disturbing the habitat.", Vector3(-80, 0, -74))
	var reserve_schedule := RESIDENT_SCHEDULE_SCRIPT.new()
	reserve_schedule.resident_arrived.connect(_on_resident_arrived)
	reserve_schedule.setup([
		{"actor": volunteer, "home": Vector3(-91, 0, -71), "garden": Vector3(-101, 0, -75), "lane": Vector3(-91, 0, -59), "public": Vector3(-91, 0, -73), "public_name": "Ridgeview Reserve"},
		{"actor": naturalist, "home": Vector3(-80, 0, -74), "garden": Vector3(-91, 0, -86), "lane": Vector3(-80, 0, -70), "public": Vector3(-91, 0, -73), "public_name": "Ridgeview Reserve"}
	])
	add_child(reserve_schedule)


func _add_reserve_bird(at: Vector3, tint: Color) -> void:
	var bird := Node3D.new()
	bird.position = at
	add_child(bird)
	var body := MeshInstance3D.new()
	var body_mesh := SphereMesh.new()
	body_mesh.radius = 0.28
	body_mesh.height = 0.52
	body.mesh = body_mesh
	body.scale = Vector3(1.25, 0.8, 0.85)
	var feathers := StandardMaterial3D.new()
	feathers.albedo_color = tint
	body.material_override = feathers
	bird.add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.16
	head_mesh.height = 0.3
	head.mesh = head_mesh
	head.position = Vector3(0.27, 0.14, -0.02)
	head.material_override = feathers
	bird.add_child(head)
	var wing := MeshInstance3D.new()
	var wing_mesh := BoxMesh.new()
	wing_mesh.size = Vector3(0.12, 0.12, 0.42)
	wing.mesh = wing_mesh
	wing.position = Vector3(-0.02, 0.02, 0.18)
	wing.material_override = feathers
	bird.add_child(wing)
	var beak := MeshInstance3D.new()
	var beak_mesh := BoxMesh.new()
	beak_mesh.size = Vector3(0.2, 0.08, 0.08)
	beak.mesh = beak_mesh
	beak.position = Vector3(0.48, 0.13, -0.02)
	var beak_material := StandardMaterial3D.new()
	beak_material.albedo_color = Color(0.68, 0.52, 0.28)
	beak.material_override = beak_material
	bird.add_child(beak)



func _build_pine_hollow_campground(player_ref: CharacterBody3D) -> void:
	# A narrow access road branches from the Ridgeview Lodge approach into a compact camp.
	_add_flat_surface(Vector3(-102, 0.14, -91), Vector2(18, 5), Color(0.23, 0.21, 0.18))
	_add_flat_surface(Vector3(-93, 0.13, -98), Vector2(5, 14), Color(0.23, 0.21, 0.18))
	_add_flat_surface(Vector3(-76, 0.12, -105), Vector2(34, 5), Color(0.23, 0.21, 0.18))
	_add_flat_surface(Vector3(-59, 0.11, -116), Vector2(42, 26), Color(0.28, 0.31, 0.22))
	_add_flat_surface(Vector3(-58, 0.13, -105), Vector2(25, 4), Color(0.36, 0.33, 0.27))
	_add_flat_surface(Vector3(-58, 0.14, -127), Vector2(27, 3), Color(0.36, 0.33, 0.27))

	# Perimeter planting separates the pitches from the access track without closing the site.
	for tree_at in [
		Vector3(-76, 0, -111), Vector3(-76, 0, -121), Vector3(-70, 0, -130),
		Vector3(-46, 0, -130), Vector3(-40, 0, -120), Vector3(-40, 0, -110),
		Vector3(-66, 0, -101), Vector3(-49, 0, -101)
	]:
		_add_rural_tree(tree_at)
	_add_rural_fence(Vector3(-74, 0, -130), 5, 5.0)
	_add_rural_fence(Vector3(-44, 0, -130), 2, 4.0)

	# Reception, two rental cabins, and clearly marked tent pitches.
	_add_building(Vector3(-58, 0, -126), Vector3(10, 5.5, 7))
	_add_room_box(Vector3(-58, 3.0, -129.55), Vector3(6.5, 0.25, 0.18), Color(0.24, 0.29, 0.27))
	_add_world_interactable("pine_hollow_camp_reception", "Pine Hollow camp reception", "The reception board lists cabin check-in, tent pitch locations, quiet hours, and the shared facilities. The campground is a small countryside stop linked to Ridgeview Lodge by the signed access track.", "The reception board shows the same site map and visitor guidance. Please keep the access lane clear.", Vector3(-58, 0, -121.9), "E  READ")
	_add_building(Vector3(-69, 0, -116), Vector3(8, 5, 7))
	_add_room_box(Vector3(-69, 2.7, -119.55), Vector3(5.0, 0.22, 0.16), Color(0.29, 0.21, 0.14))
	_add_world_interactable("pine_hollow_cabin_one", "Pine Hollow cabin 1", "A compact timber rental cabin with a porch and a simple furnished interior. The site notice asks guests to keep the shared path clear.", "Cabin 1 is part of the quiet camping area. Reception handles visitor information.", Vector3(-69, 0, -112.2), "E  INSPECT")
	_add_building(Vector3(-47, 0, -116), Vector3(8, 5, 7))
	_add_room_box(Vector3(-47, 2.7, -119.55), Vector3(5.0, 0.22, 0.16), Color(0.29, 0.21, 0.14))
	_add_world_interactable("pine_hollow_cabin_two", "Pine Hollow cabin 2", "The second rental cabin overlooks the tree line. A small notice lists the shared picnic shelter and nature trail connection.", "Cabin 2 is reserved for overnight visitors. The shelter and marked paths remain open to all campers.", Vector3(-47, 0, -112.2), "E  INSPECT")

	for pitch in [
		{"at": Vector3(-69, 0.8, -107), "name": "Pine Hollow tent pitch A"},
		{"at": Vector3(-47, 0.8, -107), "name": "Pine Hollow tent pitch B"},
		{"at": Vector3(-78, 0.8, -116), "name": "Pine Hollow tent pitch C"}
	]:
		var tent := Node3D.new()
		tent.position = pitch["at"]
		add_child(tent)
		var canopy := MeshInstance3D.new()
		var canopy_mesh := PrismMesh.new()
		canopy_mesh.size = Vector3(3.4, 2.0, 3.0)
		canopy.mesh = canopy_mesh
		var canvas := StandardMaterial3D.new()
		canvas.albedo_color = Color(0.43, 0.35, 0.24)
		canopy.material_override = canvas
		tent.add_child(canopy)
		var pitch_name: String = pitch["name"]
		_add_world_interactable("pine_hollow_pitch_" + pitch_name.get_slice(" ", pitch_name.get_slice_count(" ") - 1).to_lower(), pitch_name, "A marked tent pitch with enough room for a small tent and visitor gear. Please use the shared facilities and keep the fire circle clear.", "This pitch remains part of the campground's marked visitor area.", pitch["at"] + Vector3(0, -0.8, 2.2), "E  INSPECT")

	# Shared amenities: covered picnic shelter, wash block, tables, bins, and a decorative fire circle.
	_add_room_box(Vector3(-58, 2.7, -111), Vector3(9, 0.22, 6), Color(0.25, 0.22, 0.17))
	for support_x in [-62, -54]:
		for support_z in [-113.5, -108.5]:
			_add_room_box(Vector3(support_x, 1.35, support_z), Vector3(0.16, 2.7, 0.16), Color(0.25, 0.19, 0.13))
	_add_room_box(Vector3(-58, 0.62, -111), Vector3(3.0, 0.16, 1.2), Color(0.31, 0.23, 0.15))
	for leg_x in [-59.2, -56.8]:
		for leg_z in [-111.4, -110.6]:
			_add_room_box(Vector3(leg_x, 0.3, leg_z), Vector3(0.12, 0.6, 0.12), Color(0.23, 0.18, 0.12))
	_add_world_interactable("pine_hollow_picnic_shelter", "Pine Hollow communal shelter", "The covered shelter has shared picnic seating and a posted quiet-hours notice. It is the campground's central meeting point.", "The communal shelter remains available to campers. Please leave the tables tidy for the next visitors.", Vector3(-58, 0, -107.2), "E  INSPECT")
	_add_room_box(Vector3(-58, 0.16, -116), Vector3(2.8, 0.28, 2.8), Color(0.28, 0.25, 0.22))
	for stone_angle in range(8):
		var angle := TAU * float(stone_angle) / 8.0
		_add_room_box(Vector3(-58 + cos(angle) * 1.65, 0.18, -116 + sin(angle) * 1.65), Vector3(0.45, 0.35, 0.45), Color(0.38, 0.36, 0.32))
	_add_world_interactable("pine_hollow_fire_circle", "Pine Hollow shared fire circle", "The stone-ringed fire circle is a designated communal feature. The campground notice explains that visitors must follow posted local fire-safety guidance and leave the area clean.", "The fire circle is a shared amenity. Follow the current site notice before using it.", Vector3(-58, 0, -113.7), "E  READ")
	_add_building(Vector3(-42, 0, -121), Vector3(6, 3.8, 5))
	_add_world_interactable("pine_hollow_wash_block", "Pine Hollow wash facilities", "The wash block provides shared visitor facilities. The accessible path from reception is kept clear.", "The wash facilities remain available to registered campground visitors.", Vector3(-42, 0, -118.2), "E  INSPECT")
	_add_bench(Vector3(-64, 0, -124))
	_add_bench(Vector3(-51, 0, -124))
	_add_streetlamp(Vector3(-77, 0, -108))
	_add_streetlamp(Vector3(-39, 0, -108))
	_add_world_interactable("pine_hollow_trail_link", "Pine Hollow countryside trail", "The signed footpath returns toward Ridgeview Lodge and the wildlife reserve. The route board recommends daylight walking and staying on the marked public path.", "The trail link remains open between the campground access lane and the Ridgeview countryside paths.", Vector3(-77, 0, -101.8), "E  READ")

	var caretaker := _add_npc("Mara Ellis", "pine_hollow_caretaker", "Welcome to Pine Hollow. I look after the cabins, tent pitches, and shared shelter. The site map is posted at reception.", Vector3(-58, 0, -124))
	var visitor := _add_npc("Simon Reed", "pine_hollow_camper", "I am staying in one of the cabins for a few days. The walking route back toward Ridgeview is a good way to spend the afternoon.", Vector3(-51, 0, -111))
	var camp_schedule := RESIDENT_SCHEDULE_SCRIPT.new()
	camp_schedule.resident_arrived.connect(_on_resident_arrived)
	camp_schedule.setup([
		{"actor": caretaker, "home": Vector3(-58, 0, -124), "garden": Vector3(-58, 0, -107), "lane": Vector3(-77, 0, -101.8)},
		{"actor": visitor, "home": Vector3(-51, 0, -111), "garden": Vector3(-64, 0, -124), "lane": Vector3(-58, 0, -116)}
	])
	add_child(camp_schedule)



func _build_countryside_road_network(player_ref: CharacterBody3D) -> void:
	# New 4.8-unit-wide rural connector links Pine Hollow to the southern reserve trail.
	# The existing camp access road already joins the Ridgeview Lodge plateau.
	_add_flat_surface(Vector3(-87.5, 0.145, -103), Vector2(11, 4.8), Color(0.23, 0.21, 0.18))
	_add_flat_surface(Vector3(-82, 0.15, -99.5), Vector2(4.8, 7), Color(0.23, 0.21, 0.18))
	_add_flat_surface(Vector3(-86.5, 0.155, -96), Vector2(9, 4.8), Color(0.23, 0.21, 0.18))
	_add_flat_surface(Vector3(-91, 0.16, -90), Vector2(4.8, 12), Color(0.23, 0.21, 0.18))

	# Light road-edge gravel and reflective marker posts clarify the bends at low cost.
	for marker_at in [
		Vector3(-88, 0, -105.8), Vector3(-82, 0, -103.2),
		Vector3(-79.2, 0, -98), Vector3(-84, 0, -93.2),
		Vector3(-88.2, 0, -90), Vector3(-93.8, 0, -85.5)
	]:
		_add_room_box(marker_at + Vector3(0, 0.55, 0), Vector3(0.16, 1.1, 0.16), Color(0.75, 0.70, 0.52))
		_add_room_box(marker_at + Vector3(0, 0.83, 0), Vector3(0.19, 0.16, 0.19), Color(0.78, 0.84, 0.72))

	# Route boards identify the hamlet, mountain road, lodge, reserve, and campground.
	_add_country_route_marker(Vector3(-90, 0, 47), "NORTHLINE HAMLET  |  RIDGEVIEW")
	_add_country_route_marker(Vector3(-101, 0, -17), "MOUNTAIN ROAD  |  LODGE")
	_add_country_route_marker(Vector3(-115, 0, -96), "RIDGEVIEW LODGE  |  PINE HOLLOW")
	_add_country_route_marker(Vector3(-97, 0, -101), "PINE HOLLOW  |  WILDLIFE RESERVE")
	_add_country_route_marker(Vector3(-96, 0, -83), "WILDLIFE RESERVE  |  HAMLET")

	_add_world_interactable("northline_route_hamlet_junction", "Northline countryside route board", "This junction connects the Northline Hamlet road with the winding mountain route. Follow the signed road toward Ridgeview Lodge, Pine Hollow Campground, or the lower town connection.", "The countryside route remains connected: the hamlet road meets the mountain road, which climbs to Ridgeview Lodge and branches toward Pine Hollow and the wildlife reserve.", Vector3(-90, 0, 43.5), "E  READ")
	_add_world_interactable("ridgeview_route_lower_junction", "Ridgeview lower road junction", "The lower mountain-road junction links the hamlet approach with the climb toward Ridgeview Lodge. The reserve and campground are reached from the upper countryside branches.", "The lower road continues toward Northline Hamlet and Bell Street. Follow the upper signs for the lodge, reserve, and campground.", Vector3(-101, 0, -20.5), "E  READ")
	_add_world_interactable("pine_hollow_reserve_connector", "Pine Hollow reserve connector", "This narrow rural connector links Pine Hollow's access lane with the southern entrance to Ridgeview Meadow Wildlife Reserve. It is a shared low-speed countryside road with marked bends.", "The connector remains open between the campground and the reserve's southern trail entrance.", Vector3(-86.5, 0, -96), "E  READ")
	_add_world_interactable("ridgeview_route_lodge_junction", "Ridgeview lodge road junction", "The lodge plateau meets the Pine Hollow access road here. The main mountain road descends toward Northline Hamlet and the town.", "The lodge, campground, reserve, and hamlet remain connected by the signed countryside road network.", Vector3(-111, 0, -96), "E  READ")

	_add_streetlamp(Vector3(-82, 0, -99.5))
	_add_streetlamp(Vector3(-91, 0, -88))
	_add_rural_tree(Vector3(-76, 0, -91))
	_add_rural_tree(Vector3(-101, 0, -96))


func _add_country_route_marker(at: Vector3, sign_text: String) -> void:
	var post := MeshInstance3D.new()
	var post_mesh := BoxMesh.new()
	post_mesh.size = Vector3(0.18, 2.3, 0.18)
	post.mesh = post_mesh
	post.position = at + Vector3(0, 1.15, 0)
	var timber := StandardMaterial3D.new()
	timber.albedo_color = Color(0.25, 0.19, 0.13)
	post.material_override = timber
	add_child(post)

	var board := MeshInstance3D.new()
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(3.8, 1.15, 0.16)
	board.mesh = board_mesh
	board.position = at + Vector3(0, 2.05, 0)
	var board_material := StandardMaterial3D.new()
	board_material.albedo_color = Color(0.34, 0.27, 0.18)
	board.material_override = board_material
	add_child(board)

	var lettering := Label3D.new()
	lettering.text = sign_text
	lettering.position = at + Vector3(0, 2.05, -0.095)
	lettering.font_size = 18
	lettering.modulate = Color(0.94, 0.87, 0.69)
	lettering.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	add_child(lettering)



func _build_northline_town_expansion(player_ref: CharacterBody3D) -> void:
	# Northline's new town grid fills the open land south of the original hamlet.
	# The 8-unit east-west street connects the hamlet spur, farm track, and visitor-centre access.
	_add_flat_surface(Vector3(-90, 0.045, 92), Vector2(8, 48), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(-54, 0.05, 116), Vector2(72, 8), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(-60, 0.08, 126.5), Vector2(52, 2.4), Color(0.43, 0.41, 0.36))
	for x in [-80.0, -60.0, -40.0]:
		_add_flat_surface(Vector3(x, 0.085, 124.5), Vector2(2.4, 2.4), Color(0.43, 0.41, 0.36))
	_add_flat_surface(Vector3(-30, 0.055, 106), Vector2(8, 20), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(-54, 0.065, 109.5), Vector2(72, 2.2), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(-54, 0.065, 122.5), Vector2(72, 2.2), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(-86.5, 0.065, 92), Vector2(2.0, 48), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(-93.5, 0.065, 92), Vector2(2.0, 48), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(-33.5, 0.065, 106), Vector2(2.0, 20), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(-26.5, 0.065, 106), Vector2(2.0, 20), Color(0.31, 0.30, 0.27))
	for x in range(-84, -20, 8):
		_add_flat_surface(Vector3(float(x), 0.075, 116), Vector2(3.0, 0.16), Color(0.72, 0.68, 0.52))
	_add_streetlamp(Vector3(-88, 0, 84))
	_add_streetlamp(Vector3(-88, 0, 108))
	_add_streetlamp(Vector3(-35, 0, 106))
	_add_streetlamp(Vector3(-35, 0, 116))

	# The town square sits just south of the new commercial street and clear of the old well.
	_add_flat_surface(Vector3(-60, 0.035, 103), Vector2(24, 16), Color(0.31, 0.34, 0.27))
	_add_flat_surface(Vector3(-60, 0.045, 113.5), Vector2(2.8, 5.0), Color(0.43, 0.41, 0.36))
	_add_bench(Vector3(-68, 0, 101))
	_add_bench(Vector3(-52, 0, 101))
	_add_bench(Vector3(-68, 0, 106))
	_add_bench(Vector3(-52, 0, 106))
	_add_streetlamp(Vector3(-70, 0, 98))
	_add_streetlamp(Vector3(-50, 0, 98))
	_add_room_box(Vector3(-60, 0.55, 103), Vector3(1.2, 1.1, 1.2), Color(0.38, 0.37, 0.32))
	_add_room_box(Vector3(-60, 1.25, 103), Vector3(0.3, 0.3, 0.3), Color(0.68, 0.74, 0.72))
	_add_world_interactable("northline_town_square", "Northline Town Square", "The paved square is the new civic centre of Northline. It links the original hamlet, the commercial street, public services, the farm road, and the regional bus stop.", "The square remains the town's main meeting point. The notice case lists market days, public services, and community events.", Vector3(-60, 0, 103), "E  INSPECT")
	_add_world_interactable("northline_town_square_notice", "Northline town notice case", "The notice case carries the weekly market schedule, town hall opening hours, public service information, and announcements for residents.", "The latest Northline notices are posted here for the whole settlement.", Vector3(-48, 0, 103), "E  READ")

	# Three street-facing businesses share the new commercial frontage; each has a walkable interior.
	var business_specs := [
		{"x":-80.0,"name":"Northline Bakery","sign":"NORTHLINE BAKERY","id":"northline_bakery","item_id":"northline_loaf","item_name":"Country Loaf","price":6,"color":Color(0.48,0.31,0.18),"item_color":Color(0.62,0.43,0.22),"description":"A fresh country loaf baked in Northline each morning."},
		{"x":-60.0,"name":"Northline Café","sign":"NORTHLINE CAFE","id":"northline_cafe","item_id":"northline_coffee","item_name":"House Coffee","price":4,"color":Color(0.27,0.35,0.36),"item_color":Color(0.30,0.20,0.13),"description":"A cup of house coffee served at the town's new meeting place."},
		{"x":-40.0,"name":"Northline Hardware","sign":"NORTHLINE HARDWARE","id":"northline_hardware","item_id":"northline_toolkit","item_name":"Household Toolkit","price":12,"color":Color(0.38,0.34,0.25),"item_color":Color(0.42,0.43,0.40),"description":"A small household toolkit sold by the local hardware counter."}
	]
	for spec in business_specs:
		var exterior := Vector3(float(spec["x"]), 0, 134)
		var trim_color: Color = spec["color"]
		var item_color: Color = spec["item_color"]
		_add_shopfront(String(spec["sign"]), exterior, trim_color, String(spec["id"]), String(spec["name"]), "Welcome to " + String(spec["name"]) + ". The shop serves Northline residents and the surrounding farms.", "The shop is open and the counter is ready for local customers.")
		_build_northline_shop_room(String(spec["name"]), Vector3(float(spec["x"]), -18, 134), player_ref, String(spec["item_id"]), String(spec["item_name"]), int(spec["price"]), item_color, String(spec["description"]))

	# Northline Town Hall gives the square a staffed civic service point.
	var hall_at := Vector3(-80, 0, 104)
	_add_flat_surface(Vector3(-80, 0.025, 104), Vector2(15, 12), Color(0.34, 0.32, 0.28))
	_add_building(hall_at, Vector3(12, 6.5, 9))
	_add_room_box(hall_at + Vector3(0, 3.45, 0), Vector3(12.8, 0.25, 9.8), Color(0.29, 0.32, 0.31))
	var hall_sign := Label3D.new()
	hall_sign.text = "NORTHLINE TOWN HALL"
	hall_sign.position = hall_at + Vector3(0, 3.9, -4.7)
	hall_sign.font_size = 23
	hall_sign.modulate = Color(0.96, 0.86, 0.68)
	hall_sign.rotation.y = PI
	add_child(hall_sign)
	_build_northline_public_room("Northline Town Hall", hall_at, player_ref)
	_add_world_interactable("northline_town_hall_notice", "Town Hall public notice", "The public notice lists office hours, local meeting dates, community maintenance updates, and information about the town's shared facilities.", "The town hall notice is current and remains the main source for local civic announcements.", Vector3(-87, 0, 104), "E  READ")

	# A compact public convenience block and drinking fountain serve the square.
	_add_building(Vector3(-40, 0, 104), Vector3(8, 4.0, 5.5))
	_add_room_box(Vector3(-40, 2.15, 101.1), Vector3(6.0, 0.2, 0.18), Color(0.28, 0.32, 0.30))
	_add_world_interactable("northline_public_facilities", "Northline public facilities", "The small public block provides visitor conveniences beside the town square. The route board points to the visitor centre and the rural bus stop.", "The public facilities are maintained for residents and visitors. Please leave the entrance clear.", Vector3(-40, 0, 100.8), "E  INSPECT")
	_add_room_box(Vector3(-48, 0.75, 108), Vector3(0.7, 1.5, 0.7), Color(0.42, 0.46, 0.43))
	_add_room_box(Vector3(-48, 1.55, 108), Vector3(0.9, 0.15, 0.9), Color(0.58, 0.65, 0.63))
	_add_world_interactable("northline_square_fountain", "Town square drinking fountain", "A simple public drinking fountain is installed beside the square benches for residents and countryside visitors.", "The drinking fountain is part of the town square's public amenities.", Vector3(-48, 0, 108), "E  INSPECT")

	_add_bus_stop("NORTHLINE TOWN SQUARE", Vector3(-60, 0, 123.0), "rural_link_town_square_stop", "Northline Town Square bus stop", "This stop serves Northline's new commercial street, town hall, public square, and connections to the farm road and countryside visitor centre.", "The Rural Link continues between Bell Street, Northline Hamlet, Northline Town Square, and Westfield.")
	_add_world_interactable("northline_town_transport_board", "Northline regional transport board", "The regional transport board shows the Rural Link to Bell Street, the original hamlet, Westfield, and the town-square stop. The farm road and visitor-centre access meet the new commercial street nearby.", "The Northline Rural Link remains the town's public connection to Bell Street and Westfield.", Vector3(-60, 0, 111.5), "E  READ ROUTE")
	_add_country_route_marker(Vector3(-30, 0, 113), "FARM ROAD  |  VISITOR CENTRE")
	_add_world_interactable("northline_town_farm_road_junction", "Northline town and farm-road junction", "This junction connects the new commercial street to the existing farm track and the countryside visitor-centre access road.", "The town street remains connected to the farm track and visitor-centre spur.", Vector3(-30, 0, 106), "E  READ")

	# Five additional civilians establish a regular town-square and shopfront population.
	var town_clerk := _add_npc("Agnes Whitaker", "northline_town_clerk", "Welcome to Northline Town Hall. The public notice lists office hours and the next community meeting.", Vector3(-80, 0, 94))
	var baker := _add_npc("Miriam Bell", "northline_bakery_owner", "The bakery opens early. The country loaves are prepared here for the hamlet and nearby farms.", Vector3(-80, 0, 122))
	var cafe_owner := _add_npc("Samuel Reed", "northline_cafe_owner", "The café is a useful place to meet after the market or the bus journey into Bell Street.", Vector3(-56, 0, 128))
	var hardware_clerk := _add_npc("Jonah Price", "northline_hardware_clerk", "The hardware counter carries ordinary household supplies and small repair kits for local residents.", Vector3(-40, 0, 122))
	var square_regular := _add_npc("Evelyn Shaw", "northline_square_resident", "The new square gives people from the hamlet and farms a place to meet without travelling all the way to Bell Street.", Vector3(-53, 0, 103))
	var town_schedule := RESIDENT_SCHEDULE_SCRIPT.new()
	town_schedule.resident_arrived.connect(_on_resident_arrived)
	town_schedule.setup([
		{"actor":town_clerk,"home":Vector3(-80,0,94),"garden":Vector3(-60,0,103),"lane":Vector3(-60,0,116)},
		{"actor":baker,"home":Vector3(-80,0,122),"garden":Vector3(-60,0,103),"lane":Vector3(-80,0,127)},
		{"actor":cafe_owner,"home":Vector3(-56,0,128),"garden":Vector3(-60,0,103),"lane":Vector3(-56,0,128)},
		{"actor":hardware_clerk,"home":Vector3(-40,0,122),"garden":Vector3(-60,0,103),"lane":Vector3(-40,0,127)},
		{"actor":square_regular,"home":Vector3(-53,0,103),"garden":Vector3(-60,0,103),"lane":Vector3(-60,0,116)}
	])
	add_child(town_schedule)
	_add_pedestrian("Northline Commuter", "northline_town_commuter", Color(0.34, 0.39, 0.42), PackedVector3Array([
		Vector3(-88, 0, 108), Vector3(-60, 0, 108), Vector3(-30, 0, 108), Vector3(-60, 0, 108)
	]))
	_add_pedestrian("Northline Market Visitor", "northline_town_visitor", Color(0.42, 0.34, 0.28), PackedVector3Array([
		Vector3(-60, 0, 126), Vector3(-80, 0, 126), Vector3(-40, 0, 126), Vector3(-60, 0, 126)
	]))


func _build_northline_shop_room(shop_name: String, room_center: Vector3, player_ref: CharacterBody3D, item_id: String, item_name: String, price: int, item_color: Color, item_description: String) -> void:
	var x := room_center.x
	var y := room_center.y
	var z := room_center.z
	_add_room_box(Vector3(x, y - 0.12, z), Vector3(12, 0.24, 10), Color(0.25, 0.22, 0.19))
	_add_interior_architecture_kit(Vector3(x, y, z), 12.0, 10.0, item_color)
	_add_room_box(Vector3(x, y + 2.0, z + 5.0), Vector3(12, 4, 0.25), Color(0.34, 0.29, 0.24))
	_add_room_box(Vector3(x - 6.0, y + 2.0, z), Vector3(0.25, 4, 10), Color(0.34, 0.29, 0.24))
	_add_room_box(Vector3(x + 6.0, y + 2.0, z), Vector3(0.25, 4, 10), Color(0.34, 0.29, 0.24))
	_add_room_box(Vector3(x - 3.5, y + 2.0, z - 5.0), Vector3(5, 4, 0.25), Color(0.34, 0.29, 0.24))
	_add_room_box(Vector3(x + 3.5, y + 2.0, z - 5.0), Vector3(5, 4, 0.25), Color(0.34, 0.29, 0.24))
	_add_room_box(Vector3(x, y + 1.0, z + 1.5), Vector3(7.5, 1.0, 1.2), Color(0.28, 0.19, 0.13))
	_add_room_box(Vector3(x - 3.8, y + 0.65, z - 1.0), Vector3(1.2, 1.3, 2.2), Color(0.39, 0.29, 0.19))
	_add_room_box(Vector3(x + 3.8, y + 0.65, z - 1.0), Vector3(1.2, 1.3, 2.2), Color(0.39, 0.29, 0.19))
	var interior_sign := Label3D.new()
	interior_sign.text = shop_name
	interior_sign.position = Vector3(x, y + 3.35, z - 4.55)
	interior_sign.font_size = 24
	interior_sign.modulate = Color(0.96, 0.84, 0.65)
	interior_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(interior_sign)
	var entrance := StaticBody3D.new()
	entrance.set_script(INTERIOR_PORTAL_SCRIPT)
	entrance.portal_name = shop_name
	entrance.target_id = "enter_" + item_id
	entrance.destination_position = Vector3(x, y + 1.2, z - 2.8)
	entrance.destination_rotation_y = PI
	entrance.position = Vector3(x, 0, z - 5.8)
	add_child(entrance)
	entrance.setup(player_ref)
	entrance.interacted.connect(_on_world_interaction)
	var exit_portal := StaticBody3D.new()
	exit_portal.set_script(INTERIOR_PORTAL_SCRIPT)
	exit_portal.portal_name = "the Northline commercial street"
	exit_portal.target_id = "exit_" + item_id
	exit_portal.destination_position = Vector3(x, 1.2, z - 7.4)
	exit_portal.destination_rotation_y = PI
	exit_portal.position = Vector3(x, y, z - 4.2)
	add_child(exit_portal)
	exit_portal.setup(player_ref)
	exit_portal.interacted.connect(_on_world_interaction)
	var item_display := MeshInstance3D.new()
	var item_mesh := BoxMesh.new()
	item_mesh.size = Vector3(0.8, 0.45, 0.55)
	item_display.mesh = item_mesh
	item_display.position = Vector3(x, y + 1.75, z + 0.9)
	var item_material := StandardMaterial3D.new()
	item_material.albedo_color = item_color
	item_display.material_override = item_material
	add_child(item_display)
	var counter := StaticBody3D.new()
	counter.set_script(SHOP_COUNTER_SCRIPT)
	counter.set("item_id", item_id)
	counter.set("item_name", item_name)
	counter.set("item_price", price)
	counter.set("item_description", item_description)
	counter.set("shop_manager", shop_manager)
	counter.position = Vector3(x, y, z + 0.9)
	add_child(counter)
	counter.interacted.connect(_show_dialogue)
	var keeper := StaticBody3D.new()
	keeper.set_script(SHOPKEEPER_SCRIPT)
	keeper.set("keeper_name", shop_name + " proprietor")
	keeper.set("greeting", "Welcome in. Take your time; the counter lists the available local goods.")
	keeper.position = Vector3(x, y, z + 3.15)
	add_child(keeper)
	keeper.interacted.connect(_show_dialogue)


func _build_northline_public_room(room_name: String, exterior: Vector3, player_ref: CharacterBody3D) -> void:
	var interior := Vector3(exterior.x, -54, exterior.z)
	var x := interior.x
	var y := interior.y
	var z := interior.z
	_add_room_box(Vector3(x, y - 0.12, z), Vector3(12, 0.24, 9), Color(0.25, 0.23, 0.20))
	_add_interior_architecture_kit(Vector3(x, y, z), 12.0, 9.0, Color(0.32, 0.31, 0.27))
	_add_room_box(Vector3(x, y + 2.0, z + 4.5), Vector3(12, 4, 0.25), Color(0.32, 0.31, 0.27))
	_add_room_box(Vector3(x - 6.0, y + 2.0, z), Vector3(0.25, 4, 9), Color(0.32, 0.31, 0.27))
	_add_room_box(Vector3(x + 6.0, y + 2.0, z), Vector3(0.25, 4, 9), Color(0.32, 0.31, 0.27))
	_add_room_box(Vector3(x - 3.5, y + 2.0, z - 4.5), Vector3(5, 4, 0.25), Color(0.32, 0.31, 0.27))
	_add_room_box(Vector3(x + 3.5, y + 2.0, z - 4.5), Vector3(5, 4, 0.25), Color(0.32, 0.31, 0.27))
	_add_room_box(Vector3(x, y + 0.8, z + 1.3), Vector3(6.8, 1.0, 1.0), Color(0.29, 0.21, 0.15))
	_add_room_box(Vector3(x - 2.8, y + 0.65, z - 1.5), Vector3(1.0, 1.3, 1.4), Color(0.36, 0.31, 0.23))
	_add_world_interactable("northline_town_hall_register", "Town Hall meeting register", "The register lists public meeting dates, community requests, and the notes from the last Northline residents' gathering.", "The town hall register is ready for the next public meeting.", Vector3(x, y, z + 2.8), "E  READ")
	var entrance := StaticBody3D.new()
	entrance.set_script(INTERIOR_PORTAL_SCRIPT)
	entrance.portal_name = room_name
	entrance.target_id = "enter_northline_town_hall"
	entrance.destination_position = Vector3(x, -52.8, z - 2.8)
	entrance.destination_rotation_y = PI
	entrance.position = Vector3(exterior.x, 0, exterior.z - 5.2)
	add_child(entrance)
	entrance.setup(player_ref)
	entrance.interacted.connect(_on_world_interaction)
	var exit_portal := StaticBody3D.new()
	exit_portal.set_script(INTERIOR_PORTAL_SCRIPT)
	exit_portal.portal_name = "Northline Town Square"
	exit_portal.target_id = "exit_northline_town_hall"
	exit_portal.destination_position = Vector3(exterior.x, 1.2, exterior.z - 7.0)
	exit_portal.destination_rotation_y = PI
	exit_portal.position = Vector3(x, y, z - 3.8)
	add_child(exit_portal)
	exit_portal.setup(player_ref)
	exit_portal.interacted.connect(_on_world_interaction)
	_add_world_interactable("northline_town_hall_council_table", "Town Hall council table", "The council table is used for ordinary residents' meetings and local service planning. The meeting register records decisions and follow-up notices.", "The council table is ready for the next residents' meeting.", Vector3(x, y, z + 0.2), "E  INSPECT")



func _build_northline_residential_quarter(player_ref: CharacterBody3D) -> void:
	# A compact residential grid occupies the open eastern edge of Northline.
	# It sits north of the farm track and east of the town square, avoiding the
	# original hamlet plots and the existing Northline commercial frontage.
	_add_flat_surface(Vector3(35, 0.055, 72), Vector2(90, 7), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(70, 0.06, 84), Vector2(6, 24), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(35, 0.07, 67.8), Vector2(90, 2.2), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(35, 0.07, 76.2), Vector2(90, 2.2), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(66.5, 0.075, 84), Vector2(2.0, 24), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(73.5, 0.075, 84), Vector2(2.0, 24), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(-10, 0.08, 89), Vector2(2.4, 28), Color(0.43, 0.41, 0.36))
	_add_flat_surface(Vector3(8, 0.08, 89), Vector2(2.4, 28), Color(0.43, 0.41, 0.36))
	_add_flat_surface(Vector3(25, 0.085, 84), Vector2(2.4, 22), Color(0.43, 0.41, 0.36))
	_add_streetlamp(Vector3(-2, 0, 72))
	_add_streetlamp(Vector3(24, 0, 72))
	_add_streetlamp(Vector3(52, 0, 72))
	_add_streetlamp(Vector3(40, 0, 91))

	var homes := [
		{"id":"northline_oak","name":"Oakfield House","resident":"Daniel Oak","greeting":"Welcome to Oakfield House. We moved closer to the town square so the shops and bus stop are easy to reach.","x":0.0,"wall":Color(0.42,0.34,0.27),"garden":Color(0.20,0.30,0.17)},
		{"id":"northline_maple","name":"Maple Row House","resident":"Clara Maple","greeting":"Good day. I keep the little garden behind Maple Row and walk into the square most afternoons.","x":18.0,"wall":Color(0.32,0.37,0.34),"garden":Color(0.22,0.31,0.18)},
		{"id":"northline_cedar","name":"Cedar Cottage","resident":"Peter Cedar","greeting":"Hello. Cedar Cottage is a quiet place, but the new residential street makes it easy to meet neighbours.","x":36.0,"wall":Color(0.39,0.30,0.25),"garden":Color(0.24,0.30,0.17)},
		{"id":"northline_linden","name":"Linden House","resident":"Martha Linden","greeting":"Welcome. I help keep the shared green tidy and like seeing the town become a proper neighbourhood.","x":54.0,"wall":Color(0.35,0.36,0.30),"garden":Color(0.21,0.29,0.17)}
	]
	var schedule_entries: Array = []
	for home in homes:
		var x: float = home["x"]
		var exterior := Vector3(x, 0, 88)
		var interior := Vector3(x - 100.0, -72, 88)
		var wall_color: Color = home["wall"]
		var garden_color: Color = home["garden"]
		_add_flat_surface(Vector3(x, 0.025, 104), Vector2(7, 4.5), Color(0.25, 0.29, 0.19))
		_build_residential_house(String(home["name"]).to_upper(), String(home["id"]), exterior, interior, player_ref, wall_color)
		_add_flat_surface(Vector3(x, 0.045, 104), Vector2(7, 4.5), garden_color)
		for row in range(3):
			_add_flat_surface(Vector3(x, 0.075, 102.7 + float(row) * 1.2), Vector2(5.8, 0.15), Color(0.40, 0.39, 0.22))
		_add_rural_fence(Vector3(x - 3.0, 0, 107.5), 4, 2.0)
		_add_rural_tree(Vector3(x + 5.0, 0, 104.5))
		_add_world_interactable(String(home["id"]) + "_garden", String(home["name"]) + " kitchen garden", "The household garden has three tidy planting rows, a small tool box, and a rain barrel. Residents share seasonal produce with neighbours.", "The garden is being maintained and the next planting note is pinned by the back door.", Vector3(x, 0, 106), "E  INSPECT")
		var resident := _add_npc(String(home["resident"]), String(home["id"]) + "_resident", String(home["greeting"]), Vector3(x, 0, 80))
		schedule_entries.append({"actor":resident,"home":Vector3(x,0,80),"garden":Vector3(x,0,96),"lane":Vector3(x,0,72)})
	var residential_schedule := RESIDENT_SCHEDULE_SCRIPT.new()
	residential_schedule.resident_arrived.connect(_on_resident_arrived)
	residential_schedule.setup(schedule_entries)
	add_child(residential_schedule)

	# Shared green, mailbox kiosk, and neighbourhood noticeboard create a social centre.
	_add_flat_surface(Vector3(88, 0.035, 84), Vector2(15, 17), Color(0.27, 0.34, 0.23))
	_add_bench(Vector3(83, 0, 80))
	_add_bench(Vector3(93, 0, 80))
	_add_rural_tree(Vector3(83, 0, 90))
	_add_rural_tree(Vector3(93, 0, 90))
	_add_world_interactable("northline_residential_green", "Northline residential green", "A small shared green gives the new residential quarter a place to meet. The benches and planted edges are maintained by the households along the lane.", "The residential green is tidy and the neighbours have left the benches ready for visitors.", Vector3(88, 0, 84), "E  INSPECT")
	_add_world_interactable("northline_residential_notice", "Northline neighbourhood noticeboard", "The board lists household notices, garden rota updates, and dates for the next town-square gathering.", "The neighbourhood board has the latest household and community notices.", Vector3(88, 0, 77), "E  READ")
	_add_world_interactable("northline_residential_mail_kiosk", "Northline shared mail kiosk", "A covered shared mail kiosk serves the four new homes and carries household circulars from the town hall.", "The mail kiosk is sorted and ready for the next delivery.", Vector3(76, 0, 77), "E  INSPECT")

	# A marked pedestrian connection links the town square to the new homes.
	_add_flat_surface(Vector3(-12, 0.075, 103), Vector2(96, 2.6), Color(0.43, 0.41, 0.36))
	_add_flat_surface(Vector3(76.5, 0.085, 84), Vector2(23, 2.6), Color(0.43, 0.41, 0.36))
	_add_flat_surface(Vector3(65, 0.08, 89.5), Vector2(2.6, 27), Color(0.43, 0.41, 0.36))
	_add_world_interactable("northline_residential_route_marker", "Residential quarter route marker", "The marked path leads from Northline Town Square to the residential green and the farm-track connection. The regional bus stop is a short walk west along the commercial street.", "The pedestrian route remains open between the square, homes, and farm track.", Vector3(65, 0, 103), "E  READ")
	_add_pedestrian("Northline Neighbour", "northline_residential_pedestrian", Color(0.35, 0.39, 0.34), PackedVector3Array([
		Vector3(-10, 0, 103), Vector3(35, 0, 103), Vector3(65, 0, 89), Vector3(65, 0, 72), Vector3(20, 0, 72), Vector3(-10, 0, 72)
	]))
	_add_pedestrian("Northline Resident", "northline_residential_walker", Color(0.42, 0.34, 0.28), PackedVector3Array([
		Vector3(0, 0, 72), Vector3(18, 0, 72), Vector3(40, 0, 72), Vector3(88, 0, 84), Vector3(40, 0, 72)
	]))



func _build_northline_commercial_industrial_district(player_ref: CharacterBody3D) -> void:
	# M049 adds a second commercial frontage north of the existing town centre.
	# The access road starts at the eastern end of the existing shopfront walk,
	# then runs to a new east-west distributor road and a separate loading spur.
	_add_flat_surface(Vector3(-4,  0.06, 136), Vector2(6, 20), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(68, 0.065, 145), Vector2(140, 8), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(68, 0.08, 138.5), Vector2(140, 2.2), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(68, 0.08, 151.5), Vector2(140, 2.2), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(32, 0.085, 157.5), Vector2(72, 2.6), Color(0.43, 0.41, 0.36))
	for x in range(0, 137, 12):
		_add_flat_surface(Vector3(float(x), 0.075, 145), Vector2(4.0, 0.16), Color(0.72, 0.68, 0.52))
	for x in [-1.0, 23.0, 47.0, 71.0, 95.0, 119.0]:
		_add_streetlamp(Vector3(x, 0, 138.0))

	# Three street-facing businesses form a continuous shopping frontage.
	_build_northline_supermarket(Vector3(6, 0, 166), Vector3(6, -90, 166), player_ref)
	var retail_specs := [
		{"x":30.0,"name":"Northline Pharmacy","sign":"NORTHLINE PHARMACY","id":"northline_pharmacy","item_id":"northline_first_aid_kit","item_name":"Household First Aid Kit","price":14,"color":Color(0.32,0.42,0.40),"item_color":Color(0.74,0.74,0.66),"description":"A basic household first-aid kit stocked by the Northline pharmacy."},
		{"x":54.0,"name":"Northline Home Stores","sign":"NORTHLINE HOME STORES","id":"northline_home_stores","item_id":"northline_home_supplies","item_name":"Home Supplies Bundle","price":10,"color":Color(0.42,0.34,0.25),"item_color":Color(0.52,0.39,0.25),"description":"A practical bundle of everyday household supplies from the Northline shopping street."}
	]
	for spec in retail_specs:
		var exterior := Vector3(float(spec["x"]), 0, 166)
		var trim_color: Color = spec["color"]
		var item_color: Color = spec["item_color"]
		_add_shopfront(String(spec["sign"]), exterior, trim_color, String(spec["id"]), String(spec["name"]), "Welcome to " + String(spec["name"]) + ". This business serves Northline households and nearby farms.", "The shop is open and the counter is ready for local customers.")
		_build_northline_shop_room(String(spec["name"]), Vector3(float(spec["x"]), -90, 166), player_ref, String(spec["item_id"]), String(spec["item_name"]), int(spec["price"]), item_color, String(spec["description"]))

	# Public parking separates customer circulation from the warehouse loading area.
	_add_flat_surface(Vector3(76, 0.055, 168), Vector2(18, 16), Color(0.30, 0.30, 0.28))
	for x in [68.5, 72.5, 76.5, 80.5, 84.5]:
		_add_flat_surface(Vector3(x, 0.09, 168), Vector2(0.14, 13.0), Color(0.82, 0.79, 0.69))
	_add_flat_surface(Vector3(76, 0.09, 160.2), Vector2(18, 0.18), Color(0.82, 0.79, 0.69))
	_add_world_interactable("northline_commercial_parking", "Northline shopping parking", "Marked public parking serves the supermarket and shopping frontage. The separate service road keeps delivery vehicles clear of the customer bays.", "The customer parking area is shared by the supermarket and neighbouring shops.", Vector3(76, 0, 159), "E  INSPECT")

	# The warehouse occupies its own eastern plot with a one-way-feeling loading spur.
	_add_flat_surface(Vector3(96, 0.065, 154), Vector2(7, 18), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(96, 0.08, 161.5), Vector2(22, 8), Color(0.34, 0.32, 0.28))
	_add_building(Vector3(96, 0, 171), Vector3(22, 8, 14))
	_add_room_box(Vector3(96, 4.15, 164.05), Vector3(22.5, 0.25, 0.35), Color(0.22, 0.25, 0.26))
	for x in [86.5, 105.5]:
		for z in [165.0, 177.0]:
			_add_room_box(Vector3(x, 2.0, z), Vector3(0.22, 4.0, 0.22), Color(0.22, 0.24, 0.24))
	for bay in range(3):
		var pallet_x := 89.0 + float(bay) * 6.8
		_add_room_box(Vector3(pallet_x, 0.55, 160.5), Vector3(3.2, 0.12, 2.6), Color(0.29, 0.21, 0.14))
		_add_room_box(Vector3(pallet_x, 1.05, 160.5), Vector3(2.7, 0.9, 2.2), [Color(0.43,0.31,0.20),Color(0.34,0.40,0.27),Color(0.48,0.39,0.25)][bay])
	_add_room_box(Vector3(96, 1.0, 158.5), Vector3(2.8, 2.0, 1.4), Color(0.37, 0.39, 0.38))
	_add_room_box(Vector3(96, 2.1, 158.5), Vector3(2.9, 0.14, 1.5), Color(0.20, 0.22, 0.22))
	var warehouse_sign := Label3D.new()
	warehouse_sign.text = "NORTHLINE TRADE WAREHOUSE"
	warehouse_sign.position = Vector3(96, 5.3, 163.85)
	warehouse_sign.font_size = 22
	warehouse_sign.modulate = Color(0.95, 0.84, 0.64)
	warehouse_sign.rotation.y = PI
	add_child(warehouse_sign)
	_add_world_interactable("northline_trade_warehouse", "Northline Trade Warehouse", "The warehouse receives packaged household goods and shop stock before they are distributed to Northline retailers and nearby settlements.", "The warehouse stores shop stock and household consignments for the regional delivery network.", Vector3(84, 0, 171), "E  INSPECT")
	_add_world_interactable("northline_warehouse_loading_bay", "Warehouse loading apron", "The marked loading apron separates incoming pallets from outgoing shop orders. The delivery manifest is checked before stock leaves the site.", "The loading apron is clear and the pallet bays are ready for the next scheduled collection.", Vector3(107, 0, 160), "E  INSPECT")
	_add_world_interactable("northline_warehouse_stock_bays", "Warehouse stock bays", "Three marked bays hold grocery stock, household supplies, and general retail cartons for Northline's shops.", "The three stock bays remain assigned to grocery, household, and general retail consignments.", Vector3(85, 0, 160), "E  INSPECT")
	_build_northline_warehouse_office(Vector3(96, 0, 171), player_ref)

	# A compact service yard supports the warehouse without adding vehicle physics.
	_add_flat_surface(Vector3(130, 0.055, 170), Vector2(22, 20), Color(0.30, 0.30, 0.28))
	for x in [119.0, 141.0]:
		_add_room_box(Vector3(x, 0.75, 170), Vector3(0.18, 1.5, 20), Color(0.30, 0.31, 0.29))
	for z in [160.0, 180.0]:
		_add_room_box(Vector3(130, 0.75, z), Vector3(22, 1.5, 0.18), Color(0.30, 0.31, 0.29))
	_add_room_box(Vector3(125.5, 0.8, 165), Vector3(3.0, 1.5, 2.2), Color(0.39, 0.29, 0.19))
	_add_room_box(Vector3(125.5, 1.65, 165), Vector3(3.1, 0.14, 2.3), Color(0.22, 0.23, 0.22))
	_add_room_box(Vector3(134.0, 0.65, 174), Vector3(2.8, 1.2, 2.0), Color(0.43, 0.32, 0.21))
	_add_world_interactable("northline_service_yard", "Northline warehouse service yard", "The fenced service yard holds maintenance supplies, empty pallets, and the small equipment used to keep the local delivery fleet in service.", "The service yard is organised for routine warehouse maintenance and dispatch support.", Vector3(130, 0, 158.5), "E  INSPECT")
	_add_world_interactable("northline_service_yard_manifest", "Service yard dispatch board", "The board records outgoing shop replenishment, warehouse maintenance checks, and the next scheduled delivery collection.", "The dispatch board is up to date with the next shop-stock collection.", Vector3(116, 0, 158.5), "E  READ")


	# A perimeter service road links the new warehouse avenue to the existing farm track.
	# From there, deliveries follow the established track west to the original goods-depot spur.
	_add_flat_surface(Vector3(148, 0.065, 120), Vector2(7, 50), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(143, 0.08, 145), Vector2(10, 8), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(142, 0.08, 96), Vector2(12, 7), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(144.2, 0.09, 120), Vector2(2.0, 50), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(151.8, 0.09, 120), Vector2(2.0, 50), Color(0.31, 0.30, 0.27))
	_add_streetlamp(Vector3(153, 0, 132))
	_add_streetlamp(Vector3(153, 0, 108))
	_add_world_interactable("northline_commercial_farm_road_link", "Commercial and farm-road service link", "This perimeter road joins the commercial avenue to the existing farm track. Deliveries can follow the farm track west to the Northline Goods Depot service-road junction, avoiding the customer shopping frontage.", "The signed perimeter route remains the connection between the commercial avenue, farm track, and existing goods depot.", Vector3(148, 0, 120), "E  READ ROUTE")
	_add_country_route_marker(Vector3(148, 0, 98), "FARM TRACK  |  GOODS DEPOT")

	# Named staff and visitors use the established three-phase routine controller.
	var supermarket_manager := _add_npc("Helen Morris", "northline_supermarket_manager", "Welcome to Northline Supermarket. We stock everyday groceries and household essentials for the town and surrounding farms.", Vector3(6, 0, 153))
	var pharmacy_clerk := _add_npc("David Mercer", "northline_pharmacy_clerk", "The pharmacy carries ordinary household health supplies and a small range of everyday essentials.", Vector3(30, 0, 153))
	var home_store_owner := _add_npc("Grace Nolan", "northline_home_store_owner", "The home store carries practical items for the houses and cottages around Northline.", Vector3(54, 0, 153))
	var warehouse_manager := _add_npc("Victor Hayes", "northline_warehouse_manager", "I coordinate shop replenishment from the trade warehouse. Orders are sorted by retailer before the delivery run.", Vector3(96, 0, 158))
	var yard_coordinator := _add_npc("Patrick Cole", "northline_yard_coordinator", "The service yard keeps the warehouse equipment and delivery supplies organised.", Vector3(130, 0, 158))
	var commercial_schedule := RESIDENT_SCHEDULE_SCRIPT.new()
	commercial_schedule.resident_arrived.connect(_on_resident_arrived)
	commercial_schedule.setup([
		{"actor":supermarket_manager,"home":Vector3(6,0,153),"garden":Vector3(76,0,159),"lane":Vector3(6,0,157)},
		{"actor":pharmacy_clerk,"home":Vector3(30,0,153),"garden":Vector3(76,0,159),"lane":Vector3(30,0,157)},
		{"actor":home_store_owner,"home":Vector3(54,0,153),"garden":Vector3(76,0,159),"lane":Vector3(54,0,157)},
		{"actor":warehouse_manager,"home":Vector3(96,0,158),"garden":Vector3(107,0,160),"lane":Vector3(96,0,154)},
		{"actor":yard_coordinator,"home":Vector3(130,0,158),"garden":Vector3(130,0,170),"lane":Vector3(116,0,158)}
	])
	add_child(commercial_schedule)

	_add_pedestrian("Northline Shopper", "northline_shopping_pedestrian", Color(0.36, 0.40, 0.42), PackedVector3Array([
		Vector3(0,0,157), Vector3(30,0,157), Vector3(54,0,157), Vector3(76,0,157), Vector3(54,0,157)
	]))
	_add_pedestrian("Warehouse Courier", "northline_warehouse_pedestrian", Color(0.43, 0.34, 0.27), PackedVector3Array([
		Vector3(96,0,151), Vector3(96,0,158), Vector3(116,0,158), Vector3(130,0,170), Vector3(116,0,158)
	]))
	_add_country_route_marker(Vector3(68, 0, 143), "NORTHLINE SHOPS  |  WAREHOUSE")
	_add_world_interactable("northline_commercial_route_board", "Northline commercial district route board", "The commercial avenue links the supermarket and shops to the trade warehouse, service yard, public parking, and the existing town centre. The southern access road returns to Northline Town Square.", "The commercial district remains connected to the town centre by its signed access road.", Vector3(-4, 0, 140), "E  READ ROUTE")


func _build_northline_supermarket(exterior: Vector3, interior: Vector3, player_ref: CharacterBody3D) -> void:
	_add_flat_surface(exterior + Vector3(0, 0.025, 0), Vector2(22, 14), Color(0.34, 0.32, 0.28))
	_add_building(exterior, Vector3(20, 8, 12))
	_add_room_box(exterior + Vector3(0, 4.15, -6.05), Vector3(20.5, 0.25, 0.3), Color(0.26, 0.31, 0.29))
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.10, 0.18, 0.21)
	for side in [-1.0, 1.0]:
		_add_room_box(exterior + Vector3(side * 6.2, 2.0, -6.12), Vector3(5.2, 2.3, 0.12), Color(0.10, 0.18, 0.21))
	var sign := Label3D.new()
	sign.text = "NORTHLINE SUPERMARKET"
	sign.position = exterior + Vector3(0, 5.2, -6.18)
	sign.font_size = 27
	sign.modulate = Color(0.95, 0.84, 0.64)
	sign.rotation.y = PI
	add_child(sign)
	_add_world_interactable("northline_supermarket", "Northline Supermarket", "The town's first full-size supermarket stocks groceries, fresh produce, and everyday household essentials for Northline and the surrounding countryside.", "The supermarket is open, with fresh produce and household staples arranged along the main aisles.", Vector3(exterior.x, 0, exterior.z - 6.8), "E  BROWSE")

	var x := interior.x
	var y := interior.y
	var z := interior.z
	_add_room_box(Vector3(x, y - 0.12, z), Vector3(20, 0.24, 12), Color(0.25, 0.22, 0.19))
	_add_room_box(Vector3(x, y + 2.0, z + 6.0), Vector3(20, 4, 0.25), Color(0.34, 0.29, 0.24))
	_add_room_box(Vector3(x - 10.0, y + 2.0, z), Vector3(0.25, 4, 12), Color(0.34, 0.29, 0.24))
	_add_room_box(Vector3(x + 10.0, y + 2.0, z), Vector3(0.25, 4, 12), Color(0.34, 0.29, 0.24))
	_add_room_box(Vector3(x - 6.0, y + 2.0, z - 6.0), Vector3(8, 4, 0.25), Color(0.34, 0.29, 0.24))
	_add_room_box(Vector3(x + 6.0, y + 2.0, z - 6.0), Vector3(8, 4, 0.25), Color(0.34, 0.29, 0.24))
	for shelf_x in [-6.0, -2.0, 2.0, 6.0]:
		_add_room_box(Vector3(x + shelf_x, y + 0.8, z + 0.6), Vector3(1.0, 1.6, 5.0), Color(0.39, 0.31, 0.22))
		_add_room_box(Vector3(x + shelf_x, y + 1.7, z + 0.6), Vector3(1.05, 0.12, 5.1), Color(0.27, 0.23, 0.18))
	_add_room_box(Vector3(x, y + 1.0, z + 4.0), Vector3(7.5, 1.0, 1.2), Color(0.28, 0.19, 0.13))
	var entrance := StaticBody3D.new()
	entrance.set_script(INTERIOR_PORTAL_SCRIPT)
	entrance.portal_name = "Northline Supermarket"
	entrance.target_id = "enter_northline_supermarket"
	entrance.destination_position = Vector3(x, y + 1.2, z - 3.2)
	entrance.destination_rotation_y = PI
	entrance.position = Vector3(exterior.x, 0, exterior.z - 6.8)
	add_child(entrance)
	entrance.setup(player_ref)
	entrance.interacted.connect(_on_world_interaction)
	var exit_portal := StaticBody3D.new()
	exit_portal.set_script(INTERIOR_PORTAL_SCRIPT)
	exit_portal.portal_name = "Northline Commercial Avenue"
	exit_portal.target_id = "exit_northline_supermarket"
	exit_portal.destination_position = Vector3(exterior.x, 1.2, exterior.z - 8.2)
	exit_portal.destination_rotation_y = PI
	exit_portal.position = Vector3(x, y, z - 4.8)
	add_child(exit_portal)
	exit_portal.setup(player_ref)
	exit_portal.interacted.connect(_on_world_interaction)
	var counter := StaticBody3D.new()
	counter.set_script(SHOP_COUNTER_SCRIPT)
	counter.set("item_id", "northline_supermarket_basket")
	counter.set("item_name", "Weekly Grocery Basket")
	counter.set("item_price", 18)
	counter.set("item_description", "A small basket of everyday groceries and fresh produce from the Northline Supermarket.")
	counter.set("shop_manager", shop_manager)
	counter.position = Vector3(x, y, z + 4.0)
	add_child(counter)
	counter.interacted.connect(_show_dialogue)
	var keeper := StaticBody3D.new()
	keeper.set_script(SHOPKEEPER_SCRIPT)
	keeper.set("keeper_name", "Northline Supermarket manager")
	keeper.set("greeting", "Welcome. The main aisles carry groceries, fresh produce, and everyday household essentials.")
	keeper.position = Vector3(x, y, z + 4.8)
	add_child(keeper)
	keeper.interacted.connect(_show_dialogue)


func _build_northline_warehouse_office(exterior: Vector3, player_ref: CharacterBody3D) -> void:
	var interior := Vector3(exterior.x, -108, exterior.z)
	_add_room_box(Vector3(interior.x, interior.y - 0.12, interior.z), Vector3(10, 0.24, 8), Color(0.25, 0.23, 0.20))
	_add_room_box(Vector3(interior.x, interior.y + 2.0, interior.z + 4.0), Vector3(10, 4, 0.25), Color(0.32, 0.31, 0.27))
	_add_room_box(Vector3(interior.x - 5.0, interior.y + 2.0, interior.z), Vector3(0.25, 4, 8), Color(0.32, 0.31, 0.27))
	_add_room_box(Vector3(interior.x + 5.0, interior.y + 2.0, interior.z), Vector3(0.25, 4, 8), Color(0.32, 0.31, 0.27))
	_add_room_box(Vector3(interior.x, interior.y + 2.0, interior.z - 4.0), Vector3(10, 4, 0.25), Color(0.32, 0.31, 0.27))
	_add_room_box(Vector3(interior.x, interior.y + 0.8, interior.z + 1.2), Vector3(4.0, 0.9, 1.2), Color(0.29, 0.21, 0.15))
	_add_world_interactable("northline_warehouse_office_manifest", "Warehouse office manifest", "The office manifest lists supermarket, pharmacy, and home-store replenishment orders, with each consignment assigned to a separate loading bay.", "The warehouse office manifest is current and ready for the next shop-stock dispatch.", Vector3(interior.x, interior.y, interior.z + 2.5), "E  READ")
	var entrance := StaticBody3D.new()
	entrance.set_script(INTERIOR_PORTAL_SCRIPT)
	entrance.portal_name = "Northline Trade Warehouse Office"
	entrance.target_id = "enter_northline_warehouse_office"
	entrance.destination_position = Vector3(interior.x, interior.y + 1.2, interior.z - 2.5)
	entrance.destination_rotation_y = PI
	entrance.position = Vector3(exterior.x, 0, exterior.z - 7.4)
	add_child(entrance)
	entrance.setup(player_ref)
	entrance.interacted.connect(_on_world_interaction)
	var exit_portal := StaticBody3D.new()
	exit_portal.set_script(INTERIOR_PORTAL_SCRIPT)
	exit_portal.portal_name = "Northline loading apron"
	exit_portal.target_id = "exit_northline_warehouse_office"
	exit_portal.destination_position = Vector3(exterior.x, 1.2, exterior.z - 9.0)
	exit_portal.destination_rotation_y = PI
	exit_portal.position = Vector3(interior.x, interior.y, interior.z - 3.5)
	add_child(exit_portal)
	exit_portal.setup(player_ref)
	exit_portal.interacted.connect(_on_world_interaction)


func _build_northline_retail_logistics() -> void:
	_add_world_interactable("northline_retail_dispatch_manifest", "Retail replenishment manifest", "The warehouse manifest lists three outgoing consignments: supermarket groceries, pharmacy household supplies, and home-store stock. Review it to begin the scheduled retail replenishment run.", "The replenishment manifest tracks the three Northline retail consignments and their delivery sequence.", Vector3(90, 0, 155), "E  READ MANIFEST")
	_add_world_interactable("northline_retail_loading_check", "Retail loading bay check", "The loading apron has three sorted pallets. Confirm the supermarket, pharmacy, and home-store consignments before the van leaves the warehouse.", "The three retail pallets are separated by destination and ready for dispatch.", Vector3(107, 0, 160), "E  CHECK LOAD")
	_add_world_interactable("northline_retail_supermarket_drop", "Supermarket delivery point", "The supermarket receiving point is clear. The grocery consignment can be checked in here before the route continues to the smaller shops.", "The supermarket receiving point is ready for its next grocery delivery.", Vector3(18, 0, 158), "E  CONFIRM DELIVERY")
	_add_world_interactable("northline_retail_shop_drop", "Pharmacy and home-store delivery point", "The shared receiving point serves the pharmacy and home store. Their cartons are checked separately against the retail manifest.", "The pharmacy and home-store consignments are ready for receiving.", Vector3(42, 0, 158), "E  CONFIRM DELIVERY")
	var van := RETAIL_VAN_SCRIPT.new()
	van.set("route_points", PackedVector3Array([Vector3(96,0,160),Vector3(96,0,145),Vector3(148,0,145),Vector3(148,0,96),Vector3(86,0,96),Vector3(86,0,87),Vector3(86,0,96),Vector3(148,0,96),Vector3(148,0,145),Vector3(96,0,145)]))
	van.set("stop_names", {0:"Northline Trade Warehouse",4:"Goods Depot Junction"})
	van.set("travel_speed", 5.0)
	van.set("stop_duration", 4.0)
	van.route_status_changed.connect(_on_retail_van_status_changed)
	add_child(van)


func _on_retail_van_status_changed(message: String) -> void:
	if retail_logistics_label != null:
		retail_logistics_label.text = "RETAIL  |  " + message

func _build_railway(player_ref: CharacterBody3D) -> void:
	# A compact rail loop occupies the unused northern edge of the eastern town district.
	# The line is visual-only; the train controller handles its own lightweight movement.
	_add_flat_surface(Vector3(90, 0.035, -78), Vector2(84, 3.8), Color(0.16, 0.16, 0.16))
	_add_flat_surface(Vector3(90, 0.035, -110), Vector2(84, 3.8), Color(0.16, 0.16, 0.16))
	_add_flat_surface(Vector3(50, 0.035, -94), Vector2(3.8, 32), Color(0.16, 0.16, 0.16))
	_add_flat_surface(Vector3(130, 0.035, -94), Vector2(3.8, 32), Color(0.16, 0.16, 0.16))

	# Rails and sleepers form a clear, inexpensive low-poly loop.
	for x in range(49, 132, 4):
		_add_railway_box(Vector3(float(x), 0.20, -79.2), Vector3(3.5, 0.18, 0.16), Color(0.31, 0.30, 0.28))
		_add_railway_box(Vector3(float(x), 0.20, -76.8), Vector3(3.5, 0.18, 0.16), Color(0.31, 0.30, 0.28))
		_add_railway_box(Vector3(float(x), 0.12, -78), Vector3(0.28, 0.16, 3.5), Color(0.25, 0.19, 0.13))
		_add_railway_box(Vector3(float(x), 0.20, -111.2), Vector3(3.5, 0.18, 0.16), Color(0.31, 0.30, 0.28))
		_add_railway_box(Vector3(float(x), 0.20, -108.8), Vector3(3.5, 0.18, 0.16), Color(0.31, 0.30, 0.28))
		_add_railway_box(Vector3(float(x), 0.12, -110), Vector3(0.28, 0.16, 3.5), Color(0.25, 0.19, 0.13))
	for z in range(-108, -78, 4):
		_add_railway_box(Vector3(48.8, 0.20, float(z)), Vector3(0.16, 0.18, 3.5), Color(0.31, 0.30, 0.28))
		_add_railway_box(Vector3(51.2, 0.20, float(z)), Vector3(0.16, 0.18, 3.5), Color(0.31, 0.30, 0.28))
		_add_railway_box(Vector3(50, 0.12, float(z)), Vector3(3.5, 0.16, 0.28), Color(0.25, 0.19, 0.13))
		_add_railway_box(Vector3(128.8, 0.20, float(z)), Vector3(0.16, 0.18, 3.5), Color(0.31, 0.30, 0.28))
		_add_railway_box(Vector3(131.2, 0.20, float(z)), Vector3(0.16, 0.18, 3.5), Color(0.31, 0.30, 0.28))
		_add_railway_box(Vector3(130, 0.12, float(z)), Vector3(3.5, 0.16, 0.28), Color(0.25, 0.19, 0.13))

	# Bell Street East station: platform, shelter, ticket office and a pedestrian link.
	_add_flat_surface(Vector3(95, 0.48, -73.2), Vector2(30, 5.0), Color(0.48, 0.46, 0.41))
	_add_building(Vector3(95, 0, -63.5), Vector3(11, 4.8, 7))
	_add_flat_surface(Vector3(88, 0.06, -57), Vector2(4, 12), Color(0.42, 0.40, 0.35))
	_add_flat_surface(Vector3(91, 0.065, -51), Vector2(10, 4), Color(0.42, 0.40, 0.35))
	_add_flat_surface(Vector3(95, 0.07, -60), Vector2(4, 8), Color(0.42, 0.40, 0.35))

	# Platform canopy and waiting furniture.
	_add_railway_box(Vector3(95, 4.1, -73.2), Vector3(15, 0.28, 4.2), Color(0.22, 0.25, 0.27))
	for x in [88.0, 102.0]:
		for z in [-74.8, -71.6]:
			_add_railway_box(Vector3(x, 2.0, z), Vector3(0.22, 4.0, 0.22), Color(0.20, 0.21, 0.22))
	_add_bench(Vector3(88, 0.48, -72.7))
	_add_bench(Vector3(102, 0.48, -72.7))
	_add_streetlamp(Vector3(110, 0.48, -72.5))
	_add_world_interactable("bell_street_east_station", "Bell Street East station", "Bell Street East connects the town with the Northline countryside. The passenger service makes regular circuits and pauses here for boarding before continuing around the line.", "The station is operating. Keep behind the platform edge while the passenger train is moving.", Vector3(95, 0.5, -70.8), "E  INSPECT")
	_add_world_interactable("northline_rail_timetable", "Passenger timetable", "Northline Passenger Service operates a repeating daytime circuit. The platform announcement indicates when the train is boarding and when it departs.", "The timetable remains in effect. Listen for the platform announcement when the train arrives.", Vector3(108, 0.5, -69.5), "E  READ")
	_add_world_interactable("northline_rail_crossing", "Railway crossing marker", "The marked service path leads to Bell Street East station. The railway is a passenger route through the northern edge of town.", "Follow the marked pedestrian path to reach the station entrance.", Vector3(88, 0, -55), "E  READ")

	var attendant := _add_npc("Harold Bennett", "bell_street_station_harold", "I look after Bell Street East station. The passenger train follows a steady circuit and pauses at this platform for visitors.", Vector3(91, 0.5, -72.2))
	var commuter := _add_npc("Lily Morgan", "bell_street_commuter_lily", "I take the Northline train when I need a quiet trip beyond the town. The timetable board has the service information.", Vector3(100, 0.5, -72.2))
	var station_schedule := RESIDENT_SCHEDULE_SCRIPT.new()
	station_schedule.resident_arrived.connect(_on_resident_arrived)
	station_schedule.setup([
		{"actor": attendant, "home": Vector3(91, 0.5, -72.2), "garden": Vector3(95, 0, -64), "lane": Vector3(108, 0.5, -69.5)},
		{"actor": commuter, "home": Vector3(100, 0.5, -72.2), "garden": Vector3(88, 0.5, -72.7), "lane": Vector3(95, 0.5, -70.8)}
	])
	add_child(station_schedule)

	var train := PASSENGER_TRAIN_SCRIPT.new()
	train.set("route_points", PackedVector3Array([
		Vector3(50, 0, -78),
		Vector3(72, 0, -78),
		Vector3(95, 0, -78),
		Vector3(130, 0, -78),
		Vector3(130, 0, 54),
		Vector3(119, 0, 54),
		Vector3(119, 0, 78),
		Vector3(130, 0, 78),
		Vector3(130, 0, 54),
		Vector3(130, 0, -78),
		Vector3(130, 0, -110),
		Vector3(95, 0, -110),
		Vector3(50, 0, -110),
		Vector3(50, 0, -78)
	]))
	train.set("station_stops", {2: "Bell Street East", 5: "Northline Fields"})
	train.set("travel_speed", 8.5)
	train.set("stop_duration", 9.0)
	train.route_status_changed.connect(_on_railway_status_changed)
	add_child(train)


func _add_railway_box(at: Vector3, dimensions: Vector3, tint: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh_instance.mesh = box
	mesh_instance.position = at
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	mesh_instance.material_override = material
	add_child(mesh_instance)


func _on_railway_status_changed(message: String) -> void:
	if railway_label != null:
		railway_label.text = "RAIL  |  " + message


func _build_countryside_railway(player_ref: CharacterBody3D) -> void:
	# Extend the eastern railway corridor south toward Northline's farms and produce yard.
	_add_flat_surface(Vector3(130, 0.04, 15), Vector2(3.8, 188), Color(0.16, 0.16, 0.16))
	for z in range(-74, 108, 4):
		_add_railway_box(Vector3(128.8, 0.20, float(z)), Vector3(0.16, 0.18, 3.5), Color(0.31, 0.30, 0.28))
		_add_railway_box(Vector3(131.2, 0.20, float(z)), Vector3(0.16, 0.18, 3.5), Color(0.31, 0.30, 0.28))
		_add_railway_box(Vector3(130, 0.12, float(z)), Vector3(3.5, 0.16, 0.28), Color(0.25, 0.19, 0.13))

	# A branch line reaches the countryside platform; a second siding serves the freight yard.
	_add_flat_surface(Vector3(123, 0.045, 54), Vector2(18, 3.8), Color(0.16, 0.16, 0.16))
	_add_flat_surface(Vector3(119, 0.045, 65), Vector2(3.8, 25), Color(0.16, 0.16, 0.16))
	_add_flat_surface(Vector3(125, 0.045, 78), Vector2(14, 3.8), Color(0.16, 0.16, 0.16))
	for x in range(117, 131, 4):
		_add_railway_box(Vector3(float(x), 0.20, 52.8), Vector3(3.5, 0.18, 0.16), Color(0.31, 0.30, 0.28))
		_add_railway_box(Vector3(float(x), 0.20, 55.2), Vector3(3.5, 0.18, 0.16), Color(0.31, 0.30, 0.28))
		_add_railway_box(Vector3(float(x), 0.12, 54), Vector3(0.28, 0.16, 3.5), Color(0.25, 0.19, 0.13))
	for z in range(57, 79, 4):
		_add_railway_box(Vector3(117.8, 0.20, float(z)), Vector3(0.16, 0.18, 3.5), Color(0.31, 0.30, 0.28))
		_add_railway_box(Vector3(120.2, 0.20, float(z)), Vector3(0.16, 0.18, 3.5), Color(0.31, 0.30, 0.28))
		_add_railway_box(Vector3(119, 0.12, float(z)), Vector3(3.5, 0.16, 0.28), Color(0.25, 0.19, 0.13))
	for x in range(120, 132, 4):
		_add_railway_box(Vector3(float(x), 0.20, 76.8), Vector3(3.5, 0.18, 0.16), Color(0.31, 0.30, 0.28))
		_add_railway_box(Vector3(float(x), 0.20, 79.2), Vector3(3.5, 0.18, 0.16), Color(0.31, 0.30, 0.28))
		_add_railway_box(Vector3(float(x), 0.12, 78), Vector3(0.28, 0.16, 3.5), Color(0.25, 0.19, 0.13))

	# Northline Fields station sits beside the farm approach, away from the town's central streets.
	_add_flat_surface(Vector3(106, 0.42, 53.8), Vector2(25, 5.2), Color(0.49, 0.47, 0.42))
	_add_flat_surface(Vector3(106, 0.07, 65), Vector2(5, 18), Color(0.42, 0.40, 0.35))
	_add_building(Vector3(99, 0, 43), Vector3(10, 4.8, 7))
	_add_railway_box(Vector3(106, 3.8, 53.8), Vector3(13, 0.25, 4.3), Color(0.24, 0.27, 0.28))
	for x in [100.0, 112.0]:
		for z in [52.2, 55.4]:
			_add_railway_box(Vector3(x, 1.9, z), Vector3(0.2, 3.8, 0.2), Color(0.20, 0.21, 0.22))
	_add_bench(Vector3(101, 0.42, 53.5))
	_add_bench(Vector3(111, 0.42, 53.5))
	_add_streetlamp(Vector3(96, 0.42, 53.5))
	_add_world_interactable("northline_fields_station", "Northline Fields station", "This rural platform serves the farm district, produce collection yard, and Northline countryside. The pedestrian path follows the farm track toward the packing shed.", "Northline Fields remains a quiet rural stop. The main town station is reached by following the railway north.", Vector3(106, 0.45, 51), "E  INSPECT")
	_add_world_interactable("northline_fields_timetable", "Northline Fields timetable", "Passenger services connect Northline Fields with Bell Street East. The station attendant can help with local route information.", "The timetable board lists the local passenger route and rural station facilities.", Vector3(114, 0.45, 50), "E  READ")
	_add_world_interactable("northline_fields_path", "Farm district station path", "The marked footpath leads east toward the produce collection yard and the Northline farm track.", "The farm path continues toward the packing shed and produce collection yard.", Vector3(106, 0, 65), "E  READ")

	# Freight handling yard: loading apron, small goods shed, stacks, and a stationary boxcar.
	_add_flat_surface(Vector3(126, 0.055, 91), Vector2(24, 18), Color(0.34, 0.32, 0.28))
	_add_building(Vector3(116, 0, 91), Vector3(10, 5.5, 8))
	_add_railway_box(Vector3(126, 0.20, 88), Vector3(3.5, 0.18, 0.16), Color(0.31, 0.30, 0.28))
	_add_railway_box(Vector3(126, 0.20, 90.4), Vector3(3.5, 0.18, 0.16), Color(0.31, 0.30, 0.28))
	_add_railway_box(Vector3(126, 0.12, 89.2), Vector3(0.28, 0.16, 3.5), Color(0.25, 0.19, 0.13))
	_add_railway_box(Vector3(126, 1.35, 82.5), Vector3(2.8, 2.4, 7.0), Color(0.43, 0.24, 0.17))
	_add_railway_box(Vector3(126, 2.62, 82.5), Vector3(2.9, 0.18, 7.1), Color(0.19, 0.20, 0.21))
	for side in [-1.0, 1.0]:
		for axle in [-2.2, 2.2]:
			_add_railway_box(Vector3(126 + side * 1.48, 0.55, 82.5 + axle), Vector3(0.18, 0.72, 0.55), Color(0.07, 0.075, 0.08))
	_add_railway_box(Vector3(122, 1.1, 93), Vector3(2.4, 2.2, 2.4), Color(0.48, 0.35, 0.20))
	_add_railway_box(Vector3(129, 1.1, 94), Vector3(2.4, 2.2, 2.4), Color(0.38, 0.31, 0.22))
	_add_railway_box(Vector3(134, 1.1, 91), Vector3(2.4, 2.2, 2.4), Color(0.52, 0.39, 0.23))
	_add_world_interactable("northline_freight_yard", "Northline freight yard", "The small freight yard handles boxed farm produce and general supplies for the Northline district. Goods are sorted at the shed before being moved onward.", "The yard is between deliveries. The stacked crates are ready for the next scheduled collection.", Vector3(119, 0, 91), "E  INSPECT")
	_add_world_interactable("northline_goods_shed", "Northline goods shed", "The shed stores market produce and rural supplies awaiting collection. The loading apron keeps the station road clear.", "The goods shed is tidy and ready for the next shipment.", Vector3(116, 0, 85), "E  LOOK")
	_add_world_interactable("northline_freight_car", "Parked freight wagon", "This stationary goods wagon is used for boxed produce and general freight. It is currently being prepared for its next scheduled loading.", "The freight wagon is secured in the yard and awaiting its next loading.", Vector3(126, 0, 79), "E  INSPECT")
	# Working loading apron: pallet bays, dock edge, covered sorting area, and a hand trolley.
	_add_flat_surface(Vector3(121, 0.12, 88), Vector2(11, 5.5), Color(0.43, 0.39, 0.32))
	_add_railway_box(Vector3(120.5, 0.48, 85.1), Vector3(8.5, 0.55, 0.35), Color(0.27, 0.27, 0.25))
	_add_railway_box(Vector3(120.5, 2.8, 91.8), Vector3(9.5, 0.22, 5.2), Color(0.24, 0.27, 0.28))
	for support_x in [116.2, 124.8]:
		_add_railway_box(Vector3(support_x, 1.45, 91.8), Vector3(0.22, 2.9, 0.22), Color(0.22, 0.24, 0.24))
	for bay in range(3):
		var bay_x := 117.0 + float(bay) * 3.4
		_add_railway_box(Vector3(bay_x, 0.32, 86.8), Vector3(2.6, 0.18, 2.2), Color(0.24, 0.21, 0.17))
		_add_railway_box(Vector3(bay_x, 0.78, 86.8), Vector3(2.1, 0.78, 1.7), [Color(0.48, 0.31, 0.18), Color(0.39, 0.43, 0.25), Color(0.53, 0.39, 0.22)][bay])
		_add_railway_box(Vector3(bay_x, 1.22, 86.8), Vector3(2.12, 0.08, 1.72), Color(0.28, 0.22, 0.16))
	_add_railway_box(Vector3(114.8, 0.65, 87.0), Vector3(0.75, 0.12, 1.1), Color(0.12, 0.13, 0.13))
	_add_railway_box(Vector3(114.8, 1.05, 87.0), Vector3(0.12, 0.72, 0.12), Color(0.18, 0.19, 0.18))
	_add_world_interactable("northline_freight_manifest", "Freight loading manifest", "The manifest lists the market produce and rural supplies due for dispatch. Check the paperwork before the yard crew starts loading.", "The manifest is pinned beside the loading apron. The current consignment is awaiting inspection.", Vector3(113.8, 0, 87), "E  READ")
	_add_world_interactable("northline_freight_pallets", "Produce loading pallets", "Three pallet bays are marked for boxed vegetables, orchard fruit, and general farm goods. The consignment is ready for a final count.", "The pallet bays are checked and staged beside the loading dock.", Vector3(121, 0, 84.5), "E  INSPECT")
	_add_world_interactable("northline_loading_dock", "Freight loading dock", "The covered dock keeps produce dry while crates are sorted and transferred to the waiting wagon.", "The loading dock is clear. The pallet bays are ready for the next collection.", Vector3(121, 0, 94.5), "E  INSPECT")

	# A shallow drainage channel passes beneath a short raised railway deck.
	_add_flat_surface(Vector3(130, 0.025, 22), Vector2(12, 2.8), Color(0.10, 0.19, 0.21))
	_add_railway_box(Vector3(130, -0.35, 20.7), Vector3(4.8, 0.7, 0.55), Color(0.34, 0.33, 0.30))
	_add_railway_box(Vector3(130, -0.35, 23.3), Vector3(4.8, 0.7, 0.55), Color(0.34, 0.33, 0.30))
	_add_railway_box(Vector3(130, 0.34, 22), Vector3(4.2, 0.22, 5.2), Color(0.38, 0.34, 0.27))
	_add_world_interactable("northline_rail_drainage_bridge", "Northline railway drainage bridge", "The railway crosses a shallow drainage channel on a short reinforced deck. Stone-colored supports protect the banks and keep the track bed level.", "The drainage channel runs beneath the rural railway before continuing toward the farm fields.", Vector3(134, 0, 22), "E  INSPECT")

	# A compact signal cabin oversees the rural junction and station approach.
	_add_building(Vector3(122, 0, 43), Vector3(7, 4.2, 6))
	_add_railway_box(Vector3(122, 2.25, 39.85), Vector3(4.5, 0.35, 0.18), Color(0.22, 0.25, 0.27))
	_add_railway_box(Vector3(122, 3.25, 43), Vector3(2.4, 0.16, 2.2), Color(0.18, 0.20, 0.21))
	_add_world_interactable("northline_signal_cabin", "Northline signal cabin", "The signal cabin oversees the branch junction, rural passenger platform, and freight siding. Its route board records the local railway movements.", "The signal cabin remains staffed during scheduled passenger and freight movements.", Vector3(122, 0, 39.5), "E  INSPECT")
	for signal_z in [49.0, 60.0]:
		_add_railway_box(Vector3(133.1, 2.2, signal_z), Vector3(0.18, 4.4, 0.18), Color(0.16, 0.17, 0.18))
		_add_railway_box(Vector3(133.1, 4.35, signal_z), Vector3(0.72, 0.9, 0.42), Color(0.12, 0.13, 0.14))
		_add_railway_box(Vector3(133.1, 4.45, signal_z - 0.13), Vector3(0.22, 0.22, 0.12), Color(0.72, 0.16, 0.12))
		_add_railway_box(Vector3(133.1, 4.16, signal_z - 0.13), Vector3(0.22, 0.22, 0.12), Color(0.82, 0.67, 0.18))
	_add_world_interactable("northline_branch_signals", "Northline branch signals", "These fixed signal heads identify the rural branch and station approach. The signal cabin coordinates passenger movements through the junction.", "The branch signals mark the approach to Northline Fields and the freight siding.", Vector3(135, 0, 54), "E  READ")

	# The farm track now reaches the freight-side crossing on the extended railway.
	_add_flat_surface(Vector3(132, 0.035, 96), Vector2(16, 7), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(132, 0.05, 91.8), Vector2(16, 1.5), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(132, 0.05, 100.2), Vector2(16, 1.5), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(130, 0.25, 96), Vector2(7.8, 8.2), Color(0.39, 0.36, 0.30))
	for x_mark in range(127, 134, 2):
		_add_flat_surface(Vector3(float(x_mark), 0.27, 96), Vector2(0.55, 7.6), Color(0.88, 0.82, 0.66))
	for post_x in [126.2, 133.8]:
		_add_railway_box(Vector3(post_x, 1.5, 96), Vector3(0.32, 3.0, 0.32), Color(0.16, 0.17, 0.18))
		_add_railway_box(Vector3(post_x, 3.1, 96), Vector3(0.8, 0.8, 0.55), Color(0.12, 0.13, 0.14))
		_add_railway_box(Vector3(post_x, 3.15, 95.82), Vector3(0.24, 0.24, 0.12), Color(0.78, 0.15, 0.12))
		_add_railway_box(Vector3(post_x, 3.15, 96.18), Vector3(0.24, 0.24, 0.12), Color(0.78, 0.15, 0.12))
		_add_railway_box(Vector3(post_x, 1.55, 96), Vector3(0.24, 0.24, 0.24), Color(0.88, 0.78, 0.58))
	# Static striped barrier arms span the road width without physics or timers.
	for segment in range(7):
		var arm_tint := Color(0.88, 0.84, 0.72) if segment % 2 == 0 else Color(0.72, 0.16, 0.12)
		_add_railway_box(Vector3(126.2, 1.95, 92.8 + float(segment) * 1.05), Vector3(0.14, 0.12, 1.08), arm_tint)
		_add_railway_box(Vector3(133.8, 1.95, 92.8 + float(segment) * 1.05), Vector3(0.14, 0.12, 1.08), arm_tint)
	_add_world_interactable("northline_farm_level_crossing", "Northline farm railway crossing", "The farm track crosses the rural passenger line here. Road markings, warning posts, and lowered-style barrier arms identify the railway right of way. Stop and check the crossing before proceeding.", "The level crossing links the farm track with the freight yard approach. Use the marked crossing and remain clear of the railway.", Vector3(137, 0, 96), "E  INSPECT")

	var station_master := _add_npc("Ruth Calder", "northline_station_ruth", "Welcome to Northline Fields. This platform serves the farms and the small freight yard. The town connection is listed on the timetable.", Vector3(103, 0.45, 53.5))
	var yard_worker := _add_npc("Owen Price", "northline_yard_owen", "I help sort the produce and supplies that pass through the goods shed. The farm track makes it easy to reach the collection yard.", Vector3(119, 0, 94))
	var rural_schedule := RESIDENT_SCHEDULE_SCRIPT.new()
	rural_schedule.setup([
		{"actor": station_master, "home": Vector3(103, 0.45, 53.5), "garden": Vector3(106, 0.45, 65), "lane": Vector3(99, 0, 43)},
		{"actor": yard_worker, "home": Vector3(119, 0, 94), "garden": Vector3(126, 0, 89), "lane": Vector3(116, 0, 85)}
	])
	add_child(rural_schedule)



func _build_goods_depot(player_ref: CharacterBody3D) -> void:
	# A short farm-road spur connects the collection yards to a separate distribution depot.
	_add_flat_surface(Vector3(86, 0.035, 87), Vector2(7, 18), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(96, 0.035, 78), Vector2(22, 7), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(106, 0.035, 71), Vector2(7, 14), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(91, 0.05, 78), Vector2(12, 1.4), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(96, 0.05, 82), Vector2(1.4, 8), Color(0.31, 0.30, 0.27))

	# The depot is separate from the railway goods shed and serves road deliveries.
	_add_flat_surface(Vector3(87, 0.06, 83), Vector2(15, 13), Color(0.34, 0.32, 0.28))
	_add_building(Vector3(76, 0, 82), Vector3(14, 6.2, 10))
	_add_railway_box(Vector3(76, 3.35, 76.85), Vector3(12.5, 0.3, 0.35), Color(0.20, 0.24, 0.26))
	_add_railway_box(Vector3(76, 2.5, 76.65), Vector3(10.5, 0.18, 0.18), Color(0.27, 0.28, 0.27))
	_add_railway_box(Vector3(76, 0.9, 76.72), Vector3(4.2, 1.8, 0.16), Color(0.18, 0.20, 0.21))
	_add_railway_box(Vector3(76, 1.85, 76.62), Vector3(4.4, 0.12, 0.12), Color(0.32, 0.33, 0.31))

	# Covered receiving apron, marked storage bays, and stacked stock.
	_add_railway_box(Vector3(87, 3.25, 82.5), Vector3(11, 0.24, 7.5), Color(0.22, 0.25, 0.26))
	for support_x in [82.2, 91.8]:
		for support_z in [79.2, 85.8]:
			_add_railway_box(Vector3(support_x, 1.6, support_z), Vector3(0.2, 3.2, 0.2), Color(0.22, 0.24, 0.24))
	for bay in range(3):
		var bay_x := 83.5 + float(bay) * 3.4
		_add_railway_box(Vector3(bay_x, 0.16, 88), Vector3(2.7, 0.12, 2.6), Color(0.23, 0.22, 0.19))
		_add_railway_box(Vector3(bay_x, 0.72, 88), Vector3(2.15, 0.95, 2.0), [Color(0.43, 0.30, 0.19), Color(0.34, 0.39, 0.25), Color(0.48, 0.38, 0.24)][bay])
		_add_railway_box(Vector3(bay_x, 1.25, 88), Vector3(2.18, 0.08, 2.02), Color(0.27, 0.22, 0.17))
	_add_railway_box(Vector3(93, 0.75, 85.5), Vector3(1.2, 0.16, 1.7), Color(0.15, 0.16, 0.16))
	_add_railway_box(Vector3(93, 1.2, 85.5), Vector3(0.14, 0.85, 0.14), Color(0.18, 0.19, 0.18))
	_add_railway_box(Vector3(87, 1.1, 77.5), Vector3(2.8, 2.2, 1.4), Color(0.40, 0.30, 0.21))
	_add_railway_box(Vector3(87, 2.25, 77.5), Vector3(2.9, 0.14, 1.5), Color(0.20, 0.21, 0.21))

	# Simple delivery truck parked at the receiving apron; visual-only by design.
	_add_railway_box(Vector3(96, 0.95, 84), Vector3(2.5, 1.7, 4.2), Color(0.34, 0.39, 0.38))
	_add_railway_box(Vector3(96, 1.35, 81.6), Vector3(2.35, 1.25, 1.7), Color(0.58, 0.58, 0.49))
	for wheel_z in [82.4, 85.5]:
		for wheel_x in [94.65, 97.35]:
			_add_railway_box(Vector3(wheel_x, 0.42, wheel_z), Vector3(0.22, 0.68, 0.72), Color(0.07, 0.075, 0.08))

	var depot_sign := Label3D.new()
	depot_sign.text = "NORTHLINE GOODS DEPOT"
	depot_sign.position = Vector3(76, 4.6, 76.55)
	depot_sign.font_size = 22
	depot_sign.modulate = Color(0.95, 0.84, 0.64)
	depot_sign.rotation.y = PI
	add_child(depot_sign)
	var loading_sign := Label3D.new()
	loading_sign.text = "RECEIVING  |  SORTING  |  DISPATCH"
	loading_sign.position = Vector3(87, 3.9, 78.4)
	loading_sign.font_size = 15
	loading_sign.modulate = Color(0.9, 0.82, 0.66)
	loading_sign.rotation.y = PI
	add_child(loading_sign)

	_add_world_interactable("northline_depot_manifest", "Goods depot manifest", "The depot manifest lists produce from the Northline farms, household supplies for the hamlet, and parcels for the Bell Street shops. The receiving clerk checks each incoming category before dispatch.", "The manifest is current. Farm produce, household goods, and town parcels are separated into their marked storage bays.", Vector3(80, 0, 76.2), "E  READ")
	_add_world_interactable("northline_depot_inventory", "Depot storage bays", "The three storage bays are organized for farm produce, household supplies, and town parcels. The stock count matches the latest receiving sheet.", "The depot stock is sorted and ready for the next scheduled collection.", Vector3(87, 0, 89.2), "E  INSPECT")
	_add_world_interactable("northline_depot_loading_bay", "Depot receiving and dispatch bay", "The covered apron is used by local delivery vehicles to collect sorted goods and transfer them to the railway freight yard or town shops.", "The dispatch apron is clear. The delivery truck is parked beside the marked loading bays.", Vector3(94, 0, 78.5), "E  INSPECT")
	_add_world_interactable("northline_depot_road_link", "Northline depot service road", "This service road links the farm track, goods depot, and Northline Fields station approach. It keeps local deliveries away from the busiest part of the farm lane.", "Follow the service road south to the farm track or east to the station path.", Vector3(86, 0, 94), "E  READ")

	var depot_clerk := _add_npc("Martha Cole", "northline_depot_clerk", "I coordinate the goods depot. Produce comes in from the farms, household supplies arrive from the town, and we sort everything before the next collection.", Vector3(80, 0, 74))
	var delivery_driver := _add_npc("Henry Vale", "northline_depot_henry", "I run the local delivery route between the depot, the farm track, and the station. The marked bays keep every consignment in the right place.", Vector3(94, 0, 87))
	var depot_schedule := RESIDENT_SCHEDULE_SCRIPT.new()
	depot_schedule.resident_arrived.connect(_on_resident_arrived)
	depot_schedule.setup([
		{"actor": depot_clerk, "home": Vector3(80, 0, 74), "garden": Vector3(87, 0, 82), "lane": Vector3(80, 0, 76)},
		{"actor": delivery_driver, "home": Vector3(94, 0, 87), "garden": Vector3(96, 0, 78), "lane": Vector3(86, 0, 94)}
	])
	add_child(depot_schedule)



func _build_delivery_network(player_ref: CharacterBody3D) -> void:
	# Rural delivery route follows the farm track and adds a short connection to the hamlet store.
	_add_flat_surface(Vector3(-52, 0.035, 93), Vector2(7, 12), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(-52, 0.05, 86.5), Vector2(7, 1.4), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(22, 0.035, 96), Vector2(112, 7), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(22, 0.05, 92.2), Vector2(112, 1.2), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(22, 0.05, 99.8), Vector2(112, 1.2), Color(0.31, 0.30, 0.27))
	# A marked turnout gives the rural delivery vehicle a safe place to pause near the collection yard.
	_add_flat_surface(Vector3(107, 0.065, 108), Vector2(13, 9), Color(0.34, 0.32, 0.28))
	for x in [102.0, 112.0]:
		_add_railway_box(Vector3(x, 0.22, 108), Vector3(0.18, 0.12, 7.2), Color(0.82, 0.76, 0.62))
	for z in [104.5, 111.5]:
		_add_railway_box(Vector3(107, 0.22, z), Vector3(10.2, 0.12, 0.18), Color(0.82, 0.76, 0.62))

	# Route marker posts use the same low-cost visual language as existing rural signs.
	for marker_at in [Vector3(86, 0, 96), Vector3(107, 0, 108), Vector3(-52, 0, 89)]:
		_add_railway_box(marker_at + Vector3(0, 1.1, 0), Vector3(0.18, 2.2, 0.18), Color(0.22, 0.24, 0.22))
		_add_railway_box(marker_at + Vector3(0.95, 1.65, 0), Vector3(2.0, 0.62, 0.14), Color(0.28, 0.34, 0.29))
	_add_world_interactable("northline_delivery_route_board", "Northline rural delivery route", "The local delivery loop links the goods depot, farm produce collection yard, Northline Hamlet store, and railway freight yard. Follow the marked farm track and use the signed stopping areas.", "The rural delivery loop remains in service. Its regular stops are the produce collection yard and the hamlet general store.", Vector3(86, 0, 96), "E  READ")
	_add_world_interactable("northline_delivery_produce_stop", "Farm produce delivery stop", "This marked turnout serves the produce collection yard. Crates from the fields and orchard are checked here before being transferred to the depot or railway freight shed.", "The produce stop is clear. The collection yard is ready for the next scheduled pickup.", Vector3(107, 0, 108), "E  INSPECT")
	_add_world_interactable("northline_delivery_hamlet_stop", "Northline Hamlet delivery stop", "This roadside stop serves the hamlet general store. Household supplies and town parcels are unloaded here for local residents.", "The hamlet stop is ready for the next delivery. The general store is just up the lane.", Vector3(-52, 0, 89), "E  INSPECT")
	_add_world_interactable("northline_delivery_depot_dispatch", "Rural route dispatch board", "The dispatch sheet lists two stops: collect the produce consignment at the farm yard, then confirm the household-goods drop at Northline Hamlet. Return to Henry Vale when both stops are checked.", "The route sheet is posted at the depot. Complete the produce and hamlet stops before signing back in.", Vector3(80, 0, 79), "E  READ")

	var farm_collector := _add_npc("Beatrice Lane", "northline_produce_beatrice", "I coordinate the farm collection point. The crates are sorted by field and orchard before the depot truck takes them onward.", Vector3(108, 0, 105))
	var hamlet_shopkeeper := _add_npc("Arthur Webb", "northline_hamlet_arthur", "The delivery stop is useful for the general store. It keeps our everyday supplies moving without sending every cart into the town centre.", Vector3(-52, 0, 85))
	var route_schedule := RESIDENT_SCHEDULE_SCRIPT.new()
	route_schedule.resident_arrived.connect(_on_resident_arrived)
	route_schedule.setup([
		{"actor": farm_collector, "home": Vector3(108, 0, 105), "garden": Vector3(109, 0, 112), "lane": Vector3(107, 0, 108)},
		{"actor": hamlet_shopkeeper, "home": Vector3(-52, 0, 85), "garden": Vector3(-60, 0, 91), "lane": Vector3(-52, 0, 89)}
	])
	add_child(route_schedule)



func _build_countryside_visitor_centre(player_ref: CharacterBody3D) -> void:
	# A signed spur brings visitors from the farm track to a compact regional information stop.
	_add_flat_surface(Vector3(-18, 0.035, 106.5), Vector2(7, 21), Color(0.075, 0.082, 0.09))
	_add_flat_surface(Vector3(-18, 0.05, 116.5), Vector2(13, 5), Color(0.31, 0.30, 0.27))
	_add_flat_surface(Vector3(-18, 0.06, 119.5), Vector2(20, 8), Color(0.34, 0.32, 0.28))
	# Marked visitor parking and a short accessible path lead to the entrance.
	for x in [-24.0, -18.0, -12.0]:
		_add_railway_box(Vector3(x, 0.13, 116.5), Vector3(0.16, 0.08, 4.8), Color(0.82, 0.78, 0.66))
	_add_flat_surface(Vector3(-18, 0.075, 122.0), Vector2(4.0, 3.0), Color(0.52, 0.50, 0.44))
	_add_building(Vector3(-18, 0, 132), Vector3(16, 8, 12))
	_add_room_box(Vector3(-18, 4.25, 125.85), Vector3(10.5, 0.38, 0.28), Color(0.25, 0.31, 0.30))
	_add_room_box(Vector3(-18, 3.1, 125.72), Vector3(5.4, 1.2, 0.16), Color(0.18, 0.23, 0.23))
	var centre_sign := Label3D.new()
	centre_sign.text = "NORTHLINE  |  VISITOR CENTRE"
	centre_sign.position = Vector3(-18, 5.2, 125.55)
	centre_sign.font_size = 25
	centre_sign.modulate = Color(0.96, 0.85, 0.67)
	centre_sign.rotation.y = PI
	add_child(centre_sign)
	_add_streetlamp(Vector3(-29, 0, 117))
	_add_streetlamp(Vector3(-7, 0, 117))

	# Regional map, walking-route kiosk, and visitor facilities outside.
	_add_room_box(Vector3(-29.0, 1.45, 124.0), Vector3(0.22, 2.9, 0.22), Color(0.20, 0.22, 0.21))
	_add_room_box(Vector3(-29.0, 2.45, 124.0), Vector3(3.8, 1.6, 0.18), Color(0.29, 0.34, 0.31))
	_add_world_interactable("northline_regional_map", "Northline regional route map", "Regional routes: Northline Hamlet and the farm track to the east; Willow Run bridge and riverside path; Willow Lake to the west; the woodland trail and ranger cabin; Ridgeview Lodge on the mountain road; and passenger rail at Bell Street East and Northline Fields. The map marks public paths and visitor facilities.", "The regional map remains posted here. The marked routes connect the hamlet, lake, woodland, lodge, farms, and railway stations.", Vector3(-29, 0, 122.7), "E  READ MAP")
	_add_world_interactable("northline_trail_information", "Countryside walking routes", "The local walking guide recommends the Willow Bend riverside rest stop, the Willow Lake shore path, the Northline woodland loop, and the Ridgeview lookout. Stay on marked public paths and check the route board before setting out.", "The walking guide is unchanged. The route markers identify the public paths and their return connections.", Vector3(-7, 0, 122.7), "E  READ")
	_add_world_interactable("northline_visitor_calendar", "Northline visitor calendar", "The community calendar lists the Bell Street market day, seasonal produce collections, the countryside reading room events, and the railway timetable notices.", "The calendar is updated with market days, harvest collections, and local public events.", Vector3(-18, 0, 117.5), "E  READ")

	# Picnic shelter, drinking fountain, cycle stands, and a separate public facilities block.
	_add_flat_surface(Vector3(-38, 0.045, 120), Vector2(12, 10), Color(0.27, 0.30, 0.22))
	_add_room_box(Vector3(-38, 2.8, 120), Vector3(10, 0.22, 7), Color(0.24, 0.22, 0.18))
	for support_x in [-42.5, -33.5]:
		for support_z in [117.0, 123.0]:
			_add_room_box(Vector3(support_x, 1.4, support_z), Vector3(0.16, 2.8, 0.16), Color(0.24, 0.23, 0.20))
	_add_bench(Vector3(-40, 0, 119))
	_add_bench(Vector3(-36, 0, 122))
	_add_world_interactable("northline_picnic_shelter", "Northline picnic shelter", "A covered public rest area beside the visitor centre. The notice asks visitors to take their litter with them and leave the tables ready for the next group.", "The picnic shelter is open and maintained for day visitors.", Vector3(-38, 0, 125), "E  INSPECT")
	_add_room_box(Vector3(-6, 1.5, 132), Vector3(6, 3, 5), Color(0.39, 0.38, 0.33))
	_add_room_box(Vector3(-6, 3.08, 132), Vector3(6.4, 0.18, 5.4), Color(0.24, 0.25, 0.23))
	_add_world_interactable("northline_public_facilities", "Public rest facilities", "The small public facilities block is maintained for visitors using the regional paths. The accessible approach is kept clear.", "The public facilities remain open during visitor-centre hours.", Vector3(-6, 0, 128.8), "E  INSPECT")
	_add_room_box(Vector3(-28, 0.75, 115), Vector3(0.5, 1.5, 0.5), Color(0.34, 0.40, 0.42))
	_add_room_box(Vector3(-28, 1.55, 115), Vector3(0.7, 0.16, 0.7), Color(0.52, 0.62, 0.64))
	_add_world_interactable("northline_drinking_fountain", "Visitor drinking fountain", "A simple drinking fountain serves walkers arriving from the farm track and woodland paths.", "The drinking fountain is available beside the visitor parking area.", Vector3(-27.2, 0, 114.5), "E  INSPECT")
	for rack_x in [-10.0, -8.8]:
		_add_room_box(Vector3(rack_x, 0.62, 115), Vector3(0.12, 1.24, 1.8), Color(0.18, 0.20, 0.20))
	_add_world_interactable("northline_cycle_racks", "Visitor bicycle racks", "Bicycle stands are provided beside the visitor centre entrance. The regional map shows the public road and path connections.", "The bicycle racks are available beside the entrance.", Vector3(-9, 0, 113.8), "E  INSPECT")

	# A compact, enterable information hall with reception, seating, brochures, and a wall map.
	var entrance := StaticBody3D.new()
	entrance.set_script(INTERIOR_PORTAL_SCRIPT)
	entrance.portal_name = "the Northline Countryside Visitor Centre"
	entrance.target_id = "enter_northline_visitor_centre"
	entrance.destination_position = Vector3(-18, -16.8, 130)
	entrance.destination_rotation_y = PI
	entrance.position = Vector3(-18, 0, 125.5)
	add_child(entrance)
	entrance.setup(player_ref)
	entrance.interacted.connect(_on_world_interaction)
	var x := -18.0
	var y := -18.0
	var z := 130.0
	var wall := Color(0.34, 0.35, 0.31)
	_add_room_box(Vector3(x, y - 0.12, z), Vector3(14, 0.24, 10), Color(0.29, 0.28, 0.23))
	_add_room_box(Vector3(x, y + 2.0, z + 5.0), Vector3(14, 4, 0.25), wall)
	_add_room_box(Vector3(x - 7.0, y + 2.0, z), Vector3(0.25, 4, 10), wall)
	_add_room_box(Vector3(x + 7.0, y + 2.0, z), Vector3(0.25, 4, 10), wall)
	_add_room_box(Vector3(x - 5.0, y + 2.0, z - 5.0), Vector3(4, 4, 0.25), wall)
	_add_room_box(Vector3(x + 5.0, y + 2.0, z - 5.0), Vector3(4, 4, 0.25), wall)
	_add_room_box(Vector3(x, y + 0.72, z + 2.8), Vector3(7.5, 1.35, 1.0), Color(0.27, 0.19, 0.12))
	_add_room_box(Vector3(x, y + 1.48, z + 2.22), Vector3(3.0, 0.12, 0.42), Color(0.52, 0.43, 0.29))
	for seat_x in [-4.3, -1.6, 1.6, 4.3]:
		_add_bench(Vector3(x + seat_x, y, z - 1.0))
	_add_room_box(Vector3(x - 4.8, y + 1.55, z - 4.55), Vector3(3.8, 2.1, 0.18), Color(0.23, 0.31, 0.28))
	_add_room_box(Vector3(x + 4.8, y + 1.55, z - 4.55), Vector3(3.8, 2.1, 0.18), Color(0.28, 0.31, 0.33))
	_add_world_interactable("northline_visitor_reception", "Visitor centre reception", "Welcome to Northline. The reception desk provides regional route information, public facility details, railway connections, and notices for local events.", "The visitor centre staff can help with the regional map, marked walking routes, and public transport information.", Vector3(x, y, z + 1.45), "E  ASK")
	_add_world_interactable("northline_visitor_wall_map", "Regional wall map", "The wall map links Northline Hamlet, the farm and orchard, Willow Run, Willow Lake, the woodland trail, Ridgeview Lodge, and both passenger stations. Public walking routes are marked separately from roads.", "The wall map shows the same countryside connections and public walking routes.", Vector3(x - 4.8, y, z - 3.0), "E  READ")
	_add_world_interactable("northline_visitor_brochures", "Countryside guide brochures", "The brochures describe the Willow Lake shore, Willow Bend rest stop, woodland loop, Ridgeview lookout, local market, and Northline rail services.", "The guide brochures are arranged by destination beside the reception desk.", Vector3(x + 4.8, y, z - 3.0), "E  BROWSE")
	var exit_portal := StaticBody3D.new()
	exit_portal.set_script(INTERIOR_PORTAL_SCRIPT)
	exit_portal.portal_name = "the Northline visitor-centre forecourt"
	exit_portal.target_id = "exit_northline_visitor_centre"
	exit_portal.destination_position = Vector3(-18, 1.2, 121.8)
	exit_portal.destination_rotation_y = 0.0
	exit_portal.position = Vector3(x, y, z + 4.5)
	add_child(exit_portal)
	exit_portal.setup(player_ref)
	exit_portal.interacted.connect(_on_world_interaction)

	var coordinator := _add_npc("Grace Holloway", "northline_visitor_coordinator", "Welcome to Northline. I can point out the public paths, lakeside rest stop, woodland loop, and railway connections. The regional map outside is the best place to begin.", Vector3(-21, y, z + 1.2))
	var traveller := _add_npc("Peter Lang", "northline_visitor_traveller", "I came in on the train and picked up a countryside guide. I am planning to visit Willow Lake before walking the woodland trail.", Vector3(-14, 0, 119))
	var visitor_schedule := RESIDENT_SCHEDULE_SCRIPT.new()
	visitor_schedule.resident_arrived.connect(_on_resident_arrived)
	visitor_schedule.setup([
		{"actor": coordinator, "home": Vector3(-21, y, z + 1.2), "garden": Vector3(-18, 0, 120), "lane": Vector3(-18, 0, 114), "public": Vector3(-18, 0, 132), "public_name": "Northline Visitor Centre"},
		{"actor": traveller, "home": Vector3(-14, 0, 119), "garden": Vector3(-38, 0, 120), "lane": Vector3(-18, 0, 117), "public": Vector3(-18, 0, 132), "public_name": "Northline Visitor Centre"}
	])
	add_child(visitor_schedule)

func _add_rural_crate(at: Vector3, tint: Color) -> void:
	var crate := MeshInstance3D.new()
	var crate_mesh := BoxMesh.new()
	crate_mesh.size = Vector3(1.15, 0.85, 0.95)
	crate.mesh = crate_mesh
	crate.position = at + Vector3(0, 0.43, 0)
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	crate.material_override = material
	add_child(crate)

func _build_westfield_homesteads(player_ref: CharacterBody3D) -> void:
	# Westfield branches from the lower mountain-road approach.
	_add_flat_surface(Vector3(-72, 0.075, -12), Vector2(56, 4.8), Color(0.20, 0.19, 0.16))
	_add_flat_surface(Vector3(-43, 0.085, -49), Vector2(4.8, 74), Color(0.20, 0.19, 0.16))
	_add_flat_surface(Vector3(-35.5, 0.09, -49), Vector2(19.8, 4.8), Color(0.20, 0.19, 0.16))
	for z in [-30.0, -53.0, -76.0]:
		_add_flat_surface(Vector3(-35.5, 0.105, z), Vector2(19.8, 3.2), Color(0.25, 0.23, 0.19))
		_add_flat_surface(Vector3(-35.5, 0.12, z - 1.55), Vector2(18.5, 0.12), Color(0.65, 0.58, 0.43))
	_add_streetlamp(Vector3(-47, 0, -22))
	_add_streetlamp(Vector3(-47, 0, -60))
	_add_streetlamp(Vector3(-47, 0, -83))

	var properties := [
		{"id":"westfield_ashcroft","name":"Ashcroft Farm","family":"Clara Ashcroft","greeting":"Welcome. The Ashcroft place has been in our family for years. We keep the kitchen garden and the old red barn in good order.","z":-30.0,"trim":Color(0.43,0.22,0.15),"barn":Color(0.42,0.20,0.14),"garden":Color(0.20,0.29,0.16)},
		{"id":"westfield_meadow","name":"Meadowgate House","family":"Thomas Meadow","greeting":"Hello there. Meadowgate is a quiet place to live. I spend most mornings tending the vegetables and checking the tool shed.","z":-53.0,"trim":Color(0.28,0.34,0.29),"barn":Color(0.34,0.31,0.23),"garden":Color(0.22,0.31,0.17)},
		{"id":"westfield_brook","name":"Brookside Farm","family":"Ruth Brook","greeting":"Good day. Brookside has a small orchard garden and a stone-built store room. The lane makes it easy to reach the hamlet.","z":-76.0,"trim":Color(0.35,0.29,0.21),"barn":Color(0.37,0.34,0.29),"garden":Color(0.24,0.30,0.18)}
	]
	var schedule_entries: Array = []
	for property in properties:
		var z: float = property["z"]
		var house_at := Vector3(-22, 0, z)
		var barn_at := Vector3(-5, 0, z + 1.0)
		var trim_color: Color = property["trim"]
		var barn_color: Color = property["barn"]
		var garden_color: Color = property["garden"]
		_add_flat_surface(Vector3(-15, 0.025, z + 10.0), Vector2(30, 20), Color(0.25, 0.29, 0.19))
		_add_building(house_at, Vector3(12, 6.8, 9.5))
		_add_room_box(house_at + Vector3(0, 3.65, 0), Vector3(12.8, 0.34, 10.2), trim_color)
		_add_room_box(house_at + Vector3(0, 5.1, -4.9), Vector3(12.8, 0.22, 0.28), trim_color)
		_add_room_box(house_at + Vector3(-3.7, 1.3, -4.88), Vector3(2.2, 2.0, 0.12), Color(0.11, 0.18, 0.20))
		_add_room_box(house_at + Vector3(3.7, 1.3, -4.88), Vector3(2.2, 2.0, 0.12), Color(0.11, 0.18, 0.20))
		_add_room_box(barn_at + Vector3(0, 2.7, 0), Vector3(8.5, 5.4, 7.0), barn_color)
		_add_room_box(barn_at + Vector3(0, 5.45, 0), Vector3(9.0, 0.25, 7.5), trim_color)
		_add_room_box(barn_at + Vector3(0, 1.35, -3.58), Vector3(3.0, 2.7, 0.12), Color(0.20, 0.16, 0.12))
		_add_flat_surface(Vector3(-12.5, 0.045, z + 8.0), Vector2(7.0, 5.0), garden_color)
		for row in range(3):
			_add_flat_surface(Vector3(-12.5, 0.075, z + 6.4 + float(row) * 1.5), Vector2(5.8, 0.16), Color(0.40, 0.39, 0.22))
		_add_room_box(Vector3(-7.2, 0.65, z + 8.0), Vector3(0.9, 1.3, 0.9), Color(0.28, 0.24, 0.18))
		_add_room_box(Vector3(-5.0, 0.65, z + 6.0), Vector3(1.8, 1.3, 0.9), Color(0.31, 0.22, 0.13))
		_add_rural_fence(Vector3(-29, 0, z + 14), 6, 2.8)
		_add_rural_fence(Vector3(-29, 0, z - 1), 6, 2.8)
		_add_rural_tree(Vector3(-2.0, 0, z + 10.0))
		_add_rural_tree(Vector3(-31.5, 0, z + 8.0))
		var sign := Label3D.new()
		sign.text = String(property["name"]).to_upper()
		sign.position = house_at + Vector3(0, 4.0, -5.2)
		sign.font_size = 22
		sign.modulate = Color(0.95, 0.84, 0.65)
		sign.rotation.y = PI
		add_child(sign)
		var property_id: String = property["id"]
		var property_name: String = property["name"]
		_add_world_interactable(property_id + "_mailbox", property_name + " mailbox", "The mailbox carries the household name and a small brass number. Today's post includes a market circular and a note from the local service office.", "Only a couple of letters have arrived since the last visit.", Vector3(-29, 0, z - 5.5), "E  INSPECT")
		_add_world_interactable(property_id + "_garden", property_name + " kitchen garden", "The garden is divided into tidy vegetable beds with a small water barrel and a place to store hand tools. The household keeps the beds for everyday produce.", "The garden beds are being maintained and the next planting note is pinned near the back door.", Vector3(-12.5, 0, z + 11.0), "E  INSPECT")
		_add_world_interactable(property_id + "_barn", property_name + " outbuilding", "The outbuilding stores ordinary farm and garden equipment, spare timber, and seasonal supplies. A clear path connects it to the farmhouse and lane.", "The outbuilding is orderly, with tools returned to their usual places.", Vector3(-5, 0, z - 3.5), "E  INSPECT")
		var resident := _add_npc(String(property["family"]), property_id + "_resident", String(property["greeting"]), Vector3(-22, 0, z + 6.5))
		schedule_entries.append({"actor":resident,"home":Vector3(-22,0,z+6.5),"garden":Vector3(-12.5,0,z+8.0),"lane":Vector3(-43,0,z+1.0)})
	var homestead_schedule := RESIDENT_SCHEDULE_SCRIPT.new()
	homestead_schedule.resident_arrived.connect(_on_resident_arrived)
	homestead_schedule.setup(schedule_entries)
	add_child(homestead_schedule)
	_add_world_interactable("westfield_lane_board", "Westfield homesteads route board", "Westfield Lane serves Ashcroft Farm, Meadowgate House, and Brookside Farm. Each property has a mailbox, kitchen garden, and separate storage outbuilding. The lane reconnects to the lower Northline mountain road.", "The route board still points north to the lower mountain road and south toward the countryside walking network.", Vector3(-43, 0, -17.5), "E  READ")

func _build_westfield_community(player_ref: CharacterBody3D) -> void:
	# A pedestrian spine extends east from Westfield Lane. It stays clear of
	# the three existing farmstead footprints and reaches the new public hub.
	_add_flat_surface(Vector3(-16.5, 0.065, -18), Vector2(53, 2.8), Color(0.43, 0.41, 0.36))
	_add_flat_surface(Vector3(10, 0.07, -52.5), Vector2(2.8, 69), Color(0.43, 0.41, 0.36))
	_add_flat_surface(Vector3(25, 0.075, -68), Vector2(30, 2.8), Color(0.43, 0.41, 0.36))
	_add_flat_surface(Vector3(10, 0.08, -100), Vector2(2.8, 28), Color(0.43, 0.41, 0.36))
	_add_flat_surface(Vector3(24.5, 0.085, -114), Vector2(31, 3.2), Color(0.24, 0.22, 0.19))
	_add_flat_surface(Vector3(20, 0.09, -108.85), Vector2(3.0, 7.1), Color(0.25, 0.23, 0.20))
	_add_flat_surface(Vector3(40, 0.09, -108.85), Vector2(3.0, 7.1), Color(0.25, 0.23, 0.20))
	_add_streetlamp(Vector3(10, 0, -28))
	_add_streetlamp(Vector3(10, 0, -53))
	_add_streetlamp(Vector3(10, 0, -82))

	# Community green and school frontage.
	_add_flat_surface(Vector3(38, 0.035, -39), Vector2(19, 16), Color(0.27, 0.34, 0.23))
	_add_flat_surface(Vector3(15, 0.045, -39), Vector2(10, 2.4), Color(0.43, 0.41, 0.36))
	_add_flat_surface(Vector3(29, 0.045, -47.5), Vector2(36, 2.4), Color(0.43, 0.41, 0.36))
	_add_bench(Vector3(33, 0, -35))
	_add_bench(Vector3(43, 0, -43))
	_add_rural_tree(Vector3(30, 0, -34))
	_add_rural_tree(Vector3(47, 0, -44))
	_add_world_interactable("westfield_community_green", "Westfield Community Green", "A shared green sits between the schoolhouse and community hall. Residents use the benches for informal meetings, school notices, and seasonal community events.", "The green is tidy and the notice case lists the next school gathering and hall meeting.", Vector3(38, 0, -39), "E  INSPECT")
	_add_world_interactable("westfield_community_notice", "Community events notice case", "The notice case lists the school term dates, hall opening hours, a village clean-up morning, and the next residents meeting.", "The notice case has the current Westfield community calendar.", Vector3(46, 0, -38), "E  READ")

	# Westfield School: a compact one-storey schoolhouse with an enterable classroom.
	var school_at := Vector3(20, 0, -62)
	_add_flat_surface(Vector3(20, 0.025, -62), Vector2(17, 15), Color(0.31, 0.34, 0.29))
	_add_building(school_at, Vector3(12, 6.5, 9))
	_add_room_box(school_at + Vector3(0, 3.5, 0), Vector3(12.8, 0.3, 9.8), Color(0.35, 0.29, 0.22))
	_add_room_box(school_at + Vector3(0, 0.9, -4.62), Vector3(2.5, 1.8, 0.12), Color(0.17, 0.22, 0.24))
	_add_room_box(school_at + Vector3(-3.8, 1.6, -4.62), Vector3(2.0, 2.3, 0.12), Color(0.12, 0.19, 0.21))
	_add_room_box(school_at + Vector3(3.8, 1.6, -4.62), Vector3(2.0, 2.3, 0.12), Color(0.12, 0.19, 0.21))
	var school_sign := Label3D.new()
	school_sign.text = "WESTFIELD SCHOOL"
	school_sign.position = school_at + Vector3(0, 4.0, -4.9)
	school_sign.font_size = 25
	school_sign.modulate = Color(0.96, 0.86, 0.68)
	school_sign.rotation.y = PI
	add_child(school_sign)
	_build_westfield_public_room("Westfield School", "westfield_school", school_at, player_ref, Color(0.34, 0.36, 0.31), true)
	_add_world_interactable("westfield_school_notice", "School term notice", "The school notice lists ordinary classroom hours, the reading afternoon, and a parent gathering at the community hall.", "The school notice has the current term dates and community reading afternoon.", Vector3(13, 0, -54), "E  READ")

	# Community hall: public meeting room, local classes, and shared activities.
	var hall_at := Vector3(39, 0, -62)
	_add_flat_surface(Vector3(39, 0.025, -62), Vector2(17, 15), Color(0.34, 0.32, 0.27))
	_add_building(hall_at, Vector3(13, 7.0, 10))
	_add_room_box(hall_at + Vector3(0, 3.75, 0), Vector3(13.8, 0.3, 10.8), Color(0.25, 0.31, 0.32))
	_add_room_box(hall_at + Vector3(-4.2, 1.5, -5.12), Vector3(2.2, 2.2, 0.12), Color(0.12, 0.19, 0.21))
	_add_room_box(hall_at + Vector3(4.2, 1.5, -5.12), Vector3(2.2, 2.2, 0.12), Color(0.12, 0.19, 0.21))
	var hall_sign := Label3D.new()
	hall_sign.text = "WESTFIELD COMMUNITY HALL"
	hall_sign.position = hall_at + Vector3(0, 4.2, -5.35)
	hall_sign.font_size = 22
	hall_sign.modulate = Color(0.96, 0.86, 0.68)
	hall_sign.rotation.y = PI
	add_child(hall_sign)
	_build_westfield_public_room("Westfield Community Hall", "westfield_hall", hall_at, player_ref, Color(0.31, 0.34, 0.35), false)

	# A covered rural postal point complements the existing town civic office.
	_add_flat_surface(Vector3(20, 0.045, -35), Vector2(10, 7), Color(0.35, 0.33, 0.28))
	for x in [16.0, 24.0]:
		for z in [-37.5, -32.5]:
			_add_room_box(Vector3(x, 1.55, z), Vector3(0.18, 3.1, 0.18), Color(0.24, 0.19, 0.14))
	_add_room_box(Vector3(20, 3.2, -35), Vector3(9.0, 0.3, 6.0), Color(0.28, 0.23, 0.18))
	_add_room_box(Vector3(20, 0.85, -37.0), Vector3(5.5, 1.7, 0.9), Color(0.29, 0.23, 0.17))
	_add_world_interactable("westfield_post_counter", "Westfield rural post point", "The rural post point handles local letters, collection slips, and small parcel notices for the homesteads. Larger services remain available at Bell Street Post & Civic Office.", "The post point's collection board lists the next village round and parcel handover hours.", Vector3(20, 0, -37.5), "E  INSPECT")
	_add_world_interactable("westfield_post_boxes", "Westfield household post boxes", "Three labeled pigeonholes sort the mail for the Ashcroft, Meadow, and Brook households before the local delivery round.", "The household letters are sorted and ready for the next collection.", Vector3(24, 0, -35), "E  INSPECT")
	_add_world_interactable("westfield_parcel_shelf", "Westfield parcel shelf", "A small covered shelf holds ordinary household parcels awaiting collection. Each item is logged on the paper register.", "The parcel shelf is clear apart from the collection ledger.", Vector3(16, 0, -35), "E  INSPECT")

	# Two smaller cottages extend the residential lane without expanding the map.
	var households := [
		{"id":"westfield_cottage_ellis","name":"Ellis Cottage","resident":"Martha Ellis","z":-101.0,"color":Color(0.45,0.39,0.31),"garden":Color(0.22,0.30,0.18),"greeting":"Hello. I live at Ellis Cottage. The school and post point make this lane a very convenient place to call home."},
		{"id":"westfield_cottage_finch","name":"Finch Cottage","resident":"Peter Finch","z":-101.0,"color":Color(0.36,0.40,0.37),"garden":Color(0.24,0.31,0.18),"greeting":"Good day. I help keep Finch Cottage and its little garden in order. The community hall is where most of us catch up."}
	]
	var cottage_schedule: Array = []
	for index in range(households.size()):
		var household: Dictionary = households[index]
		var x: float = 20.0 if index == 0 else 40.0
		var z: float = household["z"]
		var house := Vector3(x, 0, z)
		var wall_color: Color = household["color"]
		_add_flat_surface(Vector3(x, 0.025, z + 8.0), Vector2(15, 17), Color(0.26, 0.31, 0.22))
		_add_building(house, Vector3(10, 6.0, 8.5))
		_add_room_box(house + Vector3(0, 3.15, 0), Vector3(10.8, 0.28, 9.2), wall_color.darkened(0.25))
		_add_room_box(house + Vector3(-3.0, 1.35, -4.38), Vector3(2.0, 2.0, 0.12), Color(0.12, 0.19, 0.21))
		_add_room_box(house + Vector3(3.0, 1.35, -4.38), Vector3(2.0, 2.0, 0.12), Color(0.12, 0.19, 0.21))
		var cottage_sign := Label3D.new()
		cottage_sign.text = String(household["name"]).to_upper()
		cottage_sign.position = house + Vector3(0, 3.6, -4.6)
		cottage_sign.font_size = 20
		cottage_sign.modulate = Color(0.96, 0.86, 0.68)
		cottage_sign.rotation.y = PI
		add_child(cottage_sign)
		_add_flat_surface(Vector3(x - 4.0, 0.05, z + 8.5), Vector2(4.5, 5.0), household["garden"])
		_add_rural_fence(Vector3(x + 5.7, 0, z + 8), 4, 2.5)
		_add_world_interactable(String(household["id"]) + "_mailbox", String(household["name"]) + " mailbox", "The cottage mailbox carries the household name and a small brass number. Today's post includes the local community calendar.", "Only a few letters have arrived since the last visit.", Vector3(x - 5.5, 0, z - 5.5), "E  INSPECT")
		_add_world_interactable(String(household["id"]) + "_garden", String(household["name"]) + " garden", "A small, carefully maintained cottage garden with a few vegetable beds and a water barrel.", "The cottage garden is tidy and the beds are being maintained.", Vector3(x - 4.0, 0, z + 10.0), "E  INSPECT")
		var actor := _add_npc(String(household["resident"]), String(household["id"]) + "_resident", String(household["greeting"]), Vector3(x, 0, z + 5.5))
		cottage_schedule.append({"actor":actor,"home":Vector3(x,0,z+5.5),"garden":Vector3(x-4,0,z+8.5),"lane":Vector3(10,0,-114)})
	var schoolteacher := _add_npc("Edith Palmer", "westfield_schoolteacher", "Welcome to Westfield School. The classroom is used for local lessons and a weekly reading afternoon. The community notice case has the term calendar.", Vector3(20, 0, -52))
	var hallkeeper := _add_npc("Robert Hayes", "westfield_hallkeeper", "Good day. I look after the community hall. The room is available for residents' meetings, classes, and local gatherings.", Vector3(39, 0, -52))
	var post_clerk := _add_npc("Nell Carter", "westfield_post_clerk", "Hello. I keep the village post point in order and sort letters for the nearby households. The collection board shows the next round.", Vector3(20, 0, -30))
	cottage_schedule.append({"actor":schoolteacher,"home":Vector3(20,0,-52),"garden":Vector3(38,0,-39),"lane":Vector3(10,0,-68)})
	cottage_schedule.append({"actor":hallkeeper,"home":Vector3(39,0,-52),"garden":Vector3(38,0,-39),"lane":Vector3(10,0,-53)})
	cottage_schedule.append({"actor":post_clerk,"home":Vector3(20,0,-30),"garden":Vector3(38,0,-39),"lane":Vector3(10,0,-28)})
	var community_routines := RESIDENT_SCHEDULE_SCRIPT.new()
	community_routines.resident_arrived.connect(_on_resident_arrived)
	community_routines.setup(cottage_schedule)
	add_child(community_routines)
	_add_country_route_marker(Vector3(10, 0, -22), "WESTFIELD LANE  |  SCHOOL  |  HALL")
	_add_world_interactable("westfield_community_route", "Westfield community route marker", "The pedestrian route links Westfield Lane, the rural post point, the schoolhouse, community hall, green, and two additional cottages.", "The marked footpath remains the main walking connection between Westfield homes and public services.", Vector3(10, 0, -22), "E  READ")


func _build_westfield_public_room(room_name: String, room_id: String, exterior: Vector3, player_ref: CharacterBody3D, wall_color: Color, school_room: bool) -> void:
	var interior := Vector3(exterior.x, -36, exterior.z)
	var x := interior.x
	var y := interior.y
	var z := interior.z
	_add_room_box(Vector3(x, y - 0.12, z), Vector3(13, 0.24, 10), Color(0.25, 0.23, 0.20))
	_add_interior_architecture_kit(Vector3(x, y, z), 13.0, 10.0, wall_color)
	_add_room_box(Vector3(x, y + 2.0, z + 5.0), Vector3(13, 4, 0.25), wall_color.darkened(0.25))
	_add_room_box(Vector3(x - 6.5, y + 2.0, z), Vector3(0.25, 4, 10), wall_color.darkened(0.25))
	_add_room_box(Vector3(x + 6.5, y + 2.0, z), Vector3(0.25, 4, 10), wall_color.darkened(0.25))
	_add_room_box(Vector3(x - 5.0, y + 2.0, z - 5.0), Vector3(3, 4, 0.25), wall_color.darkened(0.25))
	_add_room_box(Vector3(x + 5.0, y + 2.0, z - 5.0), Vector3(3, 4, 0.25), wall_color.darkened(0.25))
	if school_room:
		_add_room_box(Vector3(x - 3.5, y + 0.7, z - 1.8), Vector3(3.0, 1.4, 1.0), Color(0.34, 0.25, 0.16))
		_add_room_box(Vector3(x + 1.0, y + 0.7, z - 1.8), Vector3(3.0, 1.4, 1.0), Color(0.34, 0.25, 0.16))
		_add_room_box(Vector3(x, y + 1.8, z + 4.5), Vector3(5.0, 2.2, 0.18), Color(0.17, 0.24, 0.25))
		_add_world_interactable(room_id + "_classroom_board", "Classroom noticeboard", "The board displays the week's reading topic, classroom timetable, and a reminder about the community reading afternoon.", "The classroom timetable and reading topic are still current.", Vector3(x, y, z + 3.8), "E  READ")
		_add_world_interactable(room_id + "_classroom_desks", "Classroom desks", "A few simple desks are arranged for a small local class. Books and pencils are set out for the next lesson.", "The classroom is prepared for the next lesson.", Vector3(x - 3.5, y, z - 1.8), "E  INSPECT")
	else:
		_add_room_box(Vector3(x, y + 0.7, z + 1.8), Vector3(8.5, 1.4, 1.0), Color(0.28, 0.20, 0.14))
		_add_room_box(Vector3(x - 4.2, y + 0.5, z - 1.4), Vector3(1.5, 1.0, 1.5), Color(0.35, 0.29, 0.20))
		_add_room_box(Vector3(x + 4.2, y + 0.5, z - 1.4), Vector3(1.5, 1.0, 1.5), Color(0.35, 0.29, 0.20))
		_add_world_interactable(room_id + "_meeting_register", "Community hall meeting register", "The register lists neighborhood meetings, craft sessions, reading afternoons, and the next public gathering.", "The hall register has the latest meeting dates and room schedule.", Vector3(x, y, z + 3.8), "E  READ")
		_add_world_interactable(room_id + "_meeting_table", "Community hall meeting table", "The large table is arranged for a residents meeting. Chairs are stacked neatly along the side wall.", "The meeting table is ready for the next community gathering.", Vector3(x, y, z + 1.8), "E  INSPECT")
	var room_sign := Label3D.new()
	room_sign.text = room_name.to_upper()
	room_sign.position = Vector3(x, y + 3.3, z - 4.6)
	room_sign.font_size = 24
	room_sign.modulate = Color(0.95, 0.85, 0.68)
	room_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(room_sign)
	var entrance := StaticBody3D.new()
	entrance.set_script(INTERIOR_PORTAL_SCRIPT)
	entrance.portal_name = room_name.to_lower()
	entrance.target_id = "enter_" + room_id
	entrance.destination_position = Vector3(x, y + 1.2, z + 1.8)
	entrance.destination_rotation_y = PI
	entrance.position = Vector3(exterior.x, 0, exterior.z - 6.2)
	add_child(entrance)
	entrance.setup(player_ref)
	entrance.interacted.connect(_on_world_interaction)
	var exit_portal := StaticBody3D.new()
	exit_portal.set_script(INTERIOR_PORTAL_SCRIPT)
	exit_portal.portal_name = "the Westfield public path"
	exit_portal.target_id = "exit_" + room_id
	exit_portal.destination_position = Vector3(exterior.x, 1.2, exterior.z - 9.0)
	exit_portal.destination_rotation_y = 0.0
	exit_portal.position = Vector3(x, y, z - 4.2)
	add_child(exit_portal)
	exit_portal.setup(player_ref)
	exit_portal.interacted.connect(_on_world_interaction)

func _build_northline_rural_link() -> void:
	# A single lightweight shuttle links Bell Street, Northline Hamlet, and Westfield.
	# The route follows the existing town avenue, hamlet spur, mountain bends,
	# Westfield access road, and Westfield Lane.
	_add_flat_surface(Vector3(-97.0, 0.055, 55.0), Vector2(2.2, 26.0), Color(0.42, 0.40, 0.35))
	_add_flat_surface(Vector3(-93.5, 0.06, 68.0), Vector2(7.0, 2.2), Color(0.42, 0.40, 0.35))
	_add_room_box(Vector3(-97.0, 0.9, 43.0), Vector3(0.14, 1.8, 0.14), Color(0.26, 0.20, 0.14))
	_add_room_box(Vector3(-97.0, 1.65, 43.0), Vector3(2.2, 0.9, 0.14), Color(0.34, 0.28, 0.18))
	_add_country_route_marker(Vector3(-95.5, 0, 66.5), "NORTHLINE HAMLET  |  WESTFIELD")

	_add_bus_stop("BELL STREET WEST", Vector3(-70, 0, -7.5), "rural_link_bell_street_stop", "Bell Street West bus stop", "The Northline Rural Link connects the west end of Bell Street with Northline Hamlet and Westfield. The route follows the lower mountain road before turning onto Westfield Lane.", "The Rural Link continues between Bell Street, the hamlet, and Westfield. Check the posted route board for stop information.")
	_add_bus_stop("NORTHLINE HAMLET", Vector3(-98, 0, 43), "rural_link_hamlet_stop", "Northline Hamlet bus stop", "This stop serves the Northline General Store, the old village well, and the surrounding countryside homes. The Rural Link continues to Westfield and Bell Street.", "The hamlet stop remains part of the regular Northline Rural Link.")
	_add_bus_stop("LOWER MOUNTAIN JUNCTION", Vector3(-111, 0, -12), "rural_link_mountain_stop", "Lower mountain junction bus stop", "The lower mountain junction is the transfer point between the hamlet road and Westfield access road. Follow the marked route toward Ridgeview or Westfield Lane.", "The lower junction connects the Northline hamlet approach, Ridgeview mountain road, and Westfield.")
	_add_bus_stop("WESTFIELD NORTH", Vector3(-49, 0, -30), "rural_link_westfield_north", "Westfield North bus stop", "Westfield North serves Ashcroft Farm and the upper part of the residential lane. The community footpath leads east to the rural post point and public green.", "Westfield North remains the closest stop to the upper homesteads.")
	_add_bus_stop("WESTFIELD CENTRAL", Vector3(-49, 0, -53), "rural_link_westfield_central", "Westfield Central bus stop", "Westfield Central serves Meadowgate House and the pedestrian route to Westfield School and Community Hall.", "Westfield Central connects the residential lane with the school and community hall.")
	_add_bus_stop("WESTFIELD SOUTH", Vector3(-49, 0, -76), "rural_link_westfield_south", "Westfield South bus stop", "Westfield South serves Brookside Farm and the signed footpath toward Ellis Cottage and Finch Cottage.", "Westfield South remains the closest stop to the southern cottages.")

	var rural_bus = TOWN_BUS_SCRIPT.new()
	rural_bus.set("route_display_name", "NORTHLINE RURAL LINK")
	rural_bus.set("travel_speed", 6.0)
	rural_bus.set("stop_duration", 5.0)
	rural_bus.set("route_points", PackedVector3Array([
		Vector3(-40, 0, 1),
		Vector3(-70, 0, 1),
		Vector3(-90, 0, 1),
		Vector3(-88, 0, 20),
		Vector3(-90, 0, 35),
		Vector3(-90, 0, 43),
		Vector3(-90, 0, 68),
		Vector3(-90, 0, 96),
		Vector3(-90, 0, 116),
		Vector3(-60, 0, 116),
		Vector3(-30, 0, 116),
		Vector3(-30, 0, 96),
		Vector3(-30, 0, 116),
		Vector3(-60, 0, 116),
		Vector3(-90, 0, 116),
		Vector3(-90, 0, 96),
		Vector3(-90, 0, 68),
		Vector3(-90, 0, 43),
		Vector3(-90, 0, 35),
		Vector3(-88, 0, 20),
		Vector3(-95, 0, 4),
		Vector3(-103, 0, -12),
		Vector3(-86, 0, -12),
		Vector3(-72, 0, -12),
		Vector3(-43, 0, -12),
		Vector3(-43, 0, -30),
		Vector3(-43, 0, -53),
		Vector3(-43, 0, -76),
		Vector3(-43, 0, -83),
		Vector3(-43, 0, -76),
		Vector3(-43, 0, -53),
		Vector3(-43, 0, -30),
		Vector3(-43, 0, -12),
		Vector3(-72, 0, -12),
		Vector3(-86, 0, -12),
		Vector3(-103, 0, -12),
		Vector3(-95, 0, 4),
		Vector3(-88, 0, 20),
		Vector3(-90, 0, 1),
		Vector3(-70, 0, 1)
	]))
	rural_bus.set("stop_names", {
		1: "Bell Street West",
		5: "Northline Hamlet",
		9: "Northline Town Square",
		21: "Lower Mountain Junction",
		25: "Westfield North",
		26: "Westfield Central",
		27: "Westfield South",
		29: "Westfield South",
		30: "Westfield Central",
		31: "Westfield North",
		35: "Lower Mountain Junction"
	})
	rural_bus.route_status_changed.connect(_on_transit_status_changed)
	add_child(rural_bus)
	_add_world_interactable("northline_rural_link_board", "Northline Rural Link route map", "The Northline Rural Link serves Bell Street West, Northline Hamlet, Lower Mountain Junction, Westfield North, Westfield Central, and Westfield South. It provides a continuous public transport connection between the town and the countryside settlements.", "The Rural Link remains in service. The six marked stops connect Bell Street with the hamlet and Westfield's three residential sections.", Vector3(-70, 0, -5.5), "E  READ ROUTE")


func _build_bell_street_finish() -> void:
	# Pedestrian-scale curb line and crossing geometry for the original avenue.
	for z in [-5.15, 7.15]:
		_add_flat_surface(Vector3(0, 0.075, z), Vector2(100, 0.22), Color(0.48, 0.46, 0.40))
	for x in range(-42, 43, 12):
		_add_flat_surface(Vector3(float(x), 0.045, -8.8), Vector2(0.12, 2.4), Color(0.62, 0.59, 0.51))
		_add_flat_surface(Vector3(float(x), 0.045, 10.8), Vector2(0.12, 2.4), Color(0.62, 0.59, 0.51))
	# A compact zebra crossing ties the diner-side walk to the north sidewalk.
	for stripe in range(7):
		_add_flat_surface(Vector3(-3.0 + float(stripe) * 1.0, 0.07, 1.0), Vector2(0.48, 6.0), Color(0.78, 0.76, 0.68))
	# Period street furniture: cast-iron hydrants, enamel street signs and waste bins.
	for at in [Vector3(-39, 0, 8.2), Vector3(39, 0, -6.8)]:
		_add_street_hydrant(at)
	_add_period_street_sign(Vector3(-47.0, 0, -7.0), "BELL ST.")
	_add_period_street_sign(Vector3(47.0, 0, 10.0), "NORTHLINE AVE.")
	_add_period_bin(Vector3(-29.0, 0, 9.2))
	_add_period_bin(Vector3(29.0, 0, -8.8))
	# Shopfront canopies gain striped valances and brass fascia rails.
	for shop_x in [-18.0, 0.0, 18.0]:
		for stripe in range(7):
			var panel := MeshInstance3D.new()
			var panel_mesh := BoxMesh.new()
			panel_mesh.size = Vector3(1.48, 0.16, 0.72)
			panel.mesh = panel_mesh
			panel.position = Vector3(shop_x - 4.45 + float(stripe) * 1.48, 3.0, 42.55)
			var stripe_mat := _facade_material(Color(0.72, 0.66, 0.53) if stripe % 2 == 0 else Color(0.35, 0.25, 0.19))
			panel.material_override = stripe_mat
			add_child(panel)
		_add_flat_surface(Vector3(shop_x, 0.06, 43.1), Vector2(11.5, 1.6), Color(0.34, 0.31, 0.27))
	# Small planting beds soften the hard edges without adding expensive simulation.
	for at in [Vector3(-35,0,11.8), Vector3(35,0,11.8)]:
		_add_period_planter(at)

func _add_street_hydrant(at: Vector3) -> void:
	var red := _facade_material(Color(0.48, 0.12, 0.075))
	var base := MeshInstance3D.new()
	var base_mesh := CylinderMesh.new()
	base_mesh.top_radius = 0.16
	base_mesh.bottom_radius = 0.19
	base_mesh.height = 0.62
	base.mesh = base_mesh
	base.position = at + Vector3(0,0.31,0)
	base.material_override = red
	add_child(base)
	var cap := MeshInstance3D.new()
	var cap_mesh := SphereMesh.new()
	cap_mesh.radius = 0.18
	cap_mesh.height = 0.22
	cap.mesh = cap_mesh
	cap.position = at + Vector3(0,0.64,0)
	cap.material_override = red
	add_child(cap)

func _add_period_bin(at: Vector3) -> void:
	var bin := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.28
	mesh.bottom_radius = 0.34
	mesh.height = 0.82
	bin.mesh = mesh
	bin.position = at + Vector3(0,0.41,0)
	bin.material_override = _facade_material(Color(0.16,0.19,0.18))
	add_child(bin)
	var lid := MeshInstance3D.new()
	var lid_mesh := CylinderMesh.new()
	lid_mesh.top_radius = 0.30
	lid_mesh.bottom_radius = 0.30
	lid_mesh.height = 0.07
	lid.mesh = lid_mesh
	lid.position = at + Vector3(0,0.84,0)
	lid.material_override = _facade_material(Color(0.28,0.30,0.28))
	add_child(lid)

func _add_period_planter(at: Vector3) -> void:
	_add_flat_surface(at + Vector3(0,0.16,0), Vector2(2.2,1.0), Color(0.28,0.22,0.17))
	for i in range(3):
		var shrub := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radius = 0.42
		mesh.height = 0.65
		shrub.mesh = mesh
		shrub.position = at + Vector3(-0.62 + float(i) * 0.62,0.62,0)
		shrub.material_override = _facade_material(Color(0.17,0.25,0.17))
		add_child(shrub)


func _process(delta: float) -> void:
	if game_paused:
		return
	if navigation_manager != null and player != null:
		navigation_manager.update_player_position(player.global_position, delta)
	if map_open:
		map_refresh_timer -= delta
		if map_refresh_timer <= 0.0:
			map_refresh_timer = 0.25
			map_view.call("set_map_data", navigation_manager.get_locations(), player.global_position, String(navigation_manager.get("waypoint_id")))
	autosave_elapsed += delta
	if autosave_elapsed >= AUTOSAVE_INTERVAL:
		autosave_elapsed = 0.0
		_save_checkpoint(false)
	clock_accumulator += delta
	if clock_accumulator >= 1.0:
		clock_accumulator = 0.0
		world_minutes = fposmod(world_minutes + 0.5, 1440.0)
		if day_night_controller != null:
			day_night_controller.set_time_minutes(world_minutes)
		var total_minutes := int(world_minutes)
		var hour24 := int(total_minutes / 60)
		var minute := total_minutes % 60
		var suffix := "AM" if hour24 < 12 else "PM"
		var hour12 := hour24 % 12
		if hour12 == 0:
			hour12 = 12
		world_clock_label.text = "%02d:%02d %s  |  BELL STREET" % [hour12, minute, suffix]
		if player != null and location_label != null:
			var p := player.global_position
			location_label.text = "%s  |  X %d  Z %d" % [String(navigation_manager.get("current_location")), roundi(p.x), roundi(p.z)]

func _on_interaction_prompt_changed(message: String) -> void:
	if interaction_prompt_label != null:
		interaction_prompt_label.text = message
		interaction_prompt_label.visible = not message.is_empty()

func _on_stamina_changed(value: float) -> void:
	if stamina_label != null:
		stamina_label.text = "STAMINA  %d%%" % roundi(value)

func _on_vehicle_status_changed(message: String) -> void:
	if vehicle_status_label != null:
		vehicle_status_label.text = message

func _build_pause_menu() -> void:
	pause_panel = PanelContainer.new()
	pause_panel.set_anchors_preset(Control.PRESET_CENTER)
	pause_panel.position = Vector2(-190, -150)
	pause_panel.size = Vector2(380, 300)
	pause_panel.visible = false
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 14)
	pause_panel.add_child(stack)
	var heading := Label.new()
	heading.text = "PAUSED"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	stack.add_child(heading)
	var resume_button := Button.new()
	resume_button.text = "RESUME  |  ESC"
	resume_button.pressed.connect(_toggle_pause)
	stack.add_child(resume_button)
	var save_button := Button.new()
	save_button.text = "SAVE GAME  |  F5"
	save_button.pressed.connect(_save_from_pause)
	stack.add_child(save_button)
	var load_button := Button.new()
	load_button.text = "LOAD GAME  |  F9"
	load_button.pressed.connect(_load_from_pause)
	stack.add_child(load_button)
	var quit_button := Button.new()
	quit_button.text = "QUIT TO DESKTOP"
	quit_button.pressed.connect(_quit_game)
	stack.add_child(quit_button)
	pause_panel.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	hud_layer.add_child(pause_panel)

func _toggle_pause() -> void:
	game_paused = not game_paused
	get_tree().paused = game_paused
	pause_panel.visible = game_paused
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if game_paused else Input.MOUSE_MODE_CAPTURED

func _save_from_pause() -> void:
	save_manager.save_game(player, mission_manager, shop_manager, errand_manager, social_manager, freight_manager, retail_logistics_manager, navigation_manager, chapter_manager, community_profile_manager, story_consequence_manager)

func _load_from_pause() -> void:
	save_manager.load_game(player, mission_manager, shop_manager, errand_manager, social_manager, freight_manager, retail_logistics_manager, navigation_manager, chapter_manager, community_profile_manager, story_consequence_manager)
	_refresh_story_world_state()
	_refresh_journal()

func _build_navigation_ui() -> void:
	map_panel = PanelContainer.new()
	map_panel.position = Vector2(190, 65)
	map_panel.size = Vector2(900, 570)
	map_panel.visible = false
	map_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 8)
	map_panel.add_child(outer)
	var heading := Label.new()
	heading.text = "EMPIRE BAY  |  REGIONAL MAP"
	heading.add_theme_font_size_override("font_size", 24)
	outer.add_child(heading)
	var subtitle := Label.new()
	subtitle.text = "360 × 360 world units  |  Select a destination to set a waypoint"
	subtitle.add_theme_font_size_override("font_size", 12)
	outer.add_child(subtitle)
	var content := HBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	outer.add_child(content)
	map_view = WORLD_MAP_SCRIPT.new()
	map_view.custom_minimum_size = Vector2(430, 430)
	map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(map_view)
	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(420, 0)
	content.add_child(side)
	map_location_label = Label.new()
	map_location_label.text = "CURRENT AREA  |  Bell Street"
	map_location_label.add_theme_font_size_override("font_size", 15)
	side.add_child(map_location_label)
	map_destination_label = Label.new()
	map_destination_label.text = "No destination selected. Choose a location."
	map_destination_label.custom_minimum_size = Vector2(400, 72)
	map_destination_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side.add_child(map_destination_label)
	var destination_heading := Label.new()
	destination_heading.text = "KNOWN DESTINATIONS"
	destination_heading.add_theme_font_size_override("font_size", 14)
	side.add_child(destination_heading)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(410, 260)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(scroll)
	var destinations := VBoxContainer.new()
	destinations.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(destinations)
	for place in navigation_manager.get_locations():
		var destination_button := Button.new()
		var point: Vector3 = place["position"]
		destination_button.text = "%s   (%d, %d)" % [String(place["name"]), roundi(point.x), roundi(point.z)]
		destination_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		destination_button.pressed.connect(_on_map_destination_selected.bind(String(place["id"])))
		destinations.add_child(destination_button)
	var footer := HBoxContainer.new()
	outer.add_child(footer)
	var clear_button := Button.new()
	clear_button.text = "CLEAR WAYPOINT"
	clear_button.pressed.connect(navigation_manager.clear_waypoint)
	footer.add_child(clear_button)
	var close_button := Button.new()
	close_button.text = "CLOSE  |  M / ESC"
	close_button.pressed.connect(_toggle_world_map)
	footer.add_child(close_button)
	hud_layer.add_child(map_panel)
	map_view.call("set_map_data", navigation_manager.get_locations(), player.global_position if player != null else Vector3.ZERO, "")

func _on_map_destination_selected(id: String) -> void:
	navigation_manager.set_waypoint(id)
	map_view.call("set_map_data", navigation_manager.get_locations(), player.global_position, id)

func _toggle_world_map() -> void:
	map_open = not map_open
	map_panel.visible = map_open
	if map_open:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		var is_driving := active_vehicle != null and bool(active_vehicle.get("driving"))
		if is_driving:
			active_vehicle.set_physics_process(false)
			active_vehicle.set_process_unhandled_input(false)
		elif player != null:
			player.set_physics_process(false)
			player.set_process(false)
			player.set_process_unhandled_input(false)
		map_location_label.text = "CURRENT AREA  |  " + String(navigation_manager.get("current_location"))
		map_destination_label.text = navigation_manager.get_waypoint_summary(player.global_position)
		map_view.set_map_data(navigation_manager.get_locations(), player.global_position, String(navigation_manager.get("waypoint_id")))
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		var is_driving := active_vehicle != null and bool(active_vehicle.get("driving"))
		if is_driving:
			active_vehicle.set_physics_process(true)
			active_vehicle.set_process_unhandled_input(true)
		elif player != null:
			player.set_physics_process(true)
			player.set_process(true)
			player.set_process_unhandled_input(true)

func _on_location_changed(location_name: String) -> void:
	if map_location_label != null:
		map_location_label.text = "CURRENT AREA  |  " + location_name
	if location_label != null and player != null:
		location_label.text = "%s  |  X %d  Z %d" % [location_name, roundi(player.global_position.x), roundi(player.global_position.z)]

func _on_navigation_changed(summary: String) -> void:
	if navigation_status_label != null:
		navigation_status_label.text = "ROUTE  |  " + summary.replace("\n", "  ")
	if map_destination_label != null and player != null:
		map_destination_label.text = summary

func _on_waypoint_changed(destination_name: String) -> void:
	if waypoint_marker != null:
		waypoint_marker.queue_free()
		waypoint_marker = null
	if navigation_manager == null or String(navigation_manager.get("waypoint_id")).is_empty():
		return
	waypoint_marker = Node3D.new()
	waypoint_marker.name = "ActiveWaypointBeacon"
	waypoint_marker.position = navigation_manager.get_waypoint_position() + Vector3(0, 1.2, 0)
	var beacon := MeshInstance3D.new()
	var beacon_mesh := CylinderMesh.new()
	beacon_mesh.top_radius = 0.12
	beacon_mesh.bottom_radius = 0.38
	beacon_mesh.height = 1.6
	beacon.mesh = beacon_mesh
	var beacon_material := StandardMaterial3D.new()
	beacon_material.albedo_color = Color(0.95, 0.58, 0.20)
	beacon_material.emission_enabled = true
	beacon_material.emission = Color(0.95, 0.36, 0.08)
	beacon_material.emission_energy_multiplier = 1.3
	beacon.material_override = beacon_material
	waypoint_marker.add_child(beacon)
	var beacon_label := Label3D.new()
	beacon_label.text = destination_name
	beacon_label.position.y = 1.2
	beacon_label.font_size = 24
	beacon_label.modulate = Color(1.0, 0.86, 0.63)
	waypoint_marker.add_child(beacon_label)
	add_child(waypoint_marker)

func _build_bell_street_archive_story() -> void:
	_add_npc(
		"Ida Mercer",
		"ida_mercer",
		"I'm assembling a small public history of Bell Street. The old edition of the neighborhood paper is missing, and the archive references don't agree. Would you help me verify the records?",
		Vector3(57, 0, -17)
	)
	_add_world_interactable(
		"bell_archive_press",
		"Old printing press display",
		"The small press once produced notices and a weekly neighborhood sheet. Its brass plate lists the printer and the edition dates.",
		"The press display records the early neighborhood editions.",
		Vector3(54, 0, -28),
		"Inspect press"
	)
	_add_world_interactable(
		"bell_archive_photo_case",
		"Archive photograph case",
		"The photograph case contains a dated street photograph. Its caption connects the old market frontage with the first public reading room.",
		"The archive photograph links the market and reading room.",
		Vector3(62, 0, -28),
		"Examine archive"
	)
	_add_world_interactable(
		"bell_archive_editor_board",
		"Archive editor's board",
		"Ida's notes compare the market's early trading days with the civic office opening. The dates now form a consistent timeline.",
		"The editor's board holds the verified town-history timeline.",
		Vector3(57, 0, -35),
		"Read editor notes"
	)

func _on_chapter_changed(title: String, objective: String) -> void:
	if chapter_status_label != null:
		chapter_status_label.text = "STORY  |  " + title + "  |  " + objective.replace("\n", "  ")

func _add_bell_street_architectural_detail(body: Node3D, dimensions: Vector3, front_z: float, stone: Material, glass: Material, wood: Material) -> void:
	# M062: layered masonry, upper-floor window framing and a restrained Art Deco roof profile.
	var brass := _facade_material(Color(0.57, 0.43, 0.23))
	var dark_metal := _facade_material(Color(0.12, 0.14, 0.15))
	var wall_width := dimensions.x
	var wall_height := dimensions.y
	# Ground-floor shop/civic fascia and a second limestone stringcourse.
	_add_facade_box(body, Vector3(wall_width + 0.18, 0.20, 0.22), Vector3(0, -wall_height * 0.5 + 2.42, front_z - 0.10), stone)
	_add_facade_box(body, Vector3(wall_width + 0.28, 0.10, 0.24), Vector3(0, -wall_height * 0.5 + 2.55, front_z - 0.15), brass)
	# Each upper window receives a clear stone surround, central mullion and shallow sill brackets.
	var columns := clampi(int(floor(wall_width / 2.0)), 2, 5)
	var floors := clampi(int(floor((wall_height - 1.0) / 2.65)), 1, 4)
	var spacing := wall_width / float(columns + 1)
	for floor_index in range(floors):
		var window_y := -wall_height * 0.5 + 2.55 + float(floor_index) * 2.65
		if window_y > wall_height * 0.5 - 0.65:
			continue
		for column in range(columns):
			var window_x := -wall_width * 0.5 + spacing * float(column + 1)
			if floor_index == 0 and absf(window_x) < 0.9:
				continue
			_add_facade_box(body, Vector3(0.055, 1.12, 0.075), Vector3(window_x, window_y, front_z - 0.155), brass)
			_add_facade_box(body, Vector3(0.84, 0.07, 0.17), Vector3(window_x, window_y - 0.80, front_z - 0.17), stone)
			_add_facade_box(body, Vector3(0.12, 0.16, 0.20), Vector3(window_x - 0.34, window_y - 0.88, front_z - 0.18), stone)
			_add_facade_box(body, Vector3(0.12, 0.16, 0.20), Vector3(window_x + 0.34, window_y - 0.88, front_z - 0.18), stone)
	# Paired entrance pilasters and transom make the ground floor read as a real frontage.
	for side in [-1.0, 1.0]:
		_add_facade_box(body, Vector3(0.16, 2.28, 0.22), Vector3(side * 0.72, -wall_height * 0.5 + 1.18, front_z - 0.19), stone)
	_add_facade_box(body, Vector3(1.20, 0.16, 0.18), Vector3(0, -wall_height * 0.5 + 2.28, front_z - 0.20), brass)
	_add_facade_box(body, Vector3(1.02, 0.24, 0.07), Vector3(0, -wall_height * 0.5 + 2.02, front_z - 0.22), glass)
	# Roofline gets a stepped crown, coping strip and a few small service vents.
	_add_facade_box(body, Vector3(wall_width + 0.52, 0.12, 0.42), Vector3(0, wall_height * 0.5 + 0.24, 0), brass)
	_add_facade_box(body, Vector3(wall_width + 0.30, 0.18, 0.30), Vector3(0, wall_height * 0.5 + 0.38, 0), stone)
	for vent_x in [-wall_width * 0.28, wall_width * 0.28]:
		_add_facade_box(body, Vector3(0.42, 0.22, 0.36), Vector3(vent_x, wall_height * 0.5 + 0.30, dimensions.z * 0.18), dark_metal)



func _build_bell_square_reading_room_frontage_pass() -> void:
	# M091: give the reading room a legible civic entrance and a finished approach.
	# Geometry is decorative, non-colliding, and kept clear of the portal trigger.
	var stone := Color(0.62, 0.56, 0.46)
	var pale_stone := Color(0.76, 0.69, 0.56)
	var dark_wood := Color(0.16, 0.12, 0.09)
	var glass := Color(0.10, 0.18, 0.20)
	var brass := Color(0.62, 0.47, 0.25)
	var iron := Color(0.12, 0.14, 0.15)
	var front_z := -45.28
	# 1. Paired limestone entrance piers establish a clear central doorway.
	for side in [-1.0, 1.0]:
		_add_streetscape_box(Vector3(50.0 + side * 1.28, 1.72, front_z), Vector3(0.28, 3.44, 0.34), stone)
		_add_streetscape_box(Vector3(50.0 + side * 1.28, 3.28, front_z - 0.035), Vector3(0.42, 0.16, 0.42), pale_stone)
	# 2. A broad lintel and 3. stepped crown visually tie the piers together.
	_add_streetscape_box(Vector3(50.0, 3.43, front_z), Vector3(2.92, 0.30, 0.42), pale_stone)
	_add_streetscape_box(Vector3(50.0, 3.62, front_z + 0.015), Vector3(2.58, 0.075, 0.34), brass)
	# 4. Paired oak door leaves give the existing portal a visible physical entrance.
	for side in [-1.0, 1.0]:
		var door_x: float = 50.0 + side * 0.48
		_add_streetscape_box(Vector3(door_x, 1.36, front_z - 0.10), Vector3(0.91, 2.66, 0.10), dark_wood)
		# 5. Recessed upper glazing and 6. moulded lower door panels.
		_add_streetscape_box(Vector3(door_x, 1.93, front_z - 0.165), Vector3(0.67, 0.92, 0.035), glass)
		_add_streetscape_box(Vector3(door_x, 0.78, front_z - 0.17), Vector3(0.67, 0.66, 0.045), stone)
		_add_streetscape_box(Vector3(door_x, 0.78, front_z - 0.205), Vector3(0.53, 0.52, 0.025), dark_wood)
		# 7. Brass pull plates and handles distinguish the two leaves.
		_add_streetscape_box(Vector3(door_x - side * 0.30, 1.28, front_z - 0.22), Vector3(0.075, 0.36, 0.035), brass)
		_add_streetscape_box(Vector3(door_x - side * 0.30, 1.28, front_z - 0.255), Vector3(0.055, 0.16, 0.035), iron)
	# 8. A continuous dressed threshold and two shallow approach steps connect the door to the square.
	_add_streetscape_box(Vector3(50.0, 0.13, -45.92), Vector3(3.65, 0.20, 1.10), pale_stone)
	_add_streetscape_box(Vector3(50.0, 0.075, -46.55), Vector3(4.15, 0.10, 0.48), stone)
	# 9. Matching wall lanterns and enamel civic plaque finish the entrance composition.
	for side in [-1.0, 1.0]:
		_add_streetscape_box(Vector3(50.0 + side * 2.05, 3.02, front_z - 0.20), Vector3(0.22, 0.48, 0.16), iron)
		_add_streetscape_box(Vector3(50.0 + side * 2.05, 3.03, front_z - 0.30), Vector3(0.12, 0.25, 0.05), brass)
	_add_streetscape_box(Vector3(53.45, 2.15, front_z - 0.16), Vector3(0.72, 0.42, 0.08), iron)
	_add_streetscape_box(Vector3(53.45, 2.15, front_z - 0.215), Vector3(0.60, 0.29, 0.035), brass)
	# 10. Fine stone joints and a low brass door sill complete the public approach.
	for joint_x in [48.8, 49.6, 50.4, 51.2]:
		_add_streetscape_box(Vector3(joint_x, 0.245, -45.92), Vector3(0.025, 0.012, 0.88), stone)
	_add_streetscape_box(Vector3(50.0, 0.255, -45.36), Vector3(1.92, 0.035, 0.12), brass)


func _build_bell_square_reading_room_ground_floor_finish_pass() -> void:
	# M092: unify the reading-room ground floor with its entrance and square paving.
	# The original window glass and portal remain in place; all additions are non-colliding.
	var limestone := Color(0.70, 0.64, 0.52)
	var pale_limestone := Color(0.79, 0.72, 0.59)
	var shadow_stone := Color(0.39, 0.36, 0.30)
	var brass := Color(0.58, 0.43, 0.23)
	var iron := Color(0.13, 0.15, 0.15)
	var facade_z := -45.245
	# 1. Continuous dressed-stone plinth anchors the entire public frontage.
	_add_streetscape_box(Vector3(50.0, 0.34, facade_z), Vector3(17.5, 0.48, 0.22), limestone)
	# 2. Projecting cap course gives the plinth a clean shadow line.
	_add_streetscape_box(Vector3(50.0, 0.61, facade_z - 0.035), Vector3(17.8, 0.09, 0.28), pale_limestone)
	# 3. A continuous upper stringcourse separates the ground floor from upper masonry.
	_add_streetscape_box(Vector3(50.0, 3.22, facade_z), Vector3(17.7, 0.18, 0.24), pale_limestone)
	# 4. Paired end pilasters visually terminate the long front elevation.
	for side in [-1.0, 1.0]:
		_add_streetscape_box(Vector3(50.0 + side * 8.45, 1.78, facade_z), Vector3(0.30, 2.45, 0.30), limestone)
		_add_streetscape_box(Vector3(50.0 + side * 8.45, 2.98, facade_z - 0.04), Vector3(0.48, 0.12, 0.38), pale_limestone)
	# 5. Deep stone jambs and 6. lintels frame both original display windows.
	for side in [-1.0, 1.0]:
		var window_x: float = 50.0 + side * 5.1
		for jamb_side in [-1.0, 1.0]:
			_add_streetscape_box(Vector3(window_x + jamb_side * 2.02, 1.82, facade_z - 0.075), Vector3(0.16, 2.62, 0.20), limestone)
		_add_streetscape_box(Vector3(window_x, 3.13, facade_z - 0.08), Vector3(4.18, 0.18, 0.24), pale_limestone)
		# 7. Projecting sill and 8. a shallow apron panel complete each window base.
		_add_streetscape_box(Vector3(window_x, 0.48, facade_z - 0.12), Vector3(4.22, 0.16, 0.34), pale_limestone)
		for bracket_x in [-1.22, 1.22]:
			_add_streetscape_box(Vector3(window_x + bracket_x, 0.40, facade_z - 0.22), Vector3(0.24, 0.09, 0.20), shadow_stone)
		# 9. Brass transom and vertical glazing bars add a restrained period rhythm.
		_add_streetscape_box(Vector3(window_x, 2.18, facade_z - 0.155), Vector3(3.62, 0.055, 0.035), brass)
		for mullion_x in [-0.92, 0.0, 0.92]:
			_add_streetscape_box(Vector3(window_x + mullion_x, 1.80, facade_z - 0.16), Vector3(0.045, 2.10, 0.035), iron)
	# 10. Small brass nameplate at the west end ties the frontage to the civic identity.
	_add_streetscape_box(Vector3(41.75, 2.12, facade_z - 0.17), Vector3(0.92, 0.34, 0.07), iron)
	_add_streetscape_box(Vector3(41.75, 2.12, facade_z - 0.22), Vector3(0.78, 0.22, 0.035), brass)

func _build_bell_square_reading_room_upper_facade_pass() -> void:
	# M093: complete the reading room's upper civic elevation and roof silhouette.
	# Static visual-only pieces; no new collision, lights, scripts or physics.
	var limestone := Color(0.70, 0.64, 0.53)
	var pale_stone := Color(0.81, 0.74, 0.61)
	var shadow_stone := Color(0.39, 0.36, 0.30)
	var brass := Color(0.59, 0.44, 0.24)
	var iron := Color(0.12, 0.15, 0.16)
	var glass := Color(0.075, 0.13, 0.15)
	var front_z := -45.31
	# 1. Upper-floor belt course continues the horizontal datum of M092.
	_add_streetscape_box(Vector3(50.0, 4.12, front_z), Vector3(17.65, 0.16, 0.26), pale_stone)
	# 2. Three upper sash bays establish a balanced civic facade rhythm.
	for window_x in [44.65, 50.0, 55.35]:
		_add_streetscape_box(Vector3(window_x, 6.20, front_z - 0.025), Vector3(2.92, 2.92, 0.25), limestone)
		# 3. Recessed dark glazing sits behind each dressed-stone reveal.
		_add_streetscape_box(Vector3(window_x, 6.20, front_z - 0.17), Vector3(2.48, 2.43, 0.055), glass)
		# 4. Projecting lintel and 5. sill give each bay a legible stone profile.
		_add_streetscape_box(Vector3(window_x, 7.70, front_z - 0.20), Vector3(3.18, 0.18, 0.34), pale_stone)
		_add_streetscape_box(Vector3(window_x, 4.70, front_z - 0.20), Vector3(3.18, 0.18, 0.34), pale_stone)
		# 6. Brass transom rails and dark iron mullions divide the tall sash.
		_add_streetscape_box(Vector3(window_x, 6.55, front_z - 0.215), Vector3(2.38, 0.055, 0.035), brass)
		for mullion_offset in [-0.78, 0.0, 0.78]:
			_add_streetscape_box(Vector3(window_x + mullion_offset, 6.18, front_z - 0.22), Vector3(0.045, 2.32, 0.035), iron)
	# 7. Paired upper pilasters visually carry the facade into the cornice.
	for pilaster_x in [41.85, 58.15]:
		_add_streetscape_box(Vector3(pilaster_x, 6.25, front_z - 0.07), Vector3(0.30, 4.05, 0.30), limestone)
		_add_streetscape_box(Vector3(pilaster_x, 8.23, front_z - 0.13), Vector3(0.48, 0.14, 0.38), pale_stone)
		_add_streetscape_box(Vector3(pilaster_x, 4.28, front_z - 0.13), Vector3(0.48, 0.14, 0.38), pale_stone)
	# 8. Recessed masonry panels fill the solid bays without crowding the windows.
	for panel_x in [42.85, 47.25, 52.75, 57.15]:
		_add_streetscape_box(Vector3(panel_x, 6.20, front_z - 0.055), Vector3(0.62, 2.15, 0.07), shadow_stone)
		_add_streetscape_box(Vector3(panel_x, 6.20, front_z - 0.10), Vector3(0.48, 1.98, 0.045), limestone)
	# 9. A layered projecting cornice and small dentil rhythm define the roof edge.
	_add_streetscape_box(Vector3(50.0, 8.55, front_z - 0.10), Vector3(18.05, 0.22, 0.48), limestone)
	_add_streetscape_box(Vector3(50.0, 8.72, front_z - 0.16), Vector3(18.35, 0.12, 0.56), pale_stone)
	for dentil_x in range(42, 59, 2):
		_add_streetscape_box(Vector3(float(dentil_x), 8.39, front_z - 0.19), Vector3(0.34, 0.16, 0.22), shadow_stone)
	# 10. Raised central parapet panel, coping and restrained roof ventilators finish the silhouette.
	_add_streetscape_box(Vector3(50.0, 9.12, -39.0), Vector3(7.8, 0.42, 0.42), limestone)
	_add_streetscape_box(Vector3(50.0, 9.36, -39.0), Vector3(8.2, 0.10, 0.52), pale_stone)
	for vent_x in [45.0, 55.0]:
		_add_streetscape_box(Vector3(vent_x, 9.13, -38.8), Vector3(0.72, 0.46, 0.62), shadow_stone)
		_add_streetscape_box(Vector3(vent_x, 9.38, -38.8), Vector3(0.86, 0.08, 0.70), iron)

func _build_bell_square_reading_room_roof_continuity_pass() -> void:
	# M094: unify the front and east roof edges and finish the low civic roof.
	# Decorative static geometry only; no collision shapes or extra lights.
	var roof := Color(0.20, 0.22, 0.22)
	var lead_edge := Color(0.31, 0.32, 0.29)
	var limestone := Color(0.70, 0.64, 0.53)
	var pale_stone := Color(0.81, 0.74, 0.61)
	var iron := Color(0.12, 0.15, 0.16)
	var brass := Color(0.59, 0.44, 0.24)
	# 1. Low matte roof deck closes the building top without a high-poly roof mesh.
	_add_streetscape_box(Vector3(50.0, 9.035, -39.0), Vector3(17.55, 0.09, 11.55), roof)
	# 2. Raised front roof curb aligns behind the M093 cornice.
	_add_streetscape_box(Vector3(50.0, 9.13, -44.58), Vector3(17.25, 0.16, 0.22), lead_edge)
	# 3. East roof curb turns the corner and 4. receives a pale coping cap.
	_add_streetscape_box(Vector3(58.78, 9.13, -39.0), Vector3(0.22, 0.16, 10.95), lead_edge)
	_add_streetscape_box(Vector3(58.78, 9.24, -39.0), Vector3(0.34, 0.07, 11.05), pale_stone)
	# 5. Front cornice end block returns onto the east elevation.
	_add_streetscape_box(Vector3(59.02, 8.72, -45.20), Vector3(0.42, 0.24, 0.42), limestone)
	# 6. Matching east-side cornice fascia closes the visible seam.
	_add_streetscape_box(Vector3(59.18, 8.55, -39.0), Vector3(0.32, 0.20, 11.95), limestone)
	# 7. A restrained raised roof hatch with a stone upstand.
	_add_streetscape_box(Vector3(53.0, 9.17, -37.2), Vector3(1.35, 0.20, 1.10), limestone)
	_add_streetscape_box(Vector3(53.0, 9.30, -37.2), Vector3(1.10, 0.08, 0.86), iron)
	# 8. Four low louver slats make the existing roof ventilators read as working vents.
	for vent_x in [45.0, 55.0]:
		for slat_y in [9.12, 9.22]:
			_add_streetscape_box(Vector3(vent_x, slat_y, -38.42), Vector3(0.56, 0.035, 0.035), brass)
	# 9. Cast-iron rainwater hopper sits above the existing east downpipe.
	_add_streetscape_box(Vector3(59.38, 8.08, -33.35), Vector3(0.28, 0.42, 0.28), iron)
	_add_streetscape_box(Vector3(59.40, 7.82, -33.35), Vector3(0.16, 0.12, 0.16), brass)
	# 10. Stone drip shoe and wall strap complete the downpipe termination.
	_add_streetscape_box(Vector3(59.34, 0.25, -33.35), Vector3(0.34, 0.32, 0.30), limestone)
	_add_streetscape_box(Vector3(59.39, 1.08, -33.35), Vector3(0.18, 0.08, 0.16), brass)

func _build_bell_square_reading_room_material_readability_pass() -> void:
	# M095: improve material separation, glazing depth and stonework readability.
	# Every addition is a low-cost static mesh with no collision or extra lighting.
	var pale_stone := StandardMaterial3D.new()
	pale_stone.albedo_color = Color(0.82, 0.76, 0.64)
	pale_stone.roughness = 0.86
	var limestone := StandardMaterial3D.new()
	limestone.albedo_color = Color(0.66, 0.60, 0.49)
	limestone.roughness = 0.92
	var shadow_stone := StandardMaterial3D.new()
	shadow_stone.albedo_color = Color(0.25, 0.25, 0.23)
	shadow_stone.roughness = 0.98
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.12, 0.22, 0.25)
	glass.roughness = 0.22
	glass.metallic = 0.12
	var reflection := StandardMaterial3D.new()
	reflection.albedo_color = Color(0.36, 0.43, 0.42)
	reflection.roughness = 0.18
	reflection.metallic = 0.18
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.62, 0.47, 0.25)
	brass.metallic = 0.62
	brass.roughness = 0.38
	# 1. Dark recessed shadow lines deepen the three upper window reveals.
	for window_x in [44.65, 50.0, 55.35]:
		_add_reading_room_material_box(Vector3(window_x - 1.31, 6.20, -45.505), Vector3(0.055, 2.42, 0.035), shadow_stone)
		_add_reading_room_material_box(Vector3(window_x + 1.31, 6.20, -45.505), Vector3(0.055, 2.42, 0.035), shadow_stone)
		# 2. Separate inset glazing panels make each sash read as glass, not a flat dark plate.
		for pane_x in [-0.57, 0.57]:
			_add_reading_room_material_box(Vector3(window_x + pane_x, 6.20, -45.535), Vector3(1.05, 2.22, 0.025), glass)
		# 3. Narrow reflected highlights add controlled material contrast without real-time lights.
		_add_reading_room_material_box(Vector3(window_x - 0.82, 6.25, -45.56), Vector3(0.035, 1.88, 0.012), reflection)
		# 4. A projecting keystone centres the lintel above each upper sash.
		_add_reading_room_material_box(Vector3(window_x, 7.91, -45.54), Vector3(0.44, 0.22, 0.24), pale_stone)
	# 5. Small brass sill end-caps sharpen the upper window bases.
	for window_x in [44.65, 50.0, 55.35]:
		for side in [-1.0, 1.0]:
			_add_reading_room_material_box(Vector3(window_x + side * 1.43, 4.70, -45.55), Vector3(0.12, 0.09, 0.035), brass)
	# 6. Upper corner quoins establish a clear end to the long front elevation.
	for corner_x in [41.35, 58.65]:
		for course_y in [4.65, 5.55, 6.45, 7.35]:
			_add_reading_room_material_box(Vector3(corner_x, course_y, -45.49), Vector3(0.42, 0.18, 0.13), pale_stone)
	# 7. Ground-floor display glazing receives a darker inner reveal.
	for window_x in [44.9, 55.1]:
		_add_reading_room_material_box(Vector3(window_x, 1.82, -45.365), Vector3(3.62, 2.12, 0.025), glass)
		# 8. Two slim reflected panes preserve the display-window rhythm.
		for pane_x in [-1.18, 1.18]:
			_add_reading_room_material_box(Vector3(window_x + pane_x, 1.86, -45.39), Vector3(0.045, 1.78, 0.012), reflection)
	# 9. Brass end plates finish the ground-floor display sills.
	for window_x in [44.9, 55.1]:
		for side in [-1.0, 1.0]:
			_add_reading_room_material_box(Vector3(window_x + side * 1.95, 0.49, -45.56), Vector3(0.12, 0.07, 0.035), brass)
	# 10. A thin stone shadow course ties the upper pilasters into the cornice.
	_add_reading_room_material_box(Vector3(50.0, 8.31, -45.48), Vector3(17.35, 0.055, 0.12), shadow_stone)


func _add_reading_room_material_box(at: Vector3, dimensions: Vector3, material: Material) -> void:
	var detail := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	detail.mesh = mesh
	detail.position = at
	detail.material_override = material
	add_child(detail)



func _build_bell_square_reading_room_entrance_detail_pass() -> void:
	# M096: refine the existing civic entrance with layered joinery and threshold details.
	# All additions are static, low-poly and non-colliding; the portal remains untouched.
	var dark_wood := StandardMaterial3D.new()
	dark_wood.albedo_color = Color(0.12, 0.085, 0.055)
	dark_wood.roughness = 0.88
	var oak := StandardMaterial3D.new()
	oak.albedo_color = Color(0.29, 0.19, 0.11)
	oak.roughness = 0.82
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.67, 0.51, 0.27)
	brass.metallic = 0.58
	brass.roughness = 0.36
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.10, 0.12, 0.12)
	iron.roughness = 0.72
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.16, 0.25, 0.26)
	glass.roughness = 0.24
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.77, 0.70, 0.58)
	stone.roughness = 0.91
	# 1. Deep inner jamb strips create a shadowed reveal inside the existing entrance piers.
	for side in [-1.0, 1.0]:
		_add_reading_room_material_box(Vector3(50.0 + side * 0.91, 1.78, -45.475), Vector3(0.055, 2.76, 0.045), dark_wood)
	# 2. Raised oak mouldings articulate the lower panel on each door leaf.
	for side in [-1.0, 1.0]:
		var door_x: float = 50.0 + side * 0.48
		for edge_x in [-0.30, 0.30]:
			_add_reading_room_material_box(Vector3(door_x + edge_x, 0.78, -45.475), Vector3(0.045, 0.55, 0.045), oak)
		for edge_y in [0.51, 1.05]:
			_add_reading_room_material_box(Vector3(door_x, edge_y, -45.475), Vector3(0.64, 0.045, 0.045), oak)
	# 3. Recessed inner lower panels add a second layer to the existing moulded door panels.
	for side in [-1.0, 1.0]:
		var door_panel_x: float = 50.0 + side * 0.48
		_add_reading_room_material_box(Vector3(door_panel_x, 0.78, -45.452), Vector3(0.48, 0.39, 0.018), dark_wood)
	# 4. A narrow brass kick plate protects the bottom edge of both leaves visually.
	for side in [-1.0, 1.0]:
		_add_reading_room_material_box(Vector3(50.0 + side * 0.48, 0.34, -45.49), Vector3(0.76, 0.10, 0.025), brass)
	# 5. Upper door glazing receives a central cross rail and paired vertical muntins.
	_add_reading_room_material_box(Vector3(50.0, 2.02, -45.49), Vector3(1.72, 0.045, 0.035), brass)
	for muntin_x in [49.52, 50.48]:
		_add_reading_room_material_box(Vector3(muntin_x, 1.94, -45.49), Vector3(0.035, 0.82, 0.035), iron)
	# 6. Solid brass escutcheons and dark pull grips clarify the paired door hardware.
	for handle_x in [49.78, 50.22]:
		_add_reading_room_material_box(Vector3(handle_x, 1.28, -45.505), Vector3(0.09, 0.31, 0.035), brass)
		_add_reading_room_material_box(Vector3(handle_x, 1.29, -45.53), Vector3(0.035, 0.19, 0.025), iron)
	# 7. Three small hinge leaves on each outer stile give the oak leaves a finished edge.
	for side in [-1.0, 1.0]:
		for hinge_y in [0.62, 1.36, 2.10]:
			_add_reading_room_material_box(Vector3(50.0 + side * 0.88, hinge_y, -45.48), Vector3(0.07, 0.16, 0.025), iron)
	# 8. A framed glazed transom fills the space between the door heads and the main lintel.
	_add_reading_room_material_box(Vector3(50.0, 2.98, -45.43), Vector3(2.12, 0.34, 0.035), glass)
	_add_reading_room_material_box(Vector3(50.0, 2.79, -45.49), Vector3(2.28, 0.055, 0.045), stone)
	_add_reading_room_material_box(Vector3(50.0, 3.17, -45.49), Vector3(2.28, 0.055, 0.045), stone)
	for transom_x in [49.28, 49.76, 50.24, 50.72]:
		_add_reading_room_material_box(Vector3(transom_x, 2.98, -45.49), Vector3(0.035, 0.31, 0.035), brass)
	# 9. Brass threshold nosing and two stone end blocks finish the entrance floor transition.
	_add_reading_room_material_box(Vector3(50.0, 0.265, -45.80), Vector3(1.96, 0.035, 0.16), brass)
	for side in [-1.0, 1.0]:
		_add_reading_room_material_box(Vector3(50.0 + side * 1.08, 0.23, -45.82), Vector3(0.20, 0.10, 0.28), stone)
	# 10. Discreet stone corner blocks tie the entrance piers into the existing plinth.
	for side in [-1.0, 1.0]:
		_add_reading_room_material_box(Vector3(50.0 + side * 1.28, 0.73, -45.49), Vector3(0.38, 0.18, 0.12), stone)


func _build_bell_square_reading_room_rear_elevation_pass() -> void:
	# M098: complete the reading room's rear elevation and close the four-sided civic envelope.
	# The north-facing rear wall sits at z=-33; all added pieces are static and non-colliding.
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color(0.62, 0.56, 0.46)
	stone.roughness = 0.93
	var pale_stone := StandardMaterial3D.new()
	pale_stone.albedo_color = Color(0.79, 0.72, 0.60)
	pale_stone.roughness = 0.9
	var shadow := StandardMaterial3D.new()
	shadow.albedo_color = Color(0.23, 0.23, 0.21)
	shadow.roughness = 0.98
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.11, 0.18, 0.20)
	glass.roughness = 0.3
	var oak := StandardMaterial3D.new()
	oak.albedo_color = Color(0.24, 0.15, 0.09)
	oak.roughness = 0.86
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.11, 0.13, 0.13)
	iron.roughness = 0.78
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.61, 0.46, 0.25)
	brass.metallic = 0.52
	brass.roughness = 0.42
	# 1. Rear dressed-stone plinth and 2. projecting cap establish the same base datum as the east wall.
	_add_reading_room_material_box(Vector3(50.0, 0.39, -32.82), Vector3(17.72, 0.54, 0.22), stone)
	_add_reading_room_material_box(Vector3(50.0, 0.70, -32.78), Vector3(18.02, 0.10, 0.30), pale_stone)
	# 3. A recessed shadow joint and 4. upper belt course continue the side-elevation horizontal lines.
	_add_reading_room_material_box(Vector3(50.0, 0.76, -32.84), Vector3(17.82, 0.045, 0.045), shadow)
	_add_reading_room_material_box(Vector3(50.0, 3.42, -32.82), Vector3(17.86, 0.16, 0.20), pale_stone)
	# 5. Three restrained rear sash windows establish a balanced service-side rhythm.
	for window_x in [44.5, 50.0, 55.5]:
		_add_reading_room_material_box(Vector3(window_x, 5.18, -32.84), Vector3(1.62, 2.02, 0.12), stone)
		_add_reading_room_material_box(Vector3(window_x, 5.18, -32.925), Vector3(1.30, 1.68, 0.035), glass)
		# 6. Pale lintel and 7. dressed sill finish each opening.
		_add_reading_room_material_box(Vector3(window_x, 6.25, -32.91), Vector3(1.78, 0.14, 0.20), pale_stone)
		_add_reading_room_material_box(Vector3(window_x, 4.10, -32.91), Vector3(1.86, 0.16, 0.24), pale_stone)
		# 8. Brass meeting rail and central mullion provide a consistent sash module.
		_add_reading_room_material_box(Vector3(window_x, 5.18, -32.96), Vector3(1.24, 0.045, 0.025), brass)
		_add_reading_room_material_box(Vector3(window_x, 5.18, -32.96), Vector3(0.045, 1.62, 0.025), brass)
	# 9. A compact oak service door and iron kick plate occupy the east rear bay, clear of the corner pipe.
	_add_reading_room_material_box(Vector3(57.25, 1.42, -32.91), Vector3(1.32, 2.58, 0.13), iron)
	_add_reading_room_material_box(Vector3(57.25, 1.42, -32.995), Vector3(1.12, 2.36, 0.055), oak)
	_add_reading_room_material_box(Vector3(57.25, 0.48, -33.035), Vector3(0.92, 0.16, 0.025), brass)
	_add_reading_room_material_box(Vector3(57.72, 1.42, -33.045), Vector3(0.045, 0.32, 0.025), brass)
	# 10. Rear corner quoins and a returned cornice close the architectural envelope.
	for side in [-1.0, 1.0]:
		var corner_x: float = 50.0 + side * 8.72
		for course_y in [1.10, 2.05, 3.00, 4.00, 7.35]:
			_add_reading_room_material_box(Vector3(corner_x, course_y, -32.88), Vector3(0.34, 0.22, 0.20), pale_stone)
	_add_reading_room_material_box(Vector3(50.0, 8.72, -32.84), Vector3(18.18, 0.24, 0.34), pale_stone)
	_add_reading_room_material_box(Vector3(50.0, 8.49, -32.91), Vector3(17.96, 0.055, 0.10), shadow)
	# A shallow rear apron completes the wall-to-paving transition without changing collision.
	_add_reading_room_material_box(Vector3(50.0, 0.12, -32.63), Vector3(17.60, 0.16, 0.42), stone)


func _build_bell_square_reading_room_rear_service_court_pass() -> void:
	# M099: make the rear service elevation meet the square through a deliberate stone court.
	# Presentation geometry only; existing paths, portals and collision remain unchanged.
	var paving := StandardMaterial3D.new()
	paving.albedo_color = Color(0.38, 0.35, 0.30)
	paving.roughness = 0.96
	var paving_light := StandardMaterial3D.new()
	paving_light.albedo_color = Color(0.48, 0.44, 0.37)
	paving_light.roughness = 0.94
	var kerb := StandardMaterial3D.new()
	kerb.albedo_color = Color(0.66, 0.60, 0.49)
	kerb.roughness = 0.92
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.12, 0.14, 0.14)
	iron.roughness = 0.82
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.59, 0.44, 0.24)
	brass.metallic = 0.48
	brass.roughness = 0.46
	var enamel := StandardMaterial3D.new()
	enamel.albedo_color = Color(0.12, 0.24, 0.23)
	enamel.roughness = 0.72
	# 1. Large-format stone setts extend the existing square paving to the rear wall.
	for tile_x in range(42, 59, 2):
		for tile_z in [-31.35, -32.25]:
			_add_reading_room_material_box(Vector3(float(tile_x), 0.105, tile_z), Vector3(1.82, 0.055, 0.82), paving)
	# 2. Alternating pale setts break the broad paving into a legible period module.
	for tile_x in [43.0, 47.0, 51.0, 55.0]:
		_add_reading_room_material_box(Vector3(tile_x, 0.138, -31.80), Vector3(1.72, 0.025, 0.72), paving_light)
	# 3. A transverse stone band marks the transition from public square to service court.
	_add_reading_room_material_box(Vector3(50.0, 0.125, -30.98), Vector3(17.8, 0.07, 0.18), kerb)
	# 4. Low side kerbs define the court edges without narrowing the pedestrian route.
	for edge_x in [40.95, 59.05]:
		_add_reading_room_material_box(Vector3(edge_x, 0.16, -31.80), Vector3(0.16, 0.16, 2.45), kerb)
	# 5. A broad shallow landing gives the existing rear service door a clear approach.
	_add_reading_room_material_box(Vector3(57.25, 0.105, -32.12), Vector3(2.45, 0.13, 1.12), kerb)
	# 6. Two low stone risers ease the transition to the door threshold.
	_add_reading_room_material_box(Vector3(57.25, 0.075, -31.48), Vector3(2.12, 0.08, 0.36), paving_light)
	_add_reading_room_material_box(Vector3(57.25, 0.125, -31.82), Vector3(2.28, 0.08, 0.28), kerb)
	# 7. A narrow brass nosing gives the landing a crisp visual edge.
	_add_reading_room_material_box(Vector3(57.25, 0.174, -32.63), Vector3(2.20, 0.025, 0.045), brass)
	# 8. A shallow iron drainage channel runs along the wall-side edge of the paving.
	_add_reading_room_material_box(Vector3(49.0, 0.105, -32.55), Vector3(15.5, 0.055, 0.18), iron)
	for grate_x in range(42, 57, 2):
		_add_reading_room_material_box(Vector3(float(grate_x), 0.139, -32.55), Vector3(0.075, 0.018, 0.13), brass)
	# 9. A stone splash pad and short drain resolve runoff at the east rear corner.
	_add_reading_room_material_box(Vector3(59.05, 0.12, -32.48), Vector3(0.78, 0.10, 0.72), kerb)
	_add_reading_room_material_box(Vector3(58.55, 0.105, -32.12), Vector3(0.10, 0.045, 0.72), iron)
	# 10. An enamel service plate identifies the staff-side entrance without adding an interaction.
	_add_reading_room_material_box(Vector3(57.25, 2.65, -32.72), Vector3(0.82, 0.36, 0.045), iron)
	_add_reading_room_material_box(Vector3(57.25, 2.65, -32.69), Vector3(0.70, 0.25, 0.018), enamel)
	# 11. Brass inscription bars and 12. stone end blocks finish the plaque as static trim.
	for bar_y in [2.57, 2.72]:
		_add_reading_room_material_box(Vector3(57.25, bar_y, -32.665), Vector3(0.42, 0.018, 0.012), brass)
	for side in [-1.0, 1.0]:
		_add_reading_room_material_box(Vector3(57.25 + side * 0.49, 2.65, -32.69), Vector3(0.08, 0.40, 0.06), kerb)


func _build_bell_square_reading_room_side_elevation_finish_pass() -> void:
	# M097: articulate the east elevation's window bays, base and corner transitions.
	# Static decorative geometry only; existing side windows and rainwater pipe remain intact.
	var pale_stone := StandardMaterial3D.new()
	pale_stone.albedo_color = Color(0.80, 0.73, 0.61)
	pale_stone.roughness = 0.9
	var limestone := StandardMaterial3D.new()
	limestone.albedo_color = Color(0.65, 0.59, 0.48)
	limestone.roughness = 0.94
	var shadow := StandardMaterial3D.new()
	shadow.albedo_color = Color(0.28, 0.27, 0.24)
	shadow.roughness = 0.98
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.61, 0.46, 0.25)
	brass.metallic = 0.55
	brass.roughness = 0.4
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color(0.12, 0.15, 0.15)
	iron.roughness = 0.78
	# 1. Recessed dark reveal strips sharpen the three existing east-side window openings.
	for window_z in [-43.0, -39.0, -35.0]:
		_add_reading_room_material_box(Vector3(59.405, 5.18, window_z - 0.70), Vector3(0.035, 1.60, 0.045), shadow)
		_add_reading_room_material_box(Vector3(59.405, 5.18, window_z + 0.70), Vector3(0.035, 1.60, 0.045), shadow)
	# 2. Pale lintel caps give each sash a consistent upper stone edge.
	for window_z in [-43.0, -39.0, -35.0]:
		_add_reading_room_material_box(Vector3(59.43, 6.22, window_z), Vector3(0.24, 0.13, 1.58), pale_stone)
	# 3. Lower sill support brackets carry the projecting stone sills visually.
	for window_z in [-43.0, -39.0, -35.0]:
		for side in [-1.0, 1.0]:
			_add_reading_room_material_box(Vector3(59.39, 3.98, window_z + side * 0.53), Vector3(0.18, 0.22, 0.16), limestone)
	# 4. A continuous shadow joint separates the plinth from the upper masonry.
	_add_reading_room_material_box(Vector3(59.325, 0.72, -39.0), Vector3(0.10, 0.045, 11.55), shadow)
	# 5. A projecting pale cap finishes the side plinth above the paving line.
	_add_reading_room_material_box(Vector3(59.34, 0.68, -39.0), Vector3(0.26, 0.09, 11.62), pale_stone)
	# 6. Alternating corner quoins mark the north and south ends of the east wall.
	for corner_z in [-44.55, -33.45]:
		for course_y in [1.10, 2.05, 3.00, 4.00, 7.35]:
			_add_reading_room_material_box(Vector3(59.34, course_y, corner_z), Vector3(0.28, 0.22, 0.42), pale_stone)
	# 7. Narrow brass rainwater clips visually secure the existing downpipe.
	for clip_y in [1.55, 3.45, 5.35, 7.25]:
		_add_reading_room_material_box(Vector3(59.48, clip_y, -33.35), Vector3(0.12, 0.07, 0.18), brass)
	# 8. A dark iron cleanout cover gives the downpipe base a believable service detail.
	_add_reading_room_material_box(Vector3(59.48, 0.48, -33.35), Vector3(0.055, 0.34, 0.24), iron)
	# 9. Small stone drip blocks resolve the upper east/north and east/south corners.
	for corner_z in [-44.82, -33.18]:
		_add_reading_room_material_box(Vector3(59.36, 8.48, corner_z), Vector3(0.40, 0.18, 0.36), limestone)
	# 10. A continuous low stone apron visually bridges the facade plinth to the square paving.
	_add_reading_room_material_box(Vector3(59.43, 0.12, -39.0), Vector3(0.34, 0.16, 11.30), pale_stone)


func _build_bell_square_reading_room_corner_integration_pass() -> void:
	# M100: tie all four reading-room corners, roof returns and horizontal masonry datums together.
	# Static presentation meshes only; footprint, portals, collision and navigation are unchanged.
	var limestone := StandardMaterial3D.new()
	limestone.albedo_color = Color(0.66, 0.60, 0.49)
	limestone.roughness = 0.94
	var pale_stone := StandardMaterial3D.new()
	pale_stone.albedo_color = Color(0.81, 0.74, 0.61)
	pale_stone.roughness = 0.9
	var shadow := StandardMaterial3D.new()
	shadow.albedo_color = Color(0.23, 0.23, 0.21)
	shadow.roughness = 0.98
	var lead := StandardMaterial3D.new()
	lead.albedo_color = Color(0.29, 0.31, 0.29)
	lead.roughness = 0.82
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.59, 0.44, 0.24)
	brass.metallic = 0.48
	brass.roughness = 0.44
	# 1. West elevation corner quoins balance the previously detailed east corners.
	for corner_z in [-44.55, -33.45]:
		for course_y in [1.10, 2.05, 3.00, 4.00, 7.35]:
			_add_reading_room_material_box(Vector3(40.66, course_y, corner_z), Vector3(0.28, 0.22, 0.42), pale_stone)
	# 2. Front-west dressed return closes the front facade's exposed masonry edge.
	for course_y in [0.72, 1.10, 2.05, 3.00, 4.00, 7.35]:
		_add_reading_room_material_box(Vector3(41.08, course_y, -45.34), Vector3(0.42, 0.22, 0.20), limestone)
	# 3. Rear-west dressed return mirrors the rear-east corner treatment.
	for course_y in [0.72, 1.10, 2.05, 3.00, 4.00, 7.35]:
		_add_reading_room_material_box(Vector3(41.08, course_y, -32.82), Vector3(0.42, 0.22, 0.20), limestone)
	# 4. A west plinth cap turns continuously around the building's rear corner.
	_add_reading_room_material_box(Vector3(40.66, 0.70, -39.0), Vector3(0.30, 0.10, 11.72), pale_stone)
	# 5. The rear plinth cap receives short east and west end returns.
	for corner_x in [41.10, 58.90]:
		_add_reading_room_material_box(Vector3(corner_x, 0.70, -32.68), Vector3(0.46, 0.10, 0.28), pale_stone)
	# 6. A west-side shadow joint aligns the plinth datum with the east elevation.
	_add_reading_room_material_box(Vector3(40.675, 0.76, -39.0), Vector3(0.045, 0.045, 11.50), shadow)
	# 7. The west roof curb closes the roof deck perimeter.
	_add_streetscape_box(Vector3(41.22, 9.13, -39.0), Vector3(0.22, 0.16, 10.95), lead.albedo_color)
	# 8. Matching coping caps the west roof curb.
	_add_streetscape_box(Vector3(41.22, 9.24, -39.0), Vector3(0.34, 0.07, 11.05), pale_stone.albedo_color)
	# 9. Rear roof curb returns between the two side elevations.
	_add_streetscape_box(Vector3(50.0, 9.13, -33.22), Vector3(17.25, 0.16, 0.22), lead.albedo_color)
	# 10. Rear coping aligns with the front and side roof edge thickness.
	_add_streetscape_box(Vector3(50.0, 9.24, -33.22), Vector3(17.55, 0.07, 0.34), pale_stone.albedo_color)
	# 11. Four compact corner caps make the roof perimeter read as one continuous assembly.
	for corner_x in [41.22, 58.78]:
		for corner_z in [-44.58, -33.22]:
			_add_streetscape_box(Vector3(corner_x, 9.30, corner_z), Vector3(0.48, 0.10, 0.48), limestone.albedo_color)
	# 12. The front cornice receives a west-end return to match its east-end block.
	_add_streetscape_box(Vector3(40.98, 8.72, -45.20), Vector3(0.42, 0.24, 0.42), limestone.albedo_color)
	# 13. Rear cornice shadow line continues into both side elevations.
	_add_reading_room_material_box(Vector3(50.0, 8.49, -32.69), Vector3(17.82, 0.055, 0.10), shadow)
	# 14. Short brass datum markers emphasize the four aligned corner courses.
	for corner_x in [40.66, 59.34]:
		for corner_z in [-44.55, -33.45]:
			_add_reading_room_material_box(Vector3(corner_x, 4.12, corner_z), Vector3(0.055, 0.045, 0.30), brass)
	# 15. Small stone drip blocks finish the west roof/elevation junctions.
	for corner_z in [-44.82, -33.18]:
		_add_reading_room_material_box(Vector3(40.70, 8.48, corner_z), Vector3(0.40, 0.18, 0.36), limestone)


func _build_bell_square_reading_room_forecourt_integration_pass() -> void:
	# M101: connect Bell Square to the reading-room entrance as one coherent civic forecourt.
	# Static low-poly surface details only; existing paths, fountain, portal and collision remain clear.
	var field_stone := Color(0.43, 0.39, 0.32)
	var pale_stone := Color(0.69, 0.63, 0.52)
	var dark_joint := Color(0.20, 0.20, 0.18)
	var brass := Color(0.58, 0.43, 0.23)
	# 1. Broad dressed-stone apron bridges the square edge to the entrance.
	_add_flat_surface(Vector3(50.0, 0.066, -38.0), Vector2(18.0, 12.4), field_stone)
	# 2. Lighter central walking axis leads directly to the double doors.
	_add_flat_surface(Vector3(50.0, 0.074, -38.0), Vector2(7.2, 12.0), pale_stone)
	# 3. Paired dark border strips frame the central route.
	for side in [-1.0, 1.0]:
		_add_streetscape_box(Vector3(50.0 + side * 3.82, 0.092, -38.0), Vector3(0.09, 0.035, 11.85), dark_joint)
	# 4. Cross-joints divide the approach into large stone panels.
	for z in [-32.8, -35.0, -37.2, -39.4, -41.6, -43.8]:
		_add_streetscape_box(Vector3(50.0, 0.091, z), Vector3(17.6, 0.025, 0.055), dark_joint)
	# 5. Brass inlay marks the transition to the entrance landing.
	_add_streetscape_box(Vector3(50.0, 0.096, -44.25), Vector3(7.15, 0.025, 0.055), brass)
	# 6. Pale edge bands connect the apron to the existing square perimeter.
	for side in [-1.0, 1.0]:
		_add_streetscape_box(Vector3(50.0 + side * 8.55, 0.09, -38.0), Vector3(0.18, 0.045, 12.2), pale_stone)
	# 7. Drainage slot sits outside the main walking axis at the forecourt's north edge.
	_add_streetscape_box(Vector3(50.0, 0.083, -32.35), Vector3(16.8, 0.025, 0.12), dark_joint)
	# 8. Brass grate bars make the drainage channel legible at street level.
	for x in range(42, 59, 2):
		_add_streetscape_box(Vector3(float(x), 0.101, -32.35), Vector3(0.055, 0.025, 0.12), brass)
	# 9. Flush stone corner markers terminate the paving bands.
	for side_x in [-1.0, 1.0]:
		for side_z in [-1.0, 1.0]:
			_add_streetscape_box(Vector3(50.0 + side_x * 8.65, 0.105, -38.0 + side_z * 6.0), Vector3(0.28, 0.055, 0.28), pale_stone)
	# 10. Flush civic medallion anchors the apron without creating an obstacle.
	var medallion := CylinderMesh.new()
	medallion.top_radius = 0.34
	medallion.bottom_radius = 0.34
	medallion.height = 0.025
	medallion.radial_segments = 12
	var medallion_node := MeshInstance3D.new()
	medallion_node.mesh = medallion
	medallion_node.position = Vector3(50.0, 0.112, -37.0)
	medallion_node.material_override = _facade_material(brass)
	add_child(medallion_node)


func _build_bell_square_public_realm_finish_pass() -> void:
	# M102: finish the square's street-level interfaces with consistent civic stonework.
	# All additions are static visual meshes; existing seating, planting, fountain and paths remain usable.
	var pale_stone := Color(0.72, 0.66, 0.55)
	var mid_stone := Color(0.48, 0.43, 0.35)
	var dark_joint := Color(0.19, 0.19, 0.17)
	var iron := Color(0.16, 0.18, 0.18)
	var brass := Color(0.57, 0.42, 0.22)
	# 1. Octagonal stone feet visually anchor the two existing square streetlamps.
	for x in [36.0, 60.0]:
		var lamp_foot := CylinderMesh.new()
		lamp_foot.top_radius = 0.34
		lamp_foot.bottom_radius = 0.42
		lamp_foot.height = 0.18
		lamp_foot.radial_segments = 8
		var lamp_node := MeshInstance3D.new()
		lamp_node.mesh = lamp_foot
		lamp_node.position = Vector3(x, 0.12, -28.0)
		lamp_node.material_override = _facade_material(pale_stone)
		add_child(lamp_node)
	# 2. Brass collars finish the lamp foot-to-pole junction.
	for x in [36.0, 60.0]:
		_add_streetscape_box(Vector3(x, 0.225, -28.0), Vector3(0.34, 0.035, 0.34), brass)
	# 3. Flush stone pads give the two existing benches a defined ground plane.
	for x in [39.0, 57.0]:
		_add_flat_surface(Vector3(x, 0.071, -18.0), Vector2(2.65, 1.25), mid_stone)
	# 4. Fine dark perimeter joints frame each bench pad.
	for x in [39.0, 57.0]:
		_add_streetscape_box(Vector3(x, 0.086, -18.62), Vector3(2.65, 0.022, 0.045), dark_joint)
	# 5. Pale coping caps refine the two existing square planters.
	for x in [35.5, 60.5]:
		_add_streetscape_box(Vector3(x, 0.61, -16.0), Vector3(2.34, 0.10, 1.22), pale_stone)
	# 6. A narrow brass inset marks the planter coping's outer edge.
	for x in [35.5, 60.5]:
		_add_streetscape_box(Vector3(x, 0.668, -16.0), Vector3(2.08, 0.018, 0.035), brass)
	# 7. Low granite threshold blocks define the two lateral square entries.
	for x in [34.15, 61.85]:
		_add_streetscape_box(Vector3(x, 0.14, -22.0), Vector3(0.42, 0.28, 1.55), mid_stone)
	# 8. Dark iron inset plates distinguish the threshold blocks from the paving.
	for x in [34.15, 61.85]:
		_add_streetscape_box(Vector3(x, 0.292, -22.0), Vector3(0.25, 0.025, 0.92), iron)
	# 9. A continuous pale edge course sharpens the square's north paving boundary.
	_add_streetscape_box(Vector3(48.0, 0.085, -31.45), Vector3(27.0, 0.07, 0.16), pale_stone)
	# 10. A recessed drainage line follows the same boundary, outside the central fountain route.
	_add_streetscape_box(Vector3(48.0, 0.077, -31.25), Vector3(25.8, 0.025, 0.055), dark_joint)
	# 11. Short brass grate bars make the north-edge drainage channel legible.
	for x in range(36, 61, 2):
		_add_streetscape_box(Vector3(float(x), 0.096, -31.25), Vector3(0.045, 0.022, 0.055), brass)
	# 12. Small iron corner shoes finish the threshold block ends.
	for x in [33.93, 61.63]:
		for z in [-22.72, -21.28]:
			_add_streetscape_box(Vector3(x, 0.29, z), Vector3(0.055, 0.035, 0.055), iron)


func _build_bell_square_corner_transition_pass() -> void:
	# M103: make the four square corners read as deliberate transitions between civic paving and street.
	# Low static presentation details only; the corner openings and all traversal routes remain clear.
	var granite := Color(0.43, 0.40, 0.34)
	var pale_stone := Color(0.72, 0.66, 0.55)
	var dark_joint := Color(0.18, 0.19, 0.18)
	var iron := Color(0.15, 0.17, 0.17)
	var brass := Color(0.59, 0.44, 0.24)
	# 1. Four shallow corner aprons soften the square's paving-to-street transitions.
	for corner_x in [34.2, 61.8]:
		for corner_z in [-12.9, -31.1]:
			_add_flat_surface(Vector3(corner_x, 0.067, corner_z), Vector2(1.45, 1.25), granite)
	# 2. Pale stone edge bars define each apron without forming a raised barrier.
	for corner_x in [34.2, 61.8]:
		for corner_z in [-12.9, -31.1]:
			_add_streetscape_box(Vector3(corner_x, 0.083, corner_z + 0.60), Vector3(1.42, 0.035, 0.07), pale_stone)
	# 3. Dark joints divide the corner aprons into two large setts.
	for corner_x in [34.2, 61.8]:
		for corner_z in [-12.9, -31.1]:
			_add_streetscape_box(Vector3(corner_x, 0.086, corner_z), Vector3(0.045, 0.025, 1.12), dark_joint)
	# 4. Granite transition blocks cap the four outer paving corners.
	for corner_x in [33.35, 62.65]:
		for corner_z in [-12.9, -31.1]:
			_add_streetscape_box(Vector3(corner_x, 0.13, corner_z), Vector3(0.22, 0.18, 0.72), granite)
	# 5. Thin pale caps give the corner blocks a consistent dressed-stone top.
	for corner_x in [33.35, 62.65]:
		for corner_z in [-12.9, -31.1]:
			_add_streetscape_box(Vector3(corner_x, 0.225, corner_z), Vector3(0.27, 0.035, 0.76), pale_stone)
	# 6. Short iron drain mouths sit beside, not across, the pedestrian corner openings.
	for corner_x in [35.1, 60.9]:
		_add_streetscape_box(Vector3(corner_x, 0.079, -13.45), Vector3(0.42, 0.025, 0.16), iron)
	# 7. Brass grate ribs identify the two south-corner drain mouths.
	for corner_x in [35.1, 60.9]:
		for offset in [-0.12, 0.0, 0.12]:
			_add_streetscape_box(Vector3(corner_x + offset, 0.096, -13.45), Vector3(0.025, 0.022, 0.16), brass)
	# 8. Flush brass survey studs mark the four corner paving datums.
	for corner_x in [34.2, 61.8]:
		for corner_z in [-12.9, -31.1]:
			var stud := CylinderMesh.new()
			stud.top_radius = 0.055
			stud.bottom_radius = 0.055
			stud.height = 0.018
			stud.radial_segments = 8
			var stud_node := MeshInstance3D.new()
			stud_node.mesh = stud
			stud_node.position = Vector3(corner_x + 0.52, 0.091, corner_z - 0.38)
			stud_node.material_override = _facade_material(brass)
			add_child(stud_node)
	# 9. Two short pale transition bands tie the southern aprons into the existing perimeter course.
	for corner_x in [34.2, 61.8]:
		_add_streetscape_box(Vector3(corner_x, 0.086, -12.18), Vector3(1.42, 0.035, 0.09), pale_stone)
	# 10. Recessed dark joints keep the new transition bands visually separated from the main paving.
	for corner_x in [34.2, 61.8]:
		_add_streetscape_box(Vector3(corner_x, 0.089, -12.06), Vector3(1.28, 0.022, 0.035), dark_joint)


func _build_bell_square_side_frontage_pass() -> void:
	# M104: articulate the east and west side-street edges with low-profile civic frontage details.
	# Keep the square open; all pieces are static presentation meshes without collision.
	var curb_stone := Color(0.47, 0.44, 0.37)
	var coping := Color(0.72, 0.66, 0.55)
	var joint := Color(0.18, 0.19, 0.18)
	var iron := Color(0.15, 0.17, 0.17)
	var brass := Color(0.57, 0.42, 0.22)
	# 1–2. Segmented low kerb runs establish the west and east side-street boundaries.
	for x_edge in [34.05, 61.95]:
		for segment_z in [-27.0, -22.0]:
			_add_streetscape_box(Vector3(x_edge, 0.105, segment_z), Vector3(0.18, 0.19, 4.55), curb_stone)
	# 3–4. Pale coping strips finish both kerb runs with a consistent dressed-stone top.
	for x_edge in [34.05, 61.95]:
		for segment_z in [-27.0, -22.0]:
			_add_streetscape_box(Vector3(x_edge, 0.215, segment_z), Vector3(0.23, 0.045, 4.62), coping)
	# 5. Fine shadow joints separate the coping from the kerb faces.
	for x_edge in [33.94, 61.84]:
		for segment_z in [-27.0, -22.0]:
			_add_streetscape_box(Vector3(x_edge, 0.185, segment_z), Vector3(0.025, 0.025, 4.42), joint)
	# 6. Recessed side-edge drainage channels sit just inside the kerb line.
	for x_edge in [34.36, 61.64]:
		_add_streetscape_box(Vector3(x_edge, 0.073, -24.5), Vector3(0.12, 0.025, 8.9), iron)
	# 7. Brass grate ribs make each linear channel readable at pedestrian scale.
	for x_edge in [34.36, 61.64]:
		for z_slot in [-28.0, -26.5, -25.0, -23.5, -22.0, -20.5]:
			_add_streetscape_box(Vector3(x_edge, 0.092, z_slot), Vector3(0.12, 0.022, 0.045), brass)
	# 8. Two shallow dressed-stone landings ease the transition from the side approaches.
	for x_landing in [35.0, 61.0]:
		_add_flat_surface(Vector3(x_landing, 0.068, -24.5), Vector2(0.85, 3.0), curb_stone)
	# 9. Small pale end blocks terminate the kerb runs cleanly at both ends.
	for x_edge in [34.05, 61.95]:
		for z_end in [-29.28, -19.72]:
			_add_streetscape_box(Vector3(x_edge, 0.16, z_end), Vector3(0.26, 0.28, 0.28), coping)
	# 10. Flush brass datum plates mark the two side-street thresholds without creating obstacles.
	for x_plate in [34.95, 61.05]:
		var plate := MeshInstance3D.new()
		var plate_mesh := BoxMesh.new()
		plate_mesh.size = Vector3(0.22, 0.018, 0.36)
		plate.mesh = plate_mesh
		plate.position = Vector3(x_plate, 0.091, -24.5)
		plate.material_override = _facade_material(brass)
		add_child(plate)

func _build_bell_square_building_street_transition_pass() -> void:
	# M105: finish the reading room's ground-level interface with the surrounding civic paving.
	# All additions are static and non-colliding; door access and the square's clear routes remain open.
	var field_stone := Color(0.47, 0.43, 0.36)
	var pale_stone := Color(0.72, 0.66, 0.55)
	var dark_joint := Color(0.18, 0.19, 0.18)
	var brass := Color(0.58, 0.43, 0.23)
	var iron := Color(0.15, 0.17, 0.17)
	# 1. A broad front apron closes the narrow gap between the forecourt and the facade base.
	_add_flat_surface(Vector3(50.0, 0.071, -45.78), Vector2(17.2, 0.92), field_stone)
	# 2. West-side paving ties the exposed elevation into the adjacent side-street frontage.
	_add_flat_surface(Vector3(40.35, 0.071, -39.0), Vector2(0.82, 11.1), field_stone)
	# 3. East-side paving completes the matching facade-to-footway transition.
	_add_flat_surface(Vector3(59.65, 0.071, -39.0), Vector2(0.82, 11.1), field_stone)
	# 4. Rear apron closes the last exposed strip between the service court and rear wall.
	_add_flat_surface(Vector3(50.0, 0.071, -32.18), Vector2(17.2, 0.86), field_stone)
	# 5. Pale dressed-stone perimeter bands give all four aprons a consistent outer datum.
	_add_streetscape_box(Vector3(50.0, 0.091, -46.23), Vector3(17.2, 0.035, 0.09), pale_stone)
	_add_streetscape_box(Vector3(50.0, 0.091, -31.75), Vector3(17.2, 0.035, 0.09), pale_stone)
	for x_edge in [39.91, 60.09]:
		_add_streetscape_box(Vector3(x_edge, 0.091, -39.0), Vector3(0.09, 0.035, 11.1), pale_stone)
	# 6. Dark expansion joints separate the new apron panels from the existing square paving.
	_add_streetscape_box(Vector3(50.0, 0.094, -45.30), Vector3(16.9, 0.022, 0.035), dark_joint)
	_add_streetscape_box(Vector3(50.0, 0.094, -32.62), Vector3(16.9, 0.022, 0.035), dark_joint)
	# 7. Paired side joints make the narrow returns read as deliberate paving panels.
	for x_edge in [40.72, 59.28]:
		_add_streetscape_box(Vector3(x_edge, 0.094, -39.0), Vector3(0.035, 0.022, 10.7), dark_joint)
	# 8. Transverse stone joints divide the front and rear aprons into buildable paving modules.
	for x_joint in [-5.7, -2.85, 0.0, 2.85, 5.7]:
		_add_streetscape_box(Vector3(50.0 + x_joint, 0.095, -45.78), Vector3(0.035, 0.022, 0.82), dark_joint)
		_add_streetscape_box(Vector3(50.0 + x_joint, 0.095, -32.18), Vector3(0.035, 0.022, 0.76), dark_joint)
	# 9. Four shallow corner stones terminate the paving bands at the building's footprint corners.
	for corner_x in [41.0, 59.0]:
		for corner_z in [-45.18, -32.82]:
			_add_streetscape_box(Vector3(corner_x, 0.108, corner_z), Vector3(0.38, 0.055, 0.38), pale_stone)
	# 10. Brass threshold bars and iron end shoes finish the front approach without raising its walking surface.
	_add_streetscape_box(Vector3(50.0, 0.102, -45.18), Vector3(6.8, 0.025, 0.055), brass)
	for side_x in [-1.0, 1.0]:
		_add_streetscape_box(Vector3(50.0 + side_x * 3.48, 0.103, -45.18), Vector3(0.12, 0.025, 0.12), iron)

func _build_bell_square_facade_base_material_transition_pass() -> void:
	# M106: improve the material and depth transitions between the reading room's plinth,
	# ground-floor glazing and surrounding street-level stonework. Static visual meshes only.
	var base_stone := StandardMaterial3D.new()
	base_stone.albedo_color = Color(0.60, 0.55, 0.46)
	base_stone.roughness = 0.94
	var pale_stone := StandardMaterial3D.new()
	pale_stone.albedo_color = Color(0.80, 0.73, 0.60)
	pale_stone.roughness = 0.88
	var shadow_stone := StandardMaterial3D.new()
	shadow_stone.albedo_color = Color(0.23, 0.23, 0.21)
	shadow_stone.roughness = 0.98
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.10, 0.19, 0.21)
	glass.roughness = 0.24
	glass.metallic = 0.10
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.62, 0.46, 0.24)
	brass.metallic = 0.58
	brass.roughness = 0.40
	# 1. Recessed dark reveal line separates the dressed plinth from the upper wall face.
	_add_reading_room_material_box(Vector3(50.0, 0.635, -45.405), Vector3(17.35, 0.035, 0.035), shadow_stone)
	# 2. Fine pale cap highlights the plinth's lower edge and ties into the entrance stone.
	_add_reading_room_material_box(Vector3(50.0, 0.105, -45.405), Vector3(17.25, 0.055, 0.035), pale_stone)
	# 3. Vertical plinth joints establish a consistent masonry module between openings.
	for x_joint in [42.35, 43.55, 46.15, 47.35, 52.65, 53.85, 56.45, 57.65]:
		_add_reading_room_material_box(Vector3(x_joint, 0.36, -45.392), Vector3(0.022, 0.40, 0.018), shadow_stone)
	# 4. Recessed spandrel panels below each display window add a darker material layer.
	for window_x in [44.9, 55.1]:
		_add_reading_room_material_box(Vector3(window_x, 0.78, -45.405), Vector3(3.62, 0.22, 0.025), base_stone)
	# 5. Pale panel rails create a crisp boundary between the spandrel and stone sill.
	for window_x in [44.9, 55.1]:
		_add_reading_room_material_box(Vector3(window_x, 0.91, -45.425), Vector3(3.70, 0.045, 0.035), pale_stone)
	# 6. Dark glazing gaskets visually separate glass from the existing timber/iron frames.
	for window_x in [44.9, 55.1]:
		for side in [-1.0, 1.0]:
			_add_reading_room_material_box(Vector3(window_x + side * 1.88, 1.82, -45.414), Vector3(0.028, 1.95, 0.022), shadow_stone)
	# 7. Slim reflected glass strips add controlled highlights without extra lights or transparency.
	for window_x in [44.9, 55.1]:
		_add_reading_room_material_box(Vector3(window_x - 1.18, 1.92, -45.425), Vector3(0.035, 1.54, 0.018), glass)
	# 8. Brass sill end-pins visually connect the display-window hardware to the civic entrance.
	for window_x in [44.9, 55.1]:
		for side in [-1.0, 1.0]:
			_add_reading_room_material_box(Vector3(window_x + side * 2.02, 0.49, -45.435), Vector3(0.10, 0.045, 0.025), brass)
	# 9. Matching pale-stone return pieces close the plinth at both front facade corners.
	for corner_x in [41.20, 58.80]:
		_add_reading_room_material_box(Vector3(corner_x, 0.36, -45.37), Vector3(0.24, 0.44, 0.12), pale_stone)
	# 10. Short shadow joints align the front plinth with the side elevation's base datum.
	for corner_x in [41.12, 58.88]:
		_add_reading_room_material_box(Vector3(corner_x, 0.64, -39.0), Vector3(0.035, 0.035, 11.45), shadow_stone)
	# 11. A narrow brass datum line links the paired display-window sill courses.
	_add_reading_room_material_box(Vector3(50.0, 0.565, -45.438), Vector3(7.15, 0.025, 0.018), brass)
	# 12. Low stone end shoes visually finish the base where the facade meets the side returns.
	for corner_x in [41.12, 58.88]:
		_add_reading_room_material_box(Vector3(corner_x, 0.18, -45.40), Vector3(0.36, 0.12, 0.20), base_stone)
