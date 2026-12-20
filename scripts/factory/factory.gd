class_name Factory
extends Node3D
## "Meridyen Ağı": grid automation — extractors, conveyors, smelters, assemblers, splitters, pylons (power), depots.
const ITEMS := {
	"aurite_ore": {"name": "Aurit Cevheri", "color": Color(0.89, 0.7, 0.25)}, "ferrium_ore": {"name": "Ferrit Cevheri", "color": Color(0.56, 0.61, 0.69)}, "argentum_ore": {"name": "Argentum Cevheri", "color": Color(0.91, 0.93, 1.0)},
	"aurite_ingot": {"name": "Aurit Külçe", "color": Color(1.0, 0.83, 0.35)}, "ferrium_ingot": {"name": "Ferrit Külçe", "color": Color(0.72, 0.77, 0.85)}, "argentum_ingot": {"name": "Gümüş Külçe", "color": Color(1, 1, 1)},
	"component": {"name": "Mekanik Parça", "color": Color(0.35, 0.71, 1.0)}, "aether_cell": {"name": "Eter Hücresi", "color": Color(0.69, 0.48, 1.0)}, "silver_core": {"name": "Gümüş Çekirdek", "color": Color(1.0, 0.42, 0.84)},
}
const RECIPES := {
	"smelter": [{"in": {"aurite_ore": 1}, "out": "aurite_ingot", "time": 2.0}, {"in": {"ferrium_ore": 1}, "out": "ferrium_ingot", "time": 2.0}, {"in": {"argentum_ore": 1}, "out": "argentum_ingot", "time": 3.0}],
	"assembler": [{"in": {"ferrium_ingot": 2}, "out": "component", "time": 3.0}, {"in": {"aurite_ingot": 1, "component": 1}, "out": "aether_cell", "time": 4.0}, {"in": {"argentum_ingot": 2, "aether_cell": 1}, "out": "silver_core", "time": 6.0}],
}
const BUILDINGS := {
	"extractor": {"name": "Çıkarıcı", "desc": "Cevher yatağına kurulur, cevher üretir.", "cost": {"credits": 40}, "color": Color(0.95, 0.76, 0.19), "power": 1, "unlock": 0},
	"conveyor": {"name": "Konveyör", "desc": "Eşyaları baktığı yöne taşır. [R] ile döndür.", "cost": {"credits": 2}, "color": Color(0.4, 0.42, 0.46), "power": 0, "unlock": 0},
	"smelter": {"name": "Eritici", "desc": "Cevheri külçeye dönüştürür.", "cost": {"credits": 80, "ferrium_ore": 5}, "color": Color(0.85, 0.28, 0.17), "power": 2, "unlock": 0},
	"assembler": {"name": "Montajcı", "desc": "Külçelerden parça ve hücre üretir. Tarifi tıklayarak değiştir.", "cost": {"credits": 160, "ferrium_ingot": 6}, "color": Color(0.35, 0.71, 1.0), "power": 3, "unlock": 1},
	"depot": {"name": "Depo Girişi", "desc": "Gelen eşyaları envantere aktarır.", "cost": {"credits": 30}, "color": Color(0.23, 0.6, 0.35), "power": 0, "unlock": 0},
	"pylon": {"name": "Güç Direği", "desc": "Protokol Çekirdeği'nin gücünü 12m yarıçapa iletir.", "cost": {"credits": 25, "ferrium_ingot": 1}, "color": Color(0.31, 0.89, 1.0), "power": 0, "unlock": 0},
	"splitter": {"name": "Ayırıcı", "desc": "Gelen eşyaları üç yöne sırayla dağıtır.", "cost": {"credits": 10}, "color": Color(0.6, 0.48, 1.0), "power": 0, "unlock": 1},
}
const DIRS := [Vector2i(0, 1), Vector2i(1, 0), Vector2i(0, -1), Vector2i(-1, 0)]
const SF := "res://assets/kits/scifi/"
const ES := "res://assets/kits/essentials/"
var game
var grid = {}
var nodes = {}
var power = []
var produced = {}
var y = 10.06
var item_mm: MultiMeshInstance3D
var ghost: MeshInstance3D
var range_root: Node3D
var selected = "conveyor"
var rot = 0
var demolish = false
var belt_mat: ShaderMaterial

func key(i: int, j: int) -> int: return i * 1000 + j
func to_tile(x: float, z: float) -> Vector2i: return Vector2i(int(floor((x - Layout.FIELD.x0) / 2.0)), int(floor((z - Layout.FIELD.z0) / 2.0)))
func to_world(i: int, j: int) -> Vector3: return Vector3(Layout.FIELD.x0 + i * 2.0 + 1.0, y, Layout.FIELD.z0 + j * 2.0 + 1.0)
func in_field(i: int, j: int) -> bool: return i >= 0 and j >= 0 and i < Layout.FIELD.w and j < Layout.FIELD.h

func build() -> void:
	y = Layout.OUTPOST.h + 0.06
	power = [{"x": 0.0, "z": 26.0, "r": 24.0}]
	belt_mat = ShaderMaterial.new(); belt_mat.shader = load("res://shaders/belt.gdshader")
	var ore_col = {"aurite": Color(0.89, 0.7, 0.25), "ferrium": Color(0.56, 0.61, 0.69), "argentum": Color(0.91, 0.93, 1.0)}
	for o in Layout.ORE_NODES:
		var t = to_tile(o[0], o[1])
		for dx in range(-1, 2):
			for dz in range(-1, 2):
				if absi(dx) + absi(dz) > 1 and randf() < 0.5: continue
				nodes[key(t.x + dx, t.y + dz)] = o[2]
				var w = to_world(t.x + dx, t.y + dz)
				var col: Color = ore_col[o[2]]
				var m = StandardMaterial3D.new(); m.albedo_color = col; m.metallic = 0.8; m.roughness = 0.25; m.emission_enabled = true; m.emission = col; m.emission_energy_multiplier = 0.8
				for k in 3:
					var cr = MeshInstance3D.new(); var pm = PrismMesh.new(); pm.size = Vector3(0.35, randf_range(0.5, 1.1), 0.35); cr.mesh = pm; cr.material_override = m
					cr.position = w + Vector3(randf_range(-0.6, 0.6), 0.3, randf_range(-0.6, 0.6)); cr.rotation = Vector3(randf_range(-0.4, 0.4), randf() * TAU, randf_range(-0.4, 0.4)); add_child(cr)
				var plate = MeshInstance3D.new(); var qm = PlaneMesh.new(); qm.size = Vector2(1.9, 1.9); plate.mesh = qm
				var pmat = StandardMaterial3D.new(); pmat.albedo_color = Color(col, 0.25); pmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				plate.material_override = pmat; plate.position = w + Vector3(0, 0.02, 0); add_child(plate)
	item_mm = MultiMeshInstance3D.new(); var mm = MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true
	var bm = BoxMesh.new(); bm.size = Vector3(0.5, 0.5, 0.5); mm.mesh = bm; mm.instance_count = 3000; mm.visible_instance_count = 0
	var im = StandardMaterial3D.new(); im.vertex_color_use_as_albedo = true; im.metallic = 0.5; im.roughness = 0.35; im.emission_enabled = true; im.emission = Color(0.1, 0.1, 0.1)
	bm.material = im; item_mm.multimesh = mm; add_child(item_mm)
	ghost = MeshInstance3D.new(); var gb = BoxMesh.new(); gb.size = Vector3(1.9, 1.2, 1.9); ghost.mesh = gb
	var gm = StandardMaterial3D.new(); gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; gm.albedo_color = Color(0.3, 0.9, 1, 0.4); gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; ghost.material_override = gm
	var arrow = MeshInstance3D.new(); var am = PrismMesh.new(); am.size = Vector3(0.7, 0.8, 0.2); arrow.mesh = am; arrow.material_override = gm; arrow.rotation.x = -PI * 0.5; arrow.position = Vector3(0, 0.8, 0.5); ghost.add_child(arrow)
	ghost.visible = false; add_child(ghost)
	range_root = Node3D.new(); range_root.visible = false; add_child(range_root)
	_add_range(0, 26, 24)

func _add_range(x: float, z: float, r: float) -> void:
	var mi = MeshInstance3D.new(); var cm = CylinderMesh.new(); cm.top_radius = r; cm.bottom_radius = r; cm.height = 0.05; mi.mesh = cm
	var m = StandardMaterial3D.new(); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(0.3, 0.9, 1, 0.08); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mi.material_override = m; mi.position = Vector3(x, y + 0.05, z); range_root.add_child(mi)

func powered(x: float, z: float) -> bool:
	for s in power: if Vector2(x - s.x, z - s.z).length() <= s.r: return true
	return false

func can_afford(cost: Dictionary) -> bool:
	for k in cost:
		var have: int = game.credits if k == "credits" else int(game.inventory.get(k, 0))
		if have < cost[k]: return false
	return true

func pay(cost: Dictionary, sign := 1.0) -> void:
	for k in cost:
		if k == "credits": game.credits -= int(cost[k] * sign)
		else: game.inventory[k] = int(game.inventory.get(k, 0) - cost[k] * sign)

func _visual(type: String, r: int) -> Node3D:
	var g = Node3D.new(); var B: Dictionary = BUILDINGS[type]
	var accent = StandardMaterial3D.new(); accent.albedo_color = B.color; accent.emission_enabled = true; accent.emission = B.color; accent.emission_energy_multiplier = 1.5
	match type:
		"conveyor":
			var base = MeshInstance3D.new(); var bm = BoxMesh.new(); bm.size = Vector3(1.9, 0.25, 1.95); base.mesh = bm; base.position.y = 0.12
			var bmat = StandardMaterial3D.new(); bmat.albedo_color = Color(0.22, 0.24, 0.28); bmat.metallic = 0.7; bmat.roughness = 0.4; base.material_override = bmat; g.add_child(base)
			var belt = MeshInstance3D.new(); var pm = PlaneMesh.new(); pm.size = Vector2(1.4, 2.0); belt.mesh = pm; belt.material_override = belt_mat; belt.position.y = 0.26; belt.rotation.y = PI; g.add_child(belt)
		"extractor":
			Kit.spawn(g, ES + "Prop_Crate.gltf", Vector3.ZERO, 0.0, 1.1)
			var col = Kit.spawn(g, SF + "Column_Pipes.gltf", Vector3(0, 1.4, 0), 0.0, 0.5)
			var fan = Kit.spawn(g, SF + "Prop_Fan_Small.gltf", Vector3(0, 3.9, 0), 0.0, 0.8); g.set_meta("spin", fan)
			var nozzle = MeshInstance3D.new(); var cm = CylinderMesh.new(); cm.top_radius = 0.2; cm.bottom_radius = 0.2; cm.height = 0.5; nozzle.mesh = cm; nozzle.material_override = accent; nozzle.position = Vector3(0, 0.6, 0.9); nozzle.rotation.x = PI * 0.5; g.add_child(nozzle)
		"smelter":
			Kit.spawn(g, ES + "Prop_Crate_Tarp.gltf", Vector3.ZERO, 0.0, 1.05)
			Kit.spawn(g, ES + "Prop_Barrel2_Open.gltf", Vector3(0.4, 1.5, -0.3), 0.0, 1.2)
			var glow = MeshInstance3D.new(); var bm = BoxMesh.new(); bm.size = Vector3(1.0, 0.45, 0.06); glow.mesh = bm
			var gm = StandardMaterial3D.new(); gm.albedo_color = Color(1, 0.45, 0.2); gm.emission_enabled = true; gm.emission = Color(1, 0.45, 0.2); gm.emission_energy_multiplier = 3.0; glow.material_override = gm
			glow.position = Vector3(0, 0.8, 0.9); g.add_child(glow); g.set_meta("glow", gm)
		"assembler":
			Kit.spawn(g, ES + "Prop_Desk_Small.gltf", Vector3.ZERO, 0.0, 0.9)
			Kit.spawn(g, SF + "Prop_Computer.gltf", Vector3(0, 0.8, -0.4), 0.0, 0.8)
			var arm = Kit.spawn(g, SF + "Prop_ItemHolder.gltf", Vector3(0, 0.85, 0.2), 0.0, 0.9); g.set_meta("spin", arm)
		"depot":
			Kit.spawn(g, ES + "Prop_Chest.gltf", Vector3.ZERO, 0.0, 1.0)
			var ring = MeshInstance3D.new(); var tm = TorusMesh.new(); tm.inner_radius = 0.5; tm.outer_radius = 0.58; ring.mesh = tm; ring.material_override = accent; ring.position.y = 1.2; g.add_child(ring)
		"pylon":
			Kit.spawn(g, SF + "Column_Round.gltf", Vector3.ZERO, 0.0, 0.7)
			var orb = MeshInstance3D.new(); var pm = PrismMesh.new(); pm.size = Vector3(0.5, 0.7, 0.5); orb.mesh = pm; orb.material_override = accent; orb.position.y = 4.0; g.add_child(orb); g.set_meta("spin", orb)
			var l = OmniLight3D.new(); l.light_color = B.color; l.omni_range = 6; l.light_energy = 1.2; l.position.y = 4; g.add_child(l)
		"splitter":
			var base = MeshInstance3D.new(); var bm = BoxMesh.new(); bm.size = Vector3(1.9, 0.4, 1.9); base.mesh = bm; base.position.y = 0.2; base.material_override = accent; g.add_child(base)
			Kit.spawn(g, SF + "Prop_Clamp.gltf", Vector3(0, 0.4, 0), 0.0, 2.0)
	g.rotation.y = [0.0, PI * 0.5, PI, -PI * 0.5][r]
	return g

func place(type: String, i: int, j: int, r: int, free := false) -> String:
	if not in_field(i, j): return "Alan dışı"
	var k = key(i, j)
	if grid.has(k): return "Dolu"
	if type == "extractor" and not nodes.has(k): return "Cevher yatağı gerekli"
	if type != "extractor" and type != "conveyor" and nodes.has(k): return "Cevher yatağına sadece Çıkarıcı kurulur"
	if not free and not can_afford(BUILDINGS[type].cost): return "Yetersiz kaynak"
	if not free: pay(BUILDINGS[type].cost)
	var w = to_world(i, j); var v = _visual(type, r); v.position = w; add_child(v)
	var b = {"type": type, "i": i, "j": j, "rot": r, "node": v, "x": w.x, "z": w.z, "item": "", "progress": 0.0, "buf": {}, "out": [], "recipe": 0, "timer": 0.0, "rr": 0, "in_dir": 0, "powered": false}
	if type == "pylon": power.append({"x": w.x, "z": w.z, "r": 12.0, "b": b}); _add_range(w.x, w.z, 12.0)
	grid[k] = b
	if not free: game.audio.sfx("place")
	return ""

func remove(i: int, j: int) -> void:
	var k = key(i, j); if not grid.has(k): return
	var b: Dictionary = grid[k]; b.node.queue_free(); grid.erase(k); pay(BUILDINGS[b.type].cost, -0.5)
	if b.type == "pylon":
		power = power.filter(func(s): return not s.has("b") or s.b != b)
		for c in range_root.get_children(): c.queue_free()
		for s in power: _add_range(s.x, s.z, s.r)
	game.audio.sfx("ui_back")

func at(i: int, j: int): return grid.get(key(i, j))

func accept(i: int, j: int, item: String, move_dir: int) -> bool:
	var b = at(i, j); if b == null: return false
	if b.type == "conveyor" or b.type == "splitter":
		if b.item != "": return false
		if b.type == "conveyor" and (b.rot + 2) % 4 == move_dir: return false
		b.item = item; b.progress = 0.0; b.in_dir = move_dir; return true
	if b.type == "depot":
		game.add_item(item, 1); produced[item] = int(produced.get(item, 0)) + 1; game.on_produced(item); return true
	if b.type == "smelter" or b.type == "assembler":
		var ok = false
		if b.type == "smelter":
			for r in RECIPES.smelter: if r.in.has(item): ok = true
		else: ok = RECIPES.assembler[b.recipe].in.has(item)
		if not ok or int(b.buf.get(item, 0)) >= 6: return false
		b.buf[item] = int(b.buf.get(item, 0)) + 1; return true
	return false

func tick(dt: float) -> void:
	var n = 0; var mm = item_mm.multimesh; var t = Time.get_ticks_msec() * 0.001
	for b in grid.values():
		var pw: bool = BUILDINGS[b.type].power == 0 or powered(b.x, b.z); b.powered = pw
		if pw and b.node.has_meta("spin"): (b.node.get_meta("spin") as Node3D).rotate_y(dt * 3.0)
		if b.type == "extractor" and pw:
			b.timer += dt
			if b.timer > 2.5 and b.out.is_empty(): b.timer = 0.0; b.out.append(nodes[key(b.i, b.j)] + "_ore")
		elif (b.type == "smelter" or b.type == "assembler") and pw:
			var rec = null
			if b.type == "smelter":
				for r in RECIPES.smelter:
					var all = true
					for k in r.in: if int(b.buf.get(k, 0)) < r.in[k]: all = false
					if all: rec = r; break
			else:
				var r: Dictionary = RECIPES.assembler[b.recipe]; var all = true
				for k in r.in: if int(b.buf.get(k, 0)) < r.in[k]: all = false
				if all: rec = r
			if rec and b.out.size() < 3:
				b.timer += dt
				if b.node.has_meta("glow"): (b.node.get_meta("glow") as StandardMaterial3D).emission_energy_multiplier = 3.0 + sin(t * 10.0) * 1.5
				if b.timer >= rec.time:
					b.timer = 0.0
					for k in rec.in: b.buf[k] -= rec.in[k]
					b.out.append(rec.out)
		if not b.out.is_empty():
			var d: Vector2i = DIRS[b.rot]
			if accept(b.i + d.x, b.j + d.y, b.out[0], b.rot): b.out.pop_front()
		if (b.type == "conveyor" or b.type == "splitter") and b.item != "":
			b.progress += dt * 1.6
			if b.progress >= 1.0:
				if b.type == "conveyor":
					var d: Vector2i = DIRS[b.rot]
					if accept(b.i + d.x, b.j + d.y, b.item, b.rot): b.item = ""
					else: b.progress = 1.0
				else:
					var moved = false
					for tries in 3:
						var dd: int = [b.in_dir, (b.in_dir + 1) % 4, (b.in_dir + 3) % 4][(b.rr + tries) % 3]; var d: Vector2i = DIRS[dd]
						if accept(b.i + d.x, b.j + d.y, b.item, dd): b.item = ""; b.rr = (b.rr + tries + 1) % 3; moved = true; break
					if not moved: b.progress = 1.0
			if b.item != "" and n < 3000:
				var dirn: int = b.rot if b.type == "conveyor" else b.in_dir; var d: Vector2i = DIRS[dirn]; var p: float = minf(b.progress, 1.0) - 0.5
				mm.set_instance_transform(n, Transform3D(Basis(Vector3.UP, t), Vector3(b.x + d.x * p * 2.0, y + 0.55, b.z + d.y * p * 2.0)))
				mm.set_instance_color(n, ITEMS[b.item].color); n += 1
	mm.visible_instance_count = n

func set_build_visible(on: bool) -> void:
	ghost.visible = on; range_root.visible = on
	if not on: demolish = false

func update_build(cam: Camera3D, inp) -> Dictionary:
	var vp = get_viewport(); var mp = vp.get_mouse_position()
	var from = cam.project_ray_origin(mp); var dir = cam.project_ray_normal(mp)
	if absf(dir.y) < 0.001: return {}
	var tt = (y - from.y) / dir.y; if tt < 0: return {}
	var hit = from + dir * tt; var t = to_tile(hit.x, hit.z); var ok = in_field(t.x, t.y)
	var w = to_world(t.x, t.y); ghost.position = w + Vector3(0, 0.6, 0); ghost.rotation.y = [0.0, PI * 0.5, PI, -PI * 0.5][rot]
	var occ = at(t.x, t.y)
	var valid: bool = ok and occ == null and (selected != "extractor" or nodes.has(key(t.x, t.y))) and can_afford(BUILDINGS[selected].cost)
	(ghost.material_override as StandardMaterial3D).albedo_color = Color(1, 0.27, 0.33, 0.45) if demolish else (Color(0.3, 0.9, 1, 0.4) if valid else Color(1, 0.55, 0.25, 0.4))
	if inp.consume("rotate"): rot = (rot + 1) % 4
	if inp.consume("demolish"): demolish = not demolish
	var msg = ""
	var click: bool = Input.is_action_just_pressed("attack") or inp.build_click
	var right: bool = Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and Input.is_action_just_pressed("dodge")
	if click and ok and not game.ui.pointer_over_ui():
		if demolish: remove(t.x, t.y)
		elif occ and occ.type == "assembler":
			occ.recipe = (occ.recipe + 1) % RECIPES.assembler.size(); occ.buf = {}; msg = "Tarif: " + ITEMS[RECIPES.assembler[occ.recipe].out].name; game.audio.sfx("ui")
		elif occ:
			occ.rot = (occ.rot + 1) % 4; occ.node.rotation.y = [0.0, PI * 0.5, PI, -PI * 0.5][occ.rot]; game.audio.sfx("ui")
		else: msg = place(selected, t.x, t.y, rot)
	if right and ok: remove(t.x, t.y)
	return {"tile": t, "occ": occ, "msg": msg}

func serialize() -> Array:
	var out = []
	for b in grid.values(): out.append([b.type, b.i, b.j, b.rot, b.recipe])
	return out

func load_data(list: Array, prod: Dictionary) -> void:
	for e in list:
		place(e[0], int(e[1]), int(e[2]), int(e[3]), true)
		var b = at(int(e[1]), int(e[2]))
		if b: b.recipe = int(e[4])
	produced = {}
	for k in prod: produced[k] = int(prod[k])

func count(type: String) -> int:
	var n = 0
	for b in grid.values(): if b.type == type: n += 1
	return n
