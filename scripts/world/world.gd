class_name World
extends Node3D
## Owns all static world content and world-level interactables.
var quality = "high"
var sky: SkySystem
var foliage: Foliage
var regions: Regions
var water: MeshInstance3D
var waypoints = []   # {id,name,pos,node}
var rifts = []       # {id,tier,pos,node,active,wave,units}
var chests = []      # {id,pos,node}

func build(q: String, progress: Callable) -> void:
	quality = q
	progress.call(0.05, "Arazi oluşturuluyor...")
	Terrain.generate()
	var terrain = Terrain.new(); terrain.name = "Terrain"; add_child(terrain); terrain.build(q)
	progress.call(0.25, "Gökyüzü ve atmosfer...")
	sky = SkySystem.new(); add_child(sky); sky.build(q)
	_build_water()
	progress.call(0.4, "Orman yetiştiriliyor...")
	foliage = Foliage.new(); add_child(foliage); foliage.build(q)
	progress.call(0.6, "Meridyen Karakolu kuruluyor...")
	regions = Regions.new(); add_child(regions)
	regions.build_outpost(self)
	progress.call(0.7, "Neo-Halcyon inşa ediliyor...")
	regions.build_city(self)
	progress.call(0.8, "Argent Sarayı yükseliyor...")
	regions.build_palace(self)
	_build_props()

func _build_water() -> void:
	water = MeshInstance3D.new(); var pm = PlaneMesh.new(); pm.size = Vector2(3000, 3000); pm.subdivide_depth = 60; pm.subdivide_width = 60; water.mesh = pm
	var m = ShaderMaterial.new(); m.shader = load("res://shaders/water.gdshader")
	for k in ["n1", "n2"]:
		var nt = NoiseTexture2D.new(); nt.width = 512; nt.height = 512; nt.seamless = true; nt.as_normal_map = true; nt.bump_strength = 6.0
		var fn = FastNoiseLite.new(); fn.seed = 3 if k == "n1" else 9; fn.frequency = 0.02 if k == "n1" else 0.035; nt.noise = fn
		m.set_shader_parameter(k, nt)
	water.material_override = m; water.position.y = Layout.WATER; water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)

func ground_at(x: float, z: float) -> float: return Terrain.height_at(x, z)

func _glow_mat(c: Color, e := 4.0) -> StandardMaterial3D:
	var m = StandardMaterial3D.new(); m.albedo_color = c; m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = e; return m

func _build_props() -> void:
	for w in Layout.WAYPOINTS:
		var p = Vector3(w.x, Terrain.height_at(w.x, w.z), w.z)
		var n = Node3D.new(); n.position = p; add_child(n)
		Kit.spawn(n, "res://assets/kits/scifi/Column_Astra.gltf", Vector3.ZERO, 0.0, 1.4)
		var ring = MeshInstance3D.new(); var tm = TorusMesh.new(); tm.inner_radius = 1.3; tm.outer_radius = 1.4; ring.mesh = tm; ring.material_override = _glow_mat(Color(0.4, 0.95, 1.0), 5.0); ring.position.y = 2.5; n.add_child(ring)
		var beam = MeshInstance3D.new(); var cm = CylinderMesh.new(); cm.top_radius = 0.15; cm.bottom_radius = 0.15; cm.height = 4.5; beam.mesh = cm; beam.material_override = _glow_mat(Color(0.4, 0.95, 1.0), 3.0); beam.position.y = 2.2; n.add_child(beam)
		waypoints.append({"id": w.id, "name": w.name, "pos": p, "node": n, "ring": ring})
	var rift_mat = ShaderMaterial.new(); rift_mat.shader = load("res://shaders/rift.gdshader")
	for r in Layout.RIFTS:
		var p = Vector3(r.x, Terrain.height_at(r.x, r.z), r.z)
		var n = Node3D.new(); n.position = p; add_child(n)
		for k in 2:
			var q = MeshInstance3D.new(); var qm = QuadMesh.new(); qm.size = Vector2(8, 10); q.mesh = qm; q.material_override = rift_mat; q.position.y = 5.0; q.rotation.y = k * PI * 0.5; n.add_child(q)
		var shard_mat = _glow_mat(Color(0.65, 0.3, 1.0), 3.0)
		for k in 6:
			var s = MeshInstance3D.new(); var sm = PrismMesh.new(); sm.size = Vector3(0.8, 1.6, 0.8); s.mesh = sm; s.material_override = shard_mat
			s.position = Vector3(cos(k) * 4, 1.5 + k * 0.6, sin(k) * 4); n.add_child(s)
		var l = OmniLight3D.new(); l.light_color = Color(0.7, 0.4, 1.0); l.omni_range = 18; l.light_energy = 3; l.position.y = 5; n.add_child(l)
		rifts.append({"id": r.id, "tier": r.tier, "pos": p, "node": n, "active": false, "wave": 0, "units": []})
	var i = 0
	for c in Layout.CHESTS:
		var p = Vector3(c[0], Terrain.height_at(c[0], c[1]), c[1])
		var n = Kit.spawn(self, "res://assets/kits/essentials/Prop_Chest.gltf", p, i * 1.3, 1.0)
		var g = OmniLight3D.new(); g.light_color = Color(1.0, 0.85, 0.4); g.omni_range = 5; g.light_energy = 1.5; g.position.y = 1.2; n.add_child(g)
		chests.append({"id": "chest%d" % i, "pos": p, "node": n}); i += 1

func update(dt: float, focus: Vector3) -> void:
	sky.update(dt)
	foliage.update_grass(focus)
	regions.update(dt, sky.night)
	water.position.x = snappedf(focus.x, 50.0); water.position.z = snappedf(focus.z, 50.0)
	var t = Time.get_ticks_msec() * 0.001
	for w in waypoints: w.ring.position.y = 2.5 + sin(t * 2.0) * 1.2; w.ring.rotation.x = t
	for r in rifts:
		if r.node.visible: r.node.rotation.y = t * 0.4
