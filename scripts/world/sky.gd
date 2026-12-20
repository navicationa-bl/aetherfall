class_name SkySystem
extends Node3D
## Day/night cycle: HDRI-blended sky, sun/moon light, fog and post-processing driven by quality preset.
var time_of_day = 9.5
var day_speed = 24.0 / (24.0 * 60.0) # 1 game day = 24 real minutes
var env: Environment
var sun: DirectionalLight3D
var sky_mat: ShaderMaterial
var night = 0.0
var sun_dir = Vector3.UP

func build(quality: String) -> WorldEnvironment:
	sky_mat = ShaderMaterial.new(); sky_mat.shader = load("res://shaders/sky.gdshader")
	sky_mat.set_shader_parameter("day_tex", load("res://assets/env/hdri/day.hdr"))
	sky_mat.set_shader_parameter("sunset_tex", load("res://assets/env/hdri/sunset.hdr"))
	sky_mat.set_shader_parameter("night_tex", load("res://assets/env/hdri/night.hdr"))
	var sky = Sky.new(); sky.sky_material = sky_mat; sky.radiance_size = Sky.RADIANCE_SIZE_256 if quality != "high" else Sky.RADIANCE_SIZE_512
	sky.process_mode = Sky.PROCESS_MODE_REALTIME if quality == "high" else Sky.PROCESS_MODE_INCREMENTAL
	env = Environment.new()
	env.background_mode = Environment.BG_SKY; env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX; env.tonemap_exposure = 1.0; env.tonemap_white = 6.0
	env.glow_enabled = true; env.glow_intensity = 0.6; env.glow_bloom = 0.06; env.glow_hdr_threshold = 1.1; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	env.set_glow_level(0, 0.0); env.set_glow_level(1, 1.0); env.set_glow_level(2, 0.8); env.set_glow_level(3, 0.6); env.set_glow_level(4, 0.4)
	env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_depth_begin = 120.0; env.fog_depth_end = 900.0; env.fog_density = 0.6
	env.fog_aerial_perspective = 0.6; env.fog_sky_affect = 0.15
	env.adjustment_enabled = true; env.adjustment_saturation = 1.1; env.adjustment_contrast = 1.05
	if quality != "low":
		env.ssao_enabled = true; env.ssao_radius = 1.2; env.ssao_intensity = 1.6
		env.ssr_enabled = quality == "high"; env.ssr_max_steps = 48
		env.ssil_enabled = quality == "high"
		env.volumetric_fog_enabled = true; env.volumetric_fog_density = 0.006; env.volumetric_fog_length = 120.0; env.volumetric_fog_anisotropy = 0.6
		env.volumetric_fog_ambient_inject = 0.15
		if quality == "high":
			env.sdfgi_enabled = true; env.sdfgi_cascades = 4; env.sdfgi_min_cell_size = 0.4; env.sdfgi_use_occlusion = true; env.sdfgi_energy = 0.8
	var we = WorldEnvironment.new(); we.environment = env
	var cam_attr = CameraAttributesPractical.new(); cam_attr.auto_exposure_enabled = false
	we.camera_attributes = cam_attr
	add_child(we)
	sun = DirectionalLight3D.new(); sun.shadow_enabled = true; sun.light_angular_distance = 0.6
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if quality != "low" else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 180.0 if quality != "low" else 80.0; sun.shadow_bias = 0.03; sun.shadow_normal_bias = 1.2
	sun.light_volumetric_fog_energy = 1.5
	add_child(sun)
	update(0.0)
	return we

func set_time(h: float) -> void: time_of_day = fposmod(h, 24.0)
func hour_string() -> String: return "%02d:%02d" % [int(time_of_day), int(fmod(time_of_day, 1.0) * 60)]

func update(dt: float) -> void:
	time_of_day = fposmod(time_of_day + dt * day_speed, 24.0)
	var ang = (time_of_day - 6.0) / 24.0 * TAU
	var elev = sin(ang)
	sun_dir = Vector3(cos(ang) * 0.82, elev, cos(ang) * 0.35 + 0.28).normalized()
	var day = smoothstep(-0.12, 0.25, elev)
	var sunset = clampf(1.0 - absf(elev) * 3.2, 0.0, 1.0) * smoothstep(-0.2, 0.05, elev)
	night = 1.0 - day
	var w_sunset = sunset * 0.85
	var w_night = clampf(night - w_sunset * 0.5, 0.0, 1.0)
	var w_day = maxf(0.0, 1.0 - w_sunset - w_night)
	sky_mat.set_shader_parameter("day_w", w_day); sky_mat.set_shader_parameter("sunset_w", w_sunset); sky_mat.set_shader_parameter("night_w", w_night)
	sky_mat.set_shader_parameter("exposure", lerpf(1.4, 1.0, day))
	sky_mat.set_shader_parameter("sun_dir", sun_dir)
	var light_dir = sun_dir if elev > -0.06 else -sun_dir
	sun.look_at_from_position(Vector3.ZERO, -light_dir, Vector3.UP if absf(light_dir.y) < 0.99 else Vector3.FORWARD)
	if elev > -0.06:
		sun.light_color = Color(1.0, lerpf(0.97, 0.62, sunset), lerpf(0.92, 0.42, sunset))
		sun.light_energy = lerpf(0.2, 2.2, day)
	else:
		sun.light_color = Color(0.62, 0.7, 1.0); sun.light_energy = 0.55
	sky_mat.set_shader_parameter("sun_col", Vector3(sun.light_color.r, sun.light_color.g, sun.light_color.b))
	env.ambient_light_energy = lerpf(0.7, 1.0, day)
	env.fog_light_color = Color(0.55, 0.65, 0.8).lerp(Color(0.95, 0.6, 0.45), sunset * 0.7).lerp(Color(0.05, 0.07, 0.14), w_night)
	env.volumetric_fog_albedo = env.fog_light_color
