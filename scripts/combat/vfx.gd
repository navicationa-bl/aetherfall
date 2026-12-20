class_name VFX
extends Node3D
## Combat visual effects: slash arcs, particle bursts, shockwaves, pillars, bolts, telegraphs, damage numbers, light flashes.
var slash_shader: Shader = preload("res://shaders/slash.gdshader")
var effects = [] # [node, t, dur, callable]
var spark_mat: StandardMaterial3D

func _ready() -> void:
	spark_mat = StandardMaterial3D.new(); spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; spark_mat.vertex_color_use_as_albedo = true
	spark_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; spark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; spark_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	var gt = GradientTexture2D.new(); gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(1.0, 0.5); gt.width = 64; gt.height = 64
	var g = Gradient.new(); g.set_color(0, Color(1, 1, 1, 1)); g.set_color(1, Color(1, 1, 1, 0)); g.add_point(0.35, Color(1, 1, 1, 0.6)); gt.gradient = g
	spark_mat.albedo_texture = gt; spark_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED

func _add(n: Node3D, dur: float, upd: Callable) -> void:
	add_child(n); effects.append([n, 0.0, dur, upd])

func _process(dt: float) -> void:
	for i in range(effects.size() - 1, -1, -1):
		var e: Array = effects[i]; e[1] += dt; var u: float = minf(e[1] / e[2], 1.0)
		if is_instance_valid(e[0]): (e[3] as Callable).call(u)
		if u >= 1.0:
			if is_instance_valid(e[0]): e[0].queue_free()
			effects.remove_at(i)

func _arc_mesh(r0: float, r1: float, arc: float, seg := 40) -> ArrayMesh:
	var st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in seg:
		var a0 = -arc * 0.5 + arc * float(i) / seg; var a1 = -arc * 0.5 + arc * float(i + 1) / seg
		var u0 = float(i) / seg; var u1 = float(i + 1) / seg
		var p = [Vector3(sin(a0) * r0, 0, -cos(a0) * r0), Vector3(sin(a0) * r1, 0, -cos(a0) * r1), Vector3(sin(a1) * r1, 0, -cos(a1) * r1), Vector3(sin(a1) * r0, 0, -cos(a1) * r0)]
		var uv = [Vector2(u0, 0), Vector2(u0, 1), Vector2(u1, 1), Vector2(u1, 0)]
		for k in [0, 1, 2, 0, 2, 3]: st.set_uv(uv[k]); st.add_vertex(p[k])
	return st.commit()

## kind: slashH, slashB, slashV, slashUp, spin, moonSlash, thrust
func slash(origin: Vector3, yaw: float, color: Color, kind: String, radius: float, dur := 0.22) -> void:
	var arc = TAU if kind == "spin" else (PI * 1.35 if kind == "moonSlash" else PI * 0.95)
	var mi = MeshInstance3D.new(); mi.mesh = _arc_mesh(radius * 0.5, radius, arc)
	var m = ShaderMaterial.new(); m.shader = slash_shader; m.set_shader_parameter("col", color); mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var holder = Node3D.new(); holder.position = origin; holder.rotation.y = yaw; holder.add_child(mi)
	match kind:
		"slashH", "spin", "moonSlash": mi.rotation = Vector3(0.12, 0, 0.18)
		"slashB": mi.rotation = Vector3(-0.1, 0, -0.25); mi.scale.x = -1
		"slashV": mi.rotation = Vector3(0, 0, PI * 0.5); mi.rotation_degrees.x = -90; mi.position.z = -0.3
		"slashUp": mi.rotation_degrees = Vector3(90, 0, 90); mi.position.z = -0.3
		"thrust": mi.scale = Vector3(0.3, 1, 1.4)
	_add(holder, dur, func(u): m.set_shader_parameter("prog", u))

func burst(pos: Vector3, color: Color, amount := 24, speed := 8.0, life := 0.5, size := 0.12, gravity := -6.0) -> void:
	var p = CPUParticles3D.new(); p.one_shot = true; p.emitting = true; p.amount = amount; p.lifetime = life; p.explosiveness = 1.0
	p.direction = Vector3.UP; p.spread = 180.0; p.initial_velocity_min = speed * 0.3; p.initial_velocity_max = speed; p.gravity = Vector3(0, gravity, 0)
	p.damping_min = 2.0; p.damping_max = 4.0; p.scale_amount_min = 0.5; p.scale_amount_max = 1.2
	var q = QuadMesh.new(); q.size = Vector2(size, size); p.mesh = q; p.material_override = spark_mat
	var grad = Gradient.new(); grad.set_color(0, Color(color.r * 3, color.g * 3, color.b * 3, 1)); grad.set_color(1, Color(color.r, color.g, color.b, 0)); p.color_ramp = grad
	p.position = pos; _add(p, life + 0.2, func(_u): pass)

func shock(pos: Vector3, color: Color, r := 6.0, dur := 0.5) -> void:
	var mi = MeshInstance3D.new(); var tm = TorusMesh.new(); tm.inner_radius = 0.9; tm.outer_radius = 1.0; tm.rings = 48; mi.mesh = tm
	var m = StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = color * 3.0; mi.material_override = m; mi.position = pos + Vector3(0, 0.15, 0); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add(mi, dur, func(u): var s = 0.5 + u * r; mi.scale = Vector3(s, 0.3, s); m.albedo_color.a = 1.0 - u)

func sphere(pos: Vector3, color: Color, r := 4.0, dur := 0.4) -> void:
	var mi = MeshInstance3D.new(); var sm = SphereMesh.new(); sm.radius = 1.0; sm.height = 2.0; mi.mesh = sm
	var m = StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.albedo_color = color * 2.0
	mi.material_override = m; mi.position = pos; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add(mi, dur, func(u): var s = 0.3 + sqrt(u) * r; mi.scale = Vector3.ONE * s; m.albedo_color.a = (1.0 - u) * 0.8)

func pillar(pos: Vector3, color: Color, h := 30.0, r := 2.5, dur := 1.0) -> void:
	var mi = MeshInstance3D.new(); var cm = CylinderMesh.new(); cm.top_radius = r; cm.bottom_radius = r; cm.height = h; cm.cap_top = false; cm.cap_bottom = false; mi.mesh = cm
	var m = StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.albedo_color = color * 2.5
	mi.material_override = m; mi.position = pos + Vector3(0, h * 0.5, 0)
	_add(mi, dur, func(u): var s = u / 0.2 if u < 0.2 else 1.0 - (u - 0.2) * 0.6; mi.scale = Vector3(s, 1, s); m.albedo_color.a = 1.0 - u)

func bolt(a: Vector3, b: Vector3, color := Color(1, 0.88, 0.3), dur := 0.15) -> void:
	var im = ImmediateMesh.new(); im.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
	for i in 11:
		var p = a.lerp(b, i / 10.0)
		if i > 0 and i < 10: p += Vector3(randf_range(-0.5, 0.5), randf_range(-0.5, 0.5), randf_range(-0.5, 0.5))
		im.surface_add_vertex(p)
	im.surface_end()
	var mi = MeshInstance3D.new(); mi.mesh = im
	var m = StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = color * 4.0; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = m
	_add(mi, dur, func(u): m.albedo_color.a = 1.0 - u)

func flash(pos: Vector3, color: Color, energy := 6.0, dur := 0.12) -> void:
	var l = OmniLight3D.new(); l.light_color = color; l.omni_range = 9.0; l.light_energy = energy; l.position = pos
	_add(l, dur, func(u): l.light_energy = energy * (1.0 - u))

func telegraph(pos: Vector3, r: float, dur: float, arc_deg := 360.0, yaw := 0.0) -> Node3D:
	var mi = MeshInstance3D.new()
	mi.mesh = _arc_mesh(0.0, r, deg_to_rad(arc_deg), 48)
	var m = StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(1.0, 0.15, 0.2, 0.25); m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.no_depth_test = false
	mi.material_override = m; mi.position = pos + Vector3(0, 0.15, 0); mi.rotation.y = yaw; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var inner = MeshInstance3D.new(); inner.mesh = mi.mesh; var m2 = m.duplicate(); m2.albedo_color = Color(1.0, 0.3, 0.2, 0.35); inner.material_override = m2; mi.add_child(inner); inner.position.y = 0.01
	_add(mi, dur, func(u): inner.scale = Vector3(u, 1, u))
	return mi

func number(pos: Vector3, value: int, color: Color, crit := false, text := "") -> void:
	var l = Label3D.new(); l.text = text if text != "" else str(value); l.modulate = color; l.outline_modulate = Color(0, 0, 0, 0.9)
	l.font_size = 72 if crit else 52; l.outline_size = 14; l.pixel_size = 0.004; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.no_depth_test = true; l.fixed_size = false
	l.position = pos + Vector3(randf_range(-0.4, 0.4), 0.2, randf_range(-0.4, 0.4)); l.render_priority = 10
	var start = l.position
	_add(l, 0.9 if not crit else 1.1, func(u): l.position = start + Vector3(0, u * 1.3, 0); l.modulate.a = 1.0 if u < 0.7 else (1.0 - u) / 0.3; var s = 1.6 - u * 4.0 if u < 0.15 else 1.0; l.scale = Vector3.ONE * s)

func text3d(pos: Vector3, text: String, color: Color) -> void:
	number(pos + Vector3(0, 0.6, 0), 0, color, true, text)
