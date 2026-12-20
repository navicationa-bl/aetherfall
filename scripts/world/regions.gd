class_name Regions
extends Node3D
## Builds the three hand-composed regions from kit pieces: Meridian Outpost (sci-fi), Neo-Halcyon (city), Argent Palace (silver citadel).
const SF := "res://assets/kits/scifi/"
const CT := "res://assets/kits/city/"
const ES := "res://assets/kits/essentials/"
const PR := "res://assets/kits/props/"
const PH := "res://assets/env/models/"
var rng = RandomNumberGenerator.new()
var night_lights: Array[Light3D] = []
var emissives: Array[StandardMaterial3D] = []
var spin_nodes: Array[Node3D] = []
var core_node: Node3D
var palace_arena = Vector3.ZERO
var silver_mat: StandardMaterial3D
var marble_mat: StandardMaterial3D

func _place_centered(parent: Node, path: String, target: Vector3, rot: float, scl := Vector3.ONE) -> Node3D:
	var c = Kit.aabb_of(path).get_center(); c.y = 0
	var n: Node3D = Kit.scene(path).instantiate()
	n.basis = Basis(Vector3.UP, rot).scaled(scl)
	n.position = target - n.basis * c
	parent.add_child(n)
	return n

func _box_body(parent: Node, center: Vector3, size: Vector3, rot := 0.0) -> void:
	var b = StaticBody3D.new(); var cs = CollisionShape3D.new(); var s = BoxShape3D.new(); s.size = size; cs.shape = s
	b.position = center; b.rotation.y = rot; b.add_child(cs); parent.add_child(b)

func _emissive(color: Color, energy := 3.0) -> StandardMaterial3D:
	var m = StandardMaterial3D.new(); m.albedo_color = color; m.emission_enabled = true; m.emission = color; m.emission_energy_multiplier = energy
	emissives.append(m); return m

func _override(n: Node, mat: Material) -> void:
	for mi in n.find_children("*", "MeshInstance3D", true, false): (mi as MeshInstance3D).material_override = mat

func _omni(parent: Node, pos: Vector3, color: Color, rng_ := 14.0, energy := 2.0, night_only := true) -> OmniLight3D:
	var l = OmniLight3D.new(); l.position = pos; l.light_color = color; l.omni_range = rng_; l.light_energy = energy; l.shadow_enabled = false
	l.distance_fade_enabled = true; l.distance_fade_begin = 110.0; l.distance_fade_length = 30.0
	parent.add_child(l); if night_only: night_lights.append(l)
	return l

## A modular sci-fi building made of WallAstra segments (4m wide, 3m tall).
func sci_building(parent: Node, center: Vector3, wm: int, dm: int, floors: int, mat: Material = null) -> void:
	var w = wm * 4.0; var d = dm * 4.0
	var g = Node3D.new(); g.position = center; parent.add_child(g)
	var pieces = ["WallAstra_Straight", "WallAstra_Straight_Window", "WallAstra_Straight_Divided", "WallAstra_Straight_Flat_Window"]
	for f in floors:
		var y = f * 3.0
		for i in wm:
			var x = -w * 0.5 + 2.0 + i * 4.0
			var p1: String = pieces[(i + f) % 4] if f > 0 else ("WallAstra_Straight" if i != wm / 2 else "WallAstra_Straight_Window")
			var a = _place_centered(g, SF + p1 + ".gltf", Vector3(x, y, d * 0.5), -PI * 0.5)
			var b = _place_centered(g, SF + pieces[(i + f + 1) % 4] + ".gltf", Vector3(x, y, -d * 0.5), PI * 0.5)
			if mat: _override(a, mat); _override(b, mat)
		for j in dm:
			var z = -d * 0.5 + 2.0 + j * 4.0
			var a = _place_centered(g, SF + pieces[(j + f) % 4] + ".gltf", Vector3(w * 0.5, y, z), PI)
			var b = _place_centered(g, SF + pieces[(j + f + 2) % 4] + ".gltf", Vector3(-w * 0.5, y, z), 0.0)
			if mat: _override(a, mat); _override(b, mat)
	for cx in [-1, 1]:
		for cz in [-1, 1]:
			var col = _place_centered(g, SF + "Column_Large_Straight.gltf", Vector3(cx * w * 0.5, 0, cz * d * 0.5), 0.0, Vector3(1.2, floors * 3.0 / 10.0 + 0.1, 1.2))
			if mat: _override(col, mat)
	# roof plates
	var roof = []
	for i in wm:
		for j in dm:
			roof.append(Transform3D(Basis.IDENTITY, Vector3(-w * 0.5 + 2 + i * 4, floors * 3.0, -d * 0.5 + 2 + j * 4)))
	var rp = Node3D.new(); g.add_child(rp); Kit.multimesh(rp, SF + "Platform_DarkPlates.gltf", roof)
	# glowing band
	var bmat = _emissive(Color(0.3, 0.9, 1.0), 2.5)
	for e in [[Vector3(0, 0, d * 0.5 + 0.35), Vector3(w + 0.8, 0.14, 0.14)], [Vector3(0, 0, -d * 0.5 - 0.35), Vector3(w + 0.8, 0.14, 0.14)], [Vector3(w * 0.5 + 0.35, 0, 0), Vector3(0.14, 0.14, d + 0.8)], [Vector3(-w * 0.5 - 0.35, 0, 0), Vector3(0.14, 0.14, d + 0.8)]]:
		for f2 in floors:
			var band = MeshInstance3D.new(); var bm = BoxMesh.new(); bm.size = e[1]; band.mesh = bm; band.material_override = bmat
			band.position = e[0] + Vector3(0, f2 * 3.0 + 2.9, 0); g.add_child(band)
	_box_body(g, Vector3(0, floors * 1.5, 0), Vector3(w + 1.0, floors * 3.0, d + 1.0))

func build_outpost(parent: Node) -> void:
	rng.seed = 11
	var O = Layout.OUTPOST; var y: float = O.h
	var root = Node3D.new(); root.name = "Outpost"; root.position = Vector3(O.x, 0, O.z); parent.add_child(root)
	# plaza + factory field floor
	var tiles = []
	for i in range(-12, 13):
		for j in range(-9, 22):
			if j < 8 and Vector2(i, j - 1).length() > 10.5: continue
			tiles.append(Transform3D(Basis.IDENTITY, Vector3(i * 4.0, y + 0.03, j * 4.0)))
	var floor_node = Node3D.new(); root.add_child(floor_node)
	Kit.multimesh(floor_node, SF + "Platform_Simple.gltf", tiles, 0.0, false)
	var floor_mat := StandardMaterial3D.new(); floor_mat.albedo_texture = load("res://assets/env/tex/concrete_diff.jpg"); floor_mat.normal_enabled = true; floor_mat.normal_texture = load("res://assets/env/tex/concrete_nor.jpg")
	floor_mat.uv1_triplanar = true; floor_mat.uv1_world_triplanar = true; floor_mat.uv1_scale = Vector3(0.12, 0.12, 0.12); floor_mat.albedo_color = Color(0.62, 0.64, 0.68); floor_mat.roughness = 0.8; floor_mat.metallic = 0.2
	for c in floor_node.get_children(): (c as GeometryInstance3D).material_override = floor_mat
	# HQ and hangars
	sci_building(root, Vector3(0, y, -22), 6, 3, 3)
	sci_building(root, Vector3(-34, y, -10), 4, 4, 2)
	sci_building(root, Vector3(34, y, -14), 3, 5, 2)
	sci_building(root, Vector3(-40, y, 22), 2, 3, 4)
	var dish = Kit.spawn(root, ES + "Prop_SatelliteDish.gltf", Vector3(6, y + 9, -22), 0.6, 1.6)
	# protocol core (power source for factory)
	core_node = Node3D.new(); core_node.position = Vector3(0, y, 26); root.add_child(core_node)
	var base = _place_centered(core_node, SF + "Platform_Round1.gltf", Vector3.ZERO, 0.0)
	for k in 4:
		var c = _place_centered(core_node, SF + "Column_Pipes.gltf", Vector3(cos(k * PI * 0.5) * 2.4, 0, sin(k * PI * 0.5) * 2.4), k * PI * 0.5)
	var pillar = MeshInstance3D.new(); var cm = CylinderMesh.new(); cm.top_radius = 0.8; cm.bottom_radius = 0.8; cm.height = 6.0; pillar.mesh = cm
	pillar.material_override = _emissive(Color(0.3, 0.95, 1.0), 5.0); pillar.position.y = 3.0; core_node.add_child(pillar)
	for k in 3:
		var ring = MeshInstance3D.new(); var tm = TorusMesh.new(); tm.inner_radius = 1.9 + k * 0.6; tm.outer_radius = 2.0 + k * 0.6; ring.mesh = tm
		ring.material_override = _emissive(Color(1.0, 0.78, 0.2) if k == 1 else Color(0.3, 0.95, 1.0), 4.0); ring.position.y = 3.0 + k * 0.8; ring.rotation.x = 0.3 * k
		core_node.add_child(ring); spin_nodes.append(ring)
	_omni(core_node, Vector3(0, 4, 0), Color(0.4, 0.9, 1.0), 26.0, 3.0, false)
	_box_body(core_node, Vector3(0, 3, 0), Vector3(5, 6, 5))
	# props
	var props = ["Prop_Crate_Large", "Prop_Crate_Tarp", "Prop_Crate_Tarp_Large", "Prop_Barrel1", "Prop_Barrel2_Closed", "Prop_Locker", "Prop_Crate"]
	for spot in [Vector3(-22, 0, -30), Vector3(22, 0, -34), Vector3(-28, 0, 8), Vector3(26, 0, 6), Vector3(-14, 0, -40), Vector3(46, 0, 10), Vector3(-50, 0, -20)]:
		for k in 3:
			var p: String = props[rng.randi() % props.size()]
			Kit.spawn(root, ES + p + ".gltf", Vector3(spot.x + rng.randf_range(-3, 3), y, spot.z + rng.randf_range(-3, 3)), rng.randf() * TAU, 1.0, "box")
	# landing pad + flood lights
	var pad = _place_centered(root, SF + "Platform_Round1.gltf", Vector3(40, y + 0.05, -40), 0.0, Vector3(2.2, 1, 2.2))
	for a in 6:
		var p = Vector3(cos(a * TAU / 6) * 62, 0, sin(a * TAU / 6) * 62)
		var fl = Kit.spawn(root, SF + "Column_Round.gltf", Vector3(p.x, Terrain.height_at(O.x + p.x, O.z + p.z), p.z), 0.0, 1.4)
		var lamp = MeshInstance3D.new(); var lb = BoxMesh.new(); lb.size = Vector3(1.6, 0.4, 0.8); lamp.mesh = lb; lamp.material_override = _emissive(Color(1, 0.95, 0.8), 4.0); lamp.position = Vector3(p.x, Terrain.height_at(O.x + p.x, O.z + p.z) + 7.2, p.z); root.add_child(lamp)
		_omni(root, p + Vector3(0, Terrain.height_at(O.x + p.x, O.z + p.z) + 7, 0), Color(1.0, 0.92, 0.75), 30.0, 3.0)
	# perimeter barriers
	for a in 48:
		var ang = a * TAU / 48.0
		if (a > 10 and a < 14) or (a > 34 and a < 38): continue # gates
		var r: float = O.r - 4.0
		var px = cos(ang) * r; var pz = sin(ang) * r
		var h = Terrain.height_at(O.x + px, O.z + pz)
		Kit.spawn(root, PH + "concrete_road_barrier/concrete_road_barrier.gltf", Vector3(px, h, pz), -ang, 2.2, "box")
	for p in [Vector3(-10, 0, -8), Vector3(10, 0, -8), Vector3(-16, 0, 14), Vector3(16, 0, 14)]:
		var lp = _place_centered(root, SF + "Prop_Light_Floor.gltf", Vector3(p.x, y, p.z), 0)
		_omni(root, Vector3(p.x, y + 1.5, p.z), Color(0.5, 0.9, 1.0), 9.0, 1.5)

func build_city(parent: Node) -> void:
	rng.seed = 31337
	var C = Layout.CITY; var y: float = C.h
	var root = Node3D.new(); root.name = "City"; root.position = Vector3(C.x, y, C.z); parent.add_child(root)
	var pitch = 48.0
	var nx = int(C.w / pitch); var nz = int(C.d / pitch)
	var x0 = -nx * pitch * 0.5; var z0 = -nz * pitch * 0.5
	var inters = []; var streets_ns = []; var streets_ew = []
	var seg_scale = (pitch - 24.7) / 18.0
	for i in nx + 1:
		for j in nz + 1:
			var p = Vector3(x0 + i * pitch, 0.02, z0 + j * pitch)
			inters.append(Transform3D(Basis.IDENTITY, p))
			if j < nz: streets_ns.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1, 1, seg_scale)), p + Vector3(0, 0, pitch * 0.5)))
			if i < nx: streets_ew.append(Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3(1, 1, seg_scale)), p + Vector3(pitch * 0.5, 0, 0)))
	# lane markings
	var lane = StandardMaterial3D.new(); lane.albedo_color = Color(0.92, 0.88, 0.7); lane.roughness = 0.6
	for i in nx + 1:
		for k in int(nz * pitch / 6.0):
			var dash = MeshInstance3D.new(); var bm = BoxMesh.new(); bm.size = Vector3(0.25, 0.04, 3.0); dash.mesh = bm; dash.material_override = lane
			dash.position = Vector3(x0 + i * pitch, 0.04, z0 + k * 6.0 + 1.5); root.add_child(dash)
	for j in nz + 1:
		for k in int(nx * pitch / 6.0):
			var dash = MeshInstance3D.new(); var bm = BoxMesh.new(); bm.size = Vector3(3.0, 0.04, 0.25); dash.mesh = bm; dash.material_override = lane
			dash.position = Vector3(x0 + k * 6.0 + 1.5, 0.04, z0 + j * pitch); root.add_child(dash)
	var blds = ["Building_Large_2", "Building_Medium_2_001", "Building_Small_1"]
	var plaza = Vector2i(nx / 2 - 1, nz / 2)
	var block_floor = StandardMaterial3D.new(); block_floor.albedo_texture = load("res://assets/env/tex/concrete_diff.jpg"); block_floor.normal_enabled = true; block_floor.normal_texture = load("res://assets/env/tex/concrete_nor.jpg"); block_floor.uv1_scale = Vector3(8, 8, 8); block_floor.uv1_world_triplanar = true; block_floor.uv1_triplanar = true; block_floor.uv1_scale = Vector3(0.25, 0.25, 0.25)
	for i in nx:
		for j in nz:
			var c = Vector3(x0 + (i + 0.5) * pitch, 0, z0 + (j + 0.5) * pitch)
			var fl = MeshInstance3D.new(); var pm = BoxMesh.new(); pm.size = Vector3(pitch - 24, 0.3, pitch - 24); fl.mesh = pm; fl.material_override = block_floor; fl.position = c + Vector3(0, 0.12, 0); root.add_child(fl)
			if Vector2i(i, j) == plaza: _build_plaza(root, c); continue
			var lots = [Vector3(-7, 0, -7), Vector3(7, 0, 7)] if rng.randf() < 0.5 else [Vector3(0, 0, 0)]
			for lot in lots:
				var b: String = blds[rng.randi() % 3] if lots.size() == 1 else blds[1 + rng.randi() % 2]
				var sy = rng.randf_range(1.0, 1.9) if lots.size() == 1 else rng.randf_range(0.9, 1.3)
				var sxz = 1.0 if lots.size() == 1 else 0.62
				var rot = (rng.randi() % 4) * PI * 0.5
				var n = _place_centered(root, CT + b + ".gltf", c + lot, rot, Vector3(sxz, sy * sxz, sxz))
				_light_windows(n)
				var bb = Kit.aabb_of(CT + b + ".gltf")
				var size = Vector3(bb.size.x * sxz, bb.size.y * sy * sxz, bb.size.z * sxz)
				if int(round(rot / (PI * 0.5))) % 2 == 1: size = Vector3(size.z, size.y, size.x)
				_box_body(root, c + lot + Vector3(0, size.y * 0.5, 0), size)
				# rooftop neon sign
				if rng.randf() < 0.55: _neon(root, c + lot + Vector3(0, size.y + 1.4, 0), rot)
	# street lamps + props along avenues
	for i in nx + 1:
		for k in range(1, nz * 4):
			var z = z0 + k * pitch / 4.0
			if fmod(k, 4.0) == 0: continue
			var x = x0 + i * pitch + 11.5
			Kit.spawn(root, PH + "street_lamp_01/street_lamp_01.gltf", Vector3(x, 0.15, z), PI, 1.0)
			if k % 2 == 0: _omni(root, Vector3(x - 1.5, 5.5, z), Color(1.0, 0.85, 0.6), 18.0, 3.0)
	for k in 60:
		var p = Vector3(rng.randf_range(x0, -x0), 0.2, rng.randf_range(z0, -z0))
		var pr: String = ["Prop_Planter_Single", "Prop_Bollard", "Prop_ACUnit"][rng.randi() % 3]
		Kit.spawn(root, CT + pr + ".gltf", p, rng.randf() * TAU)

var window_mats = {}
## Makes the lit-interior window textures glow at night.
func _light_windows(n: Node) -> void:
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m = mi as MeshInstance3D
		for si in m.mesh.get_surface_count():
			var mat = m.mesh.surface_get_material(si)
			if mat is StandardMaterial3D and mat.albedo_texture and mat.albedo_texture.resource_path.contains("lit_interior"):
				if not window_mats.has(mat):
					var nm: StandardMaterial3D = mat.duplicate(); nm.emission_enabled = true; nm.emission_texture = mat.albedo_texture; nm.emission = Color(1, 0.9, 0.75); nm.emission_energy_multiplier = 2.0
					window_mats[mat] = nm; emissives.append(nm)
				m.set_surface_override_material(si, window_mats[mat])

func _neon(parent: Node, pos: Vector3, rot: float) -> void:
	var words = [["HALCYON", Color(1.0, 0.3, 0.85)], ["AETHER·NET", Color(0.3, 0.97, 1.0)], ["NOODLE 24", Color(1.0, 0.7, 0.3)], ["ARGENT BANK", Color(0.8, 0.85, 1.0)], ["VOLT", Color(0.5, 1.0, 0.4)], ["RIFT CAFE", Color(1.0, 0.35, 0.35)], ["MERIDIAN", Color(0.35, 0.7, 1.0)]]
	var w: Array = words[rng.randi() % words.size()]
	var t = MeshInstance3D.new(); var tm = TextMesh.new(); tm.text = w[0]; tm.font_size = 64; tm.pixel_size = 0.04; tm.depth = 0.15; t.mesh = tm
	var nm = _emissive(w[1], 6.0); nm.cull_mode = BaseMaterial3D.CULL_BACK; t.material_override = nm; t.position = pos; t.rotation.y = rot
	parent.add_child(t)

func _build_plaza(root: Node, c: Vector3) -> void:
	var spire = Node3D.new(); spire.position = c; root.add_child(spire)
	var base = _place_centered(spire, SF + "Platform_Round1.gltf", Vector3(0, 0.3, 0), 0.0, Vector3(3, 1, 3))
	var crystal = MeshInstance3D.new(); var pr = CylinderMesh.new(); pr.top_radius = 0.0; pr.bottom_radius = 2.6; pr.height = 7.0; pr.radial_segments = 6; crystal.mesh = pr
	var cm = _emissive(Color(0.55, 0.35, 1.0), 4.0); cm.metallic = 0.3; cm.roughness = 0.1; crystal.material_override = cm
	crystal.position.y = 16; spire.add_child(crystal); spin_nodes.append(crystal)
	var crystal2 = crystal.duplicate(); crystal2.rotation.x = PI; crystal2.position.y = 9.0; spire.add_child(crystal2); spin_nodes.append(crystal2)
	for k in 3:
		var ring = MeshInstance3D.new(); var tm = TorusMesh.new(); tm.inner_radius = 6.0 + k * 2.2; tm.outer_radius = 6.15 + k * 2.2; tm.rings = 64; ring.mesh = tm
		ring.material_override = _emissive(Color(1.0, 0.3, 0.85) if k != 1 else Color(0.3, 0.97, 1.0), 5.0)
		ring.position.y = 13.0; ring.rotation = Vector3(0.4 * k + 0.2, 0, 0.3); spire.add_child(ring); spin_nodes.append(ring)
	_omni(spire, Vector3(0, 12, 0), Color(0.6, 0.4, 1.0), 40.0, 4.0, false)
	_box_body(spire, Vector3(0, 1, 0), Vector3(8, 2, 8))

func build_palace(parent: Node) -> void:
	rng.seed = 77
	var P = Layout.PALACE; var y: float = P.h
	var root = Node3D.new(); root.name = "Palace"; root.position = Vector3(P.x, y, P.z); parent.add_child(root)
	silver_mat = StandardMaterial3D.new(); silver_mat.albedo_color = Color(0.86, 0.88, 0.94); silver_mat.metallic = 0.9; silver_mat.roughness = 0.22
	marble_mat = StandardMaterial3D.new(); marble_mat.albedo_texture = load("res://assets/env/tex/marble_diff.jpg"); marble_mat.normal_enabled = true; marble_mat.normal_texture = load("res://assets/env/tex/marble_nor.jpg")
	marble_mat.uv1_triplanar = true; marble_mat.uv1_world_triplanar = true; marble_mat.uv1_scale = Vector3(0.15, 0.15, 0.15); marble_mat.roughness = 0.18; marble_mat.metallic = 0.1
	# courtyard floor tiles
	var tiles = []
	for i in range(-9, 10):
		for j in range(-8, 12):
			tiles.append(Transform3D(Basis.IDENTITY, Vector3(i * 4.0, 0.04, j * 4.0)))
	var fn = Node3D.new(); root.add_child(fn); Kit.multimesh(fn, SF + "Platform_Squares.gltf", tiles, 0.0, false)
	# keep (main hall) - tall silver/marble building
	sci_building(root, Vector3(0, 0, -22), 7, 4, 6, marble_mat)
	sci_building(root, Vector3(0, 18, -22), 4, 3, 3, silver_mat)
	var spire = MeshInstance3D.new(); var sm = CylinderMesh.new(); sm.top_radius = 0.0; sm.bottom_radius = 7.0; sm.height = 18.0; sm.radial_segments = 8; spire.mesh = sm; spire.material_override = silver_mat
	spire.position = Vector3(0, 36.0, -22); root.add_child(spire)
	# corner towers
	for t in [Vector3(-34, 0, -34), Vector3(34, 0, -34), Vector3(-34, 0, 40), Vector3(34, 0, 40)]:
		for k in 3:
			var col = _place_centered(root, SF + "Column_Hollow.gltf", t + Vector3(0, k * 10.0, 0), 0.0, Vector3(4, 2, 4))
			_override(col, marble_mat if k % 2 == 0 else silver_mat)
		var cone = MeshInstance3D.new(); var cn = CylinderMesh.new(); cn.top_radius = 0.0; cn.bottom_radius = 3.2; cn.height = 10.0; cone.mesh = cn; cone.material_override = silver_mat
		cone.position = t + Vector3(0, 35, 0); root.add_child(cone)
		var gem = MeshInstance3D.new(); var gm = SphereMesh.new(); gm.radius = 0.9; gm.height = 1.8; gem.mesh = gm; gem.material_override = _emissive(Color(1.0, 0.3, 0.45), 6.0)
		gem.position = t + Vector3(0, 41, 0); root.add_child(gem)
		_box_body(root, t + Vector3(0, 15, 0), Vector3(5, 30, 5))
		_omni(root, t + Vector3(0, 32, 0), Color(1.0, 0.4, 0.55), 22.0, 2.0)
	# curtain walls (with front gate gap)
	for side in [[Vector3(-36, 0, 3), 0.0, 18], [Vector3(36, 0, 3), PI, 18]]:
		for k in side[2]:
			for f in 3:
				var wp: Vector3 = side[0] + Vector3(0, f * 3.0, -34 + k * 4.0)
				var a = _place_centered(root, SF + "WallAstra_Straight.gltf", wp, side[1]); _override(a, marble_mat)
		_box_body(root, side[0] + Vector3(0, 4.5, 0), Vector3(2.0, 9.0, 74.0))
	for k in 17:
		if absi(k - 8) <= 1: continue
		for f in 3:
			var a = _place_centered(root, SF + "WallAstra_Straight.gltf", Vector3(-32 + k * 4.0, f * 3.0, 40), -PI * 0.5); _override(a, marble_mat)
	_box_body(root, Vector3(-21, 4.5, 40), Vector3(26, 9, 2)); _box_body(root, Vector3(21, 4.5, 40), Vector3(26, 9, 2))
	Kit.spawn(root, PH + "large_iron_gate/large_iron_gate.gltf", Vector3(0, 0, 40.5), 0.0, 3.2)
	# boss arena sigil
	var sig = MeshInstance3D.new(); var tm = TorusMesh.new(); tm.inner_radius = 17.0; tm.outer_radius = 17.4; tm.rings = 96; sig.mesh = tm
	sig.material_override = _emissive(Color(0.75, 0.5, 1.0), 4.0); sig.scale.y = 0.05; sig.position = Vector3(0, 0.12, 12); root.add_child(sig); spin_nodes.append(sig)
	palace_arena = root.position + Vector3(0, 0, 12)
	# banners, braziers & statues
	for k in 6:
		var x = -18 + k * 7.2
		Kit.spawn(root, PR + "Banner_2.gltf", Vector3(x, 14, -9.6), 0.0, 3.0)
	for p in [Vector3(-12, 0, 30), Vector3(12, 0, 30), Vector3(-20, 0, 0), Vector3(20, 0, 0)]:
		Kit.spawn(root, PH + "stone_fire_pit/stone_fire_pit.gltf", p, 0.0, 1.6)
		var fire = _omni(root, p + Vector3(0, 1.5, 0), Color(1.0, 0.55, 0.25), 14.0, 3.0, false)
		var fl = MeshInstance3D.new(); var sp = SphereMesh.new(); sp.radius = 0.5; sp.height = 1.4; fl.mesh = sp; fl.material_override = _emissive(Color(1.0, 0.55, 0.2), 8.0); fl.position = p + Vector3(0, 0.9, 0); root.add_child(fl)
	# approach stairs statues
	for k in 4:
		for s in [-1, 1]:
			var pos = Vector3(s * 9, 0, 52 + k * 12)
			var h = Terrain.height_at(P.x + pos.x, P.z + pos.z) - y
			var st = _place_centered(root, SF + "Column_Astra.gltf", pos + Vector3(0, h, 0), 0.0, Vector3(2, 2, 2)); _override(st, silver_mat)

func update(dt: float, night: float) -> void:
	for n in spin_nodes: n.rotate_y(dt * 0.5)
	for l in night_lights: l.visible = night > 0.35
	for m in emissives: m.emission_energy_multiplier = lerpf(2.0, 6.0, night)
