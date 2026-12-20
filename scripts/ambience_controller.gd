extends Node

func _ready() -> void:
	var world_environment := WorldEnvironment.new()
	world_environment.add_to_group("world_environment")
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.20, 0.34, 0.52)
	sky_material.sky_horizon_color = Color(0.68, 0.66, 0.60)
	sky_material.ground_bottom_color = Color(0.12, 0.12, 0.13)
	sky_material.ground_horizon_color = Color(0.35, 0.29, 0.25)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_energy = 0.76
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.50, 0.53, 0.55)
	environment.fog_density = 0.0018
	world_environment.environment = environment
	add_child(world_environment)
