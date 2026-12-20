extends Node
class_name DayNightController

## Lightweight time-of-day lighting controller. Updates only when the game clock ticks.
var _sun: DirectionalLight3D
var _environment: Environment
var _sky_material: ProceduralSkyMaterial

func _ready() -> void:
	var suns := get_tree().get_nodes_in_group("world_sun")
	if not suns.is_empty():
		_sun = suns[0] as DirectionalLight3D
	var environments := get_tree().get_nodes_in_group("world_environment")
	if not environments.is_empty():
		var world_environment := environments[0] as WorldEnvironment
		if world_environment != null:
			_environment = world_environment.environment
			if _environment != null and _environment.sky != null:
				_sky_material = _environment.sky.sky_material as ProceduralSkyMaterial

func set_time_minutes(minutes: float) -> void:
	if _sun == null or _environment == null:
		return
	var phase := fposmod(minutes, 1440.0) / 1440.0 * TAU - PI * 0.5
	var daylight := sin(phase)
	var sun_height := clampf((daylight + 0.12) / 1.12, 0.0, 1.0)
	var day_factor := smoothstep(0.0, 0.72, sun_height)
	var twilight := clampf(1.0 - abs(daylight) / 0.42, 0.0, 1.0)
	var night_color := Color(0.055, 0.075, 0.12)
	var dawn_color := Color(0.78, 0.48, 0.34)
	var noon_color := Color(0.94, 0.91, 0.82)
	var sky_top_night := Color(0.018, 0.032, 0.075)
	var sky_top_day := Color(0.24, 0.40, 0.59)
	var horizon_night := Color(0.09, 0.12, 0.18)
	var horizon_day := Color(0.70, 0.69, 0.65)

	_sun.rotation_degrees.x = lerpf(12.0, -72.0, sun_height)
	_sun.rotation_degrees.y = -28.0
	_sun.light_energy = lerpf(0.10, 1.18, day_factor)
	_sun.light_color = night_color.lerp(noon_color, day_factor).lerp(dawn_color, twilight * 0.38)
	_environment.ambient_light_energy = lerpf(0.28, 0.82, day_factor)
	_environment.fog_light_color = Color(0.09, 0.12, 0.19).lerp(Color(0.48, 0.44, 0.40), day_factor).lerp(dawn_color, twilight * 0.25)
	_environment.fog_density = lerpf(0.0028, 0.00145, day_factor)
	if _sky_material != null:
		_sky_material.sky_top_color = sky_top_night.lerp(sky_top_day, day_factor)
		_sky_material.sky_horizon_color = horizon_night.lerp(horizon_day, day_factor).lerp(dawn_color, twilight * 0.32)
