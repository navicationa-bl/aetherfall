class_name Foliage
extends Node3D
## Scatters trees, rocks and bushes across the world (MultiMesh), plus streamed grass cells around the player.
const N := "res://assets/kits/nature/"
const PH := "res://assets/env/models/"
var quality = "high"
var rng = RandomNumberGenerator.new()
var grass_cells = {}
var grass_parent: Node3D
const CELL := 24.0

func _ok_spot(x: float, z: float, min_h := 2.0, max_slope := 0.78) -> bool:
	if Layout.in_city(x, z, 15): return false
	var h = Terrain.height_at(x, z)
	if h < min_h or h > 125: return false
	if Vector2(x - Layout.PALACE.x, z - Layout.PALACE.z).length() < Layout.PALACE.r + 20: return false
	if Vector2(x - Layout.OUTPOST.x, z - Layout.OUTPOST.z).length() < Layout.OUTPOST.r + 8: return false
	return Terrain.normal_at(x, z).y > max_slope

func build(q: String) -> void:
	quality = q; rng.seed = 9001
	var density = 1.0 if q == "high" else (0.6 if q == "medium" else 0.35)
	var kinds = {
		"CommonTree_1": [], "CommonTree_2": [], "CommonTree_3": [], "CommonTree_4": [], "CommonTree_5": [],
		"Pine_1": [], "Pine_2": [], "Pine_3": [], "Pine_4": [], "Pine_5": [],
		"TwistedTree_1": [], "TwistedTree_3": [], "DeadTree_2": [], "DeadTree_4": [],
		"Bush_Common": [], "Bush_Common_Flowers": [], "Fern_1": [], "Rock_Medium_1": [], "Rock_Medium_2": [], "Rock_Medium_3": [],
	}
	var target = int(7000 * density); var tries = 0; var placed = 0
	while placed < target and tries < target * 10:
		tries += 1
		var x = rng.randf_range(-480, 480); var z = rng.randf_range(-480, 480)
		if not _ok_spot(x, z): continue
		var h = Terrain.height_at(x, z)
		var forest = sin(x * 0.011) * cos(z * 0.013) + sin((x + z) * 0.007)
		if forest < -0.3 and rng.randf() < 0.6: continue
		var k: String
		var r = rng.randf()
		if h > 40 or z < -260: k = "Pine_%d" % rng.randi_range(1, 5)
		elif x < -90 and z > 90: k = ["DeadTree_2", "DeadTree_4", "TwistedTree_1", "CommonTree_%d" % rng.randi_range(1, 5)][rng.randi() % 4]
		elif r < 0.45: k = "CommonTree_%d" % rng.randi_range(1, 5)
		elif r < 0.6: k = "Pine_%d" % rng.randi_range(1, 5)
		elif r < 0.64: k = ["TwistedTree_1", "TwistedTree_3"][rng.randi() % 2]
		elif r < 0.85: k = ["Bush_Common", "Bush_Common_Flowers", "Fern_1"][rng.randi() % 3]
		else: k = "Rock_Medium_%d" % rng.randi_range(1, 3)
		var s = rng.randf_range(0.8, 1.5)
		if k.begins_with("Twisted"): s *= 0.7
		var xf = Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), Vector3(x, h - 0.15, z))
		kinds[k].append(xf); placed += 1
		if k.contains("Tree") or k.begins_with("Pine") or k.begins_with("Rock"):
			var body = StaticBody3D.new(); var cs = CollisionShape3D.new()
			var sh = CylinderShape3D.new(); sh.radius = (0.45 if not k.begins_with("Rock") else 1.2) * s; sh.height = 6.0
			cs.shape = sh; body.position = Vector3(x, h + 2.5, z); body.add_child(cs); add_child(body)
	for k in kinds:
		var vis = 420.0 if (k.contains("Tree") or k.begins_with("Pine")) else 140.0
		Kit.multimesh(self, N + k + ".gltf", kinds[k], vis, not k.begins_with("Fern"))
	# big photoreal boulders (Poly Haven)
	var rocks = ["boulder_01", "rock_moss_set_01", "rock_moss_set_02", "namaqualand_boulder_02", "rock_07"]
	for i in int(140 * density):
		var x = rng.randf_range(-470, 470); var z = rng.randf_range(-470, 470)
		if not _ok_spot(x, z, 0.5, 0.6): continue
		var rk: String = rocks[rng.randi() % rocks.size()]
		var s = rng.randf_range(1.5, 4.0)
		var n = Kit.spawn(self, PH + rk + "/" + rk + ".gltf", Vector3(x, Terrain.height_at(x, z) - 0.4, z), rng.randf() * TAU, s)
		for mi in n.find_children("*", "MeshInstance3D", true, false): (mi as MeshInstance3D).visibility_range_end = 380.0
		var body = StaticBody3D.new(); var cs = CollisionShape3D.new(); var sh = SphereShape3D.new(); sh.radius = 0.9 * s; cs.shape = sh; body.add_child(cs); n.add_child(body); body.position.y = 0.4 * s / s
	grass_parent = Node3D.new(); add_child(grass_parent)

## Streams grass/flower cells around a focus point.
func update_grass(focus: Vector3) -> void:
	var radius = 3 if quality == "high" else (2 if quality == "medium" else 1)
	var ci = int(floor(focus.x / CELL)); var cj = int(floor(focus.z / CELL))
	var want = {}
	for di in range(-radius, radius + 1):
		for dj in range(-radius, radius + 1):
			want[Vector2i(ci + di, cj + dj)] = true
	for key in grass_cells.keys():
		if not want.has(key):
			grass_cells[key].queue_free(); grass_cells.erase(key)
	for key in want:
		if grass_cells.has(key): continue
		grass_cells[key] = _make_cell(key)

func _make_cell(key: Vector2i) -> Node3D:
	var cell = Node3D.new(); grass_parent.add_child(cell)
	var r = RandomNumberGenerator.new(); r.seed = hash(key)
	var per = {"Grass_Common_Short": [], "Grass_Wispy_Short": [], "Grass_Common_Tall": [], "Flower_3_Group": [], "Flower_4_Group": [], "Clover_1": [], "Plant_1": []}
	var n = 140 if quality == "high" else (80 if quality == "medium" else 40)
	for i in n:
		var x = (key.x + r.randf()) * CELL; var z = (key.y + r.randf()) * CELL
		if not _ok_spot(x, z, 1.2, 0.82): continue
		var rr = r.randf(); var k: String
		if rr < 0.45: k = "Grass_Common_Short"
		elif rr < 0.75: k = "Grass_Wispy_Short"
		elif rr < 0.85: k = "Grass_Common_Tall"
		elif rr < 0.9: k = "Flower_3_Group"
		elif rr < 0.94: k = "Flower_4_Group"
		elif rr < 0.97: k = "Clover_1"
		else: k = "Plant_1"
		per[k].append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.7, 1.3)), Vector3(x, Terrain.height_at(x, z) - 0.05, z)))
	for k in per: Kit.multimesh(cell, N + k + ".gltf", per[k], 90.0, false)
	return cell
