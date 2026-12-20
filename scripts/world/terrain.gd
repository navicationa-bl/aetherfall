class_name Terrain
extends Node3D
## Heightfield terrain: generated heights (cached grid), chunked meshes with a PBR splat shader, HeightMapShape3D collision.

static var RES = 513          # vertices per side
static var heights = PackedFloat32Array()
static var step = Layout.SIZE / (513 - 1)

static func _ss(a: float, b: float, x: float) -> float:
	var t = clampf((x - a) / (b - a), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _flat_circle(x: float, z: float, cx: float, cz: float, r: float, fall: float) -> float:
	return 1.0 - _ss(r, r + fall, Vector2(x - cx, z - cz).length())

static func _flat_rect(x: float, z: float, cx: float, cz: float, w: float, d: float, fall: float) -> float:
	var dx = maxf(absf(x - cx) - w * 0.5, 0.0); var dz = maxf(absf(z - cz) - d * 0.5, 0.0)
	return 1.0 - _ss(0.0, fall, Vector2(dx, dz).length())

static func generate() -> void:
	var n1 = FastNoiseLite.new(); n1.seed = 20261220; n1.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; n1.frequency = 0.0028; n1.fractal_octaves = 5
	var n2 = FastNoiseLite.new(); n2.seed = 777; n2.frequency = 0.02; n2.fractal_octaves = 3
	var rid = FastNoiseLite.new(); rid.seed = 4242; rid.frequency = 0.005; rid.fractal_type = FastNoiseLite.FRACTAL_RIDGED; rid.fractal_octaves = 5
	heights.resize(RES * RES)
	var road_a = Vector2(-110, -110); var road_b = Vector2(Layout.PALACE.x + 4, Layout.PALACE.z + 70)
	var road_h0 = 14.0
	for j in RES:
		for i in RES:
			var x = -Layout.HALF + i * step; var z = -Layout.HALF + j * step
			var h = n1.get_noise_2d(x, z) * 24.0 + 12.0 + n2.get_noise_2d(x, z) * 2.0
			var mount = clampf(_ss(-250, -470, z) + _ss(-330, -500, x) * 0.6 + _ss(380, 500, z) * 0.35, 0.0, 1.2)
			h += (rid.get_noise_2d(x, z) * 0.5 + 0.5) * 130.0 * mount
			var edge = maxf(absf(x), absf(z))
			var coast = clampf(_ss(420, 505, edge) + _ss(420, 500, x) * 0.9, 0.0, 1.0)
			h = lerpf(h, -16.0, coast)
			h = lerpf(h, -7.0, _flat_circle(x, z, Layout.LAKE.x, Layout.LAKE.z, Layout.LAKE.r * 0.55, Layout.LAKE.r * 0.8))
			h = lerpf(h, Layout.OUTPOST.h, _flat_circle(x, z, Layout.OUTPOST.x, Layout.OUTPOST.z, Layout.OUTPOST.r, 60))
			h = lerpf(h, Layout.CITY.h, _flat_rect(x, z, Layout.CITY.x, Layout.CITY.z, Layout.CITY.w, Layout.CITY.d, 50))
			h = lerpf(h, Layout.PALACE.h, _flat_circle(x, z, Layout.PALACE.x, Layout.PALACE.z, Layout.PALACE.r, 140))
			# grand road up to the palace
			var p = Vector2(x, z); var ab = road_b - road_a
			var t_raw = (p - road_a).dot(ab) / ab.length_squared(); var t = clampf(t_raw, 0.0, 1.0)
			var dr = p.distance_to(road_a + ab * t)
			var rh = lerpf(road_h0, Layout.PALACE.h, _ss(0.0, 1.0, t))
			h = lerpf(h, rh, (1.0 - _ss(7.0, 18.0, dr)) * _ss(-0.05, 0.05, t_raw))
			heights[j * RES + i] = h

static func height_at(x: float, z: float) -> float:
	if heights.is_empty(): return 0.0
	var fx = clampf((x + Layout.HALF) / step, 0.0, RES - 1.001); var fz = clampf((z + Layout.HALF) / step, 0.0, RES - 1.001)
	var i = int(fx); var j = int(fz); var u = fx - i; var v = fz - j
	var a = heights[j * RES + i]; var b = heights[j * RES + i + 1]; var c = heights[(j + 1) * RES + i]; var d = heights[(j + 1) * RES + i + 1]
	return lerpf(lerpf(a, b, u), lerpf(c, d, u), v)

static func normal_at(x: float, z: float) -> Vector3:
	var e = 1.0
	return Vector3(height_at(x - e, z) - height_at(x + e, z), 2.0 * e, height_at(x, z - e) - height_at(x, z + e)).normalized()

func build(quality: String) -> void:
	var mat = ShaderMaterial.new(); mat.shader = load("res://shaders/terrain.gdshader")
	for k in ["grass", "dirt", "rock", "sand", "snow", "asphalt", "paving"]:
		mat.set_shader_parameter(k + "_alb", load("res://assets/env/tex/%s_diff.jpg" % k))
		mat.set_shader_parameter(k + "_nor", load("res://assets/env/tex/%s_nor.jpg" % k))
	mat.set_shader_parameter("city_rect", Vector4(Layout.CITY.x, Layout.CITY.z, Layout.CITY.w * 0.5 + 6, Layout.CITY.d * 0.5 + 6))
	mat.set_shader_parameter("outpost", Vector3(Layout.OUTPOST.x, Layout.OUTPOST.z, Layout.OUTPOST.r))
	mat.set_shader_parameter("palace", Vector3(Layout.PALACE.x, Layout.PALACE.z, Layout.PALACE.r + 8))
	var chunks = 8; var cells = (RES - 1) / chunks
	var stride = 1 if quality == "high" else 2
	for cj in chunks:
		for ci in chunks:
			var st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var n = cells / stride
			for jj in n + 1:
				for ii in n + 1:
					var i = ci * cells + ii * stride; var j = cj * cells + jj * stride
					var x = -Layout.HALF + i * step; var z = -Layout.HALF + j * step
					st.set_normal(normal_at(x, z)); st.set_uv(Vector2(x, z))
					st.add_vertex(Vector3(x, heights[j * RES + i], z))
			for jj in n:
				for ii in n:
					var a = jj * (n + 1) + ii
					st.add_index(a); st.add_index(a + 1); st.add_index(a + n + 1)
					st.add_index(a + 1); st.add_index(a + n + 2); st.add_index(a + n + 1)
			st.generate_tangents()
			var mi = MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			add_child(mi)
	# collision
	var body = StaticBody3D.new(); body.name = "TerrainBody"; body.collision_layer = 1
	var shape = HeightMapShape3D.new(); shape.map_width = RES; shape.map_depth = RES; shape.map_data = heights
	var cs = CollisionShape3D.new(); cs.shape = shape; cs.scale = Vector3(step, 1, step)
	body.add_child(cs); add_child(body)
