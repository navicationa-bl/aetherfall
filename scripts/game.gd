class_name Game
extends Node3D
## Main orchestrator: world, party, enemies, camera, combat flow, open-world activities, save/load.
static var I: Game
const SAVE_PATH := "user://save.json"
const SETTINGS_PATH := "user://settings.json"
var settings = {"quality": "auto", "sensitivity": 1.0, "music": 0.5, "sfx": 0.8, "shake": 1.0, "name": "Yolcu", "server": "", "invert_y": false}
var quality = "high"
var world: World
var combat: Combat
var vfx: VFX
var audio: AudioSys
var inp: Inputs
var ui
var factory
var story
var net
var cam: Camera3D
var cam_yaw = 0.0
var cam_pitch = 0.3
var cam_dist = 6.0
var cam_target = Vector3.ZERO
var cur_dist = 6.0
var party: Array = []
var active_idx = 0
var enemies: Array = []
var credits = 1000
var inventory = {"ferrium_ingot": 6, "ferrium_ore": 10}
var unlocked = ["kael"]
var team = ["kael"]
var char_save = {}
var stats = {"kills": 0}
var stamina = 100.0
var stamina_delay = 0.0
var hitstop_until = 0
var rift_t = 0.0
var eclipse_t = 0.0
var shake_amt = 0.0
var combo = 0
var combo_t = 0.0
var lock_target = null
var attack_tokens = 2
var in_combat = false
var boss_active = null
var closed_rifts = {}
var opened_chests = {}
var active_waypoints = {"wp_outpost": true}
var mode = "play"
var ult_cam = 0.0
var swap_cd = 0.0
var current_interact = null
var move_dir = Vector3.ZERO
var region = "outpost"
var camps = []
var npcs = []
var marker: MeshInstance3D
var started = false
var save_t = 0.0
var hurt_flash = 0.0
var build_cam = Vector3.ZERO
var build_zoom = 34.0
var bot_mode = false

func _init() -> void: I = self

func load_settings() -> void:
	if FileAccess.file_exists(SETTINGS_PATH):
		var d = JSON.parse_string(FileAccess.get_file_as_string(SETTINGS_PATH))
		if d is Dictionary: settings.merge(d, true)
	var q: String = settings.quality
	for a in OS.get_cmdline_user_args(): if a.begins_with("--q="): q = a.substr(4)
	if q == "auto":
		if OS.get_name() in ["Android", "iOS"]: q = "low"
		elif RenderingServer.get_rendering_device() == null: q = "low"
		else: q = "high"
	quality = q

func save_settings() -> void:
	var f = FileAccess.open(SETTINGS_PATH, FileAccess.WRITE); f.store_string(JSON.stringify(settings)); f.close()

func init_game(progress: Callable) -> void:
	audio = AudioSys.new(); add_child(audio); audio.set_volumes(settings.music, settings.sfx)
	inp = Inputs.new(); add_child(inp)
	world = World.new(); add_child(world)
	world.build(quality, progress)
	progress.call(0.86, "Karakterler hazırlanıyor...")
	vfx = VFX.new(); add_child(vfx)
	combat = Combat.new(); combat.game = self; add_child(combat)
	factory = Factory.new(); factory.game = self; add_child(factory); factory.build()
	cam = Camera3D.new(); cam.fov = 60; cam.far = 3000; cam.near = 0.1; add_child(cam); cam.current = true
	marker = MeshInstance3D.new(); var cm = CylinderMesh.new(); cm.top_radius = 0.8; cm.bottom_radius = 0.8; cm.height = 80; cm.cap_top = false; cm.cap_bottom = false; marker.mesh = cm
	var mm = StandardMaterial3D.new(); mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; mm.albedo_color = Color(1, 0.8, 0.35, 0.35); mm.cull_mode = BaseMaterial3D.CULL_DISABLED
	marker.material_override = mm; marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(marker); marker.visible = false
	_build_npcs()
	for c in Layout.CAMPS: camps.append({"cfg": c, "units": [], "respawn": 0.0, "spawned": false})
	load_game()
	net = Net.new(); net.game = self; add_child(net)
	if settings.server != "": net.connect_to(settings.server, settings.name)
	progress.call(1.0, "Hazır")

func _build_npcs() -> void:
	var holo = ShaderMaterial.new(); holo.shader = load("res://shaders/hologram.gdshader")
	for id in StoryDB.NPCS:
		var n: Dictionary = StoryDB.NPCS[id]
		var pos = Vector3(n.x, Terrain.height_at(n.x, n.z), n.z)
		var root = Node3D.new(); root.position = pos; add_child(root)
		var anim: AnimationPlayer
		if n.get("model", "") != "":
			var cv = CharVisual.new(); root.add_child(cv); cv.setup(n.model, "none", Color.WHITE); cv.play(n.get("anim", "Idle")); anim = cv.anim
		else:
			var m: Node3D = load("res://assets/animations/ual1.glb").instantiate(); m.rotation.y = PI; root.add_child(m)
			var c = holo.duplicate(); c.set_shader_parameter("col", n.get("holo", Color(0.3, 0.85, 1.0)))
			for mi in m.find_children("*", "MeshInstance3D", true, false): (mi as MeshInstance3D).material_override = c
			anim = m.find_child("AnimationPlayer", true, false); anim.remove_animation_library(&""); anim.add_animation_library(&"", CharVisual.shared_library()); anim.play(n.get("anim", "Idle_Talking"))
			var pad = Kit.spawn(root, "res://assets/kits/scifi/Prop_Light_Floor.gltf", Vector3.ZERO, 0.0)
		var lbl = Label3D.new(); lbl.text = "%s\n%s" % [n.name, n.title]; lbl.font_size = 40; lbl.outline_size = 10; lbl.pixel_size = 0.004; lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED; lbl.position.y = 2.3; lbl.modulate = Color(0.8, 1, 0.85)
		root.add_child(lbl)
		npcs.append({"id": id, "data": n, "node": root, "pos": pos})

# ---------------- party ----------------
var player: PartyMember:
	get: return party[active_idx] if party.size() > 0 else null
func is_active(u) -> bool: return u == player
func char_data() -> Dictionary:
	var d = char_save.duplicate(true)
	for u in party: d[u.id] = u.serialize()
	return d

func build_party(pos: Vector3, y := 0.0) -> void:
	for u in party: u.queue_free()
	party.clear()
	var i = 0
	for id in team:
		var u = PartyMember.new(); add_child(u); u.setup(self, id, char_save.get(id, {})); u.follow_slot = i
		var off = Vector3((1.5 if i % 2 else -1.5) * (1 if i > 0 else 0), 0, i * 1.2)
		var p = pos + off; p.y = Terrain.height_at(p.x, p.z) + 0.3
		u.place(p, y); party.append(u); i += 1
	active_idx = mini(active_idx, party.size() - 1)
	if ui: ui.build_party_hud()

func unlock_char(id: String, announce := true) -> void:
	if not unlocked.has(id):
		unlocked.append(id)
		if announce: ui.notify("%s takıma katıldı!" % CharDB.CHARS[id].name, "join")
	if team.size() < 4 and not team.has(id):
		char_save = char_data(); team.append(id); build_party(player.global_position, player.yaw)
	save_game()

func set_team(t: Array) -> void:
	if t.is_empty(): return
	char_save = char_data(); var p = player.global_position; var y = player.yaw
	team = t.slice(0, 4); active_idx = 0; build_party(p, y); save_game()

func swap_to(i: int) -> void:
	if i == active_idx or i >= party.size() or not party[i].alive or swap_cd > 0: return
	swap_cd = 0.9
	var prev = player; active_idx = i; var u = player
	audio.sfx("switch"); vfx.burst(u.global_position + Vector3(0, 1, 0), CharDB.ELEMENTS[u.element].color, 30, 6, 0.4)
	if in_combat:
		var t = nearest_enemy(prev.global_position, 12.0)
		if t:
			var back = Vector3(-sin(t.yaw), 0, -cos(t.yaw))
			u.place(t.global_position - back * (t.radius + 1.6) + Vector3(0, 0.3, 0), 0.0)
			var dv: Vector3 = t.global_position - u.global_position; u.yaw = atan2(-dv.x, -dv.z)
		u.switch_in()
	ui.on_swap()

func heal_party(frac: float) -> void:
	for u in party:
		if u.alive:
			var h = int(u.max_hp * frac); u.hp = minf(u.max_hp, u.hp + h)
			vfx.number(u.global_position + Vector3(0, 2, 0), h, Color(0.5, 1, 0.6), false, "+%d" % h); vfx.burst(u.global_position + Vector3(0, 1, 0), Color(0.6, 1, 0.8), 20, 4, 0.6, 0.1, 2)

func use_stamina(n: float, continuous := false) -> bool:
	if stamina < (1.0 if continuous else n): return false
	stamina -= n; stamina_delay = 1.0; return true

func nearest_enemy(p: Vector3, r: float, bias := Vector3.ZERO):
	var best = null; var bs = INF
	for e in enemies:
		if not e.alive: continue
		var d: float = e.global_position.distance_to(p)
		if d > r: continue
		var s = d
		if bias.length_squared() > 0.1: var dv: Vector3 = (e.global_position - p) / maxf(d, 0.01); s -= dv.dot(bias) * 3.0
		if s < bs: bs = s; best = e
	return best

# ---------------- enemies ----------------
func spawn_enemy(t: String, lvl: int, pos: Vector3, opts := {}) -> Enemy:
	pos.y = Terrain.height_at(pos.x, pos.z) + (2.5 if EnemyDB.T[t].get("flying", false) else 0.3)
	var e = Enemy.new(); add_child(e); e.setup(self, t, lvl, pos, opts); enemies.append(e); return e

func spawn_boss(t: String, lvl: int, pos: Vector3) -> Enemy:
	print("[dbg] spawn_boss ", t, " ", pos)
	var e = spawn_enemy(t, lvl, pos, {"tag": "boss", "aggro": true}); boss_active = e
	ui.boss_bar(e); ui.notify(EnemyDB.T[t].name, "boss"); audio.sfx("break"); shake(1.0)
	vfx.shock(pos, Color(1, 0.3, 0.45), 20, 1.2); vfx.pillar(pos, Color(1, 0.3, 0.45), 50, 4, 1.5)
	audio.music("boss")
	return e

func on_enemy_killed(e, _killer) -> void:
	stats.kills = stats.get("kills", 0) + 1
	var cr = int(e.T.credits * (1 + e.level * 0.1)); credits += cr
	var xp = int(e.T.xp * (1 + e.level * 0.15))
	for u in party:
		if u.add_xp(xp): ui.notify("%s seviye %d!" % [u.def.name, u.level], "level"); audio.sfx("levelup"); ui.build_party_hud()
	var drops = {}; var r = randf()
	if r < 0.5: drops["ferrium_ore"] = randi_range(1, 3)
	elif r < 0.8: drops["aurite_ore"] = randi_range(1, 2)
	else: drops["argentum_ore"] = 1
	if e.is_boss: drops["component"] = 5; drops["aether_cell"] = 2
	for k in drops: add_item(k, drops[k])
	var lt = drops.duplicate(); lt["credits"] = cr; ui.loot(lt)
	for u in party: u.energy = minf(100.0, u.energy + (40.0 if e.is_boss else 4.0))
	if lock_target == e: lock_target = null
	if e.is_boss:
		boss_active = null; ui.boss_bar(null); hitstop(0.25); rift_t = 2.0; shake(1.2)
		ui.notify("ZAFER", "victory"); player.start_move({"anim": "Yes", "speed": 1.0, "dur": 2.0}, "victory")
		story.on_boss_killed(e.type)

func on_break(e) -> void:
	audio.sfx("break"); vfx.burst(e.global_position + Vector3(0, e.height * 0.6, 0), Color.WHITE, 50, 12, 0.5, 0.15)
	vfx.text3d(e.global_position + Vector3(0, e.height + 0.4, 0), "KIRILDI!", Color.WHITE); hitstop(0.12); shake(0.6)

func on_boss_phase(e, ph: int) -> void:
	ui.notify("%s — Faz %d" % [e.T.name, ph], "boss"); vfx.shock(e.global_position, Color(1, 0.3, 0.45), 25, 1.0); shake(1.0)
	var adds = "knight" if e.type == "regent" else ("drone" if e.type == "titan" else "husk")
	for i in 2 + ph:
		var a = float(i) / (2 + ph) * TAU
		spawn_enemy(adds, maxi(1, e.level - 2), e.global_position + Vector3(cos(a) * 10, 0, sin(a) * 10), {"tag": "adds", "aggro": true})

func hit_player(enemy, hit: Dictionary) -> void:
	var p = player
	if not p or not p.alive: return
	if p.move_kind == "dodge" and not p.move.is_empty() and p.dodge_t < 0.34: perfect_dodge(); return
	if p.invuln > 0: return
	if bot_mode: return
	var dmg: float = enemy.atk * hit.d * randf_range(0.9, 1.1) * 2.2
	if p.take_hit(dmg, enemy): audio.sfx("hurt"); shake(0.35); hurt_flash = 1.0; combo = 0

func perfect_dodge() -> void:
	if rift_t > 0.5: return
	rift_t = 2.4; player.energy = minf(100.0, player.energy + 15.0); player.buff_t = 4.0; stamina = minf(100.0, stamina + 30.0)
	audio.sfx("perfect"); ui.perfect_dodge(); vfx.shock(player.global_position, Color(0.7, 0.5, 1), 12, 0.6)
	stats["perfect"] = stats.get("perfect", 0) + 1

func on_unit_down(u) -> void:
	ui.notify("%s yere düştü!" % u.def.name, "warn")
	if u == player:
		for i in party.size():
			if party[i].alive: swap_cd = 0; swap_to(i); break
	var any = false
	for x in party: if x.alive: any = true
	if not any: get_tree().create_timer(1.2).timeout.connect(func(): ui.game_over(respawn))

func respawn() -> void:
	var best: Dictionary = Layout.WAYPOINTS[0]; var bd = INF; var p: Vector3 = player.global_position
	for w in Layout.WAYPOINTS:
		if active_waypoints.has(w.id):
			var d = Vector2(w.x - p.x, w.z - p.z).length()
			if d < bd: bd = d; best = w
	for e in enemies.duplicate():
		if e.is_boss or e.tag == "adds": e.alive = false; e.queue_free(); enemies.erase(e)
	boss_active = null; ui.boss_bar(null)
	for u in party: u.revive(1.0)
	teleport(best.x + 3, best.z + 3)

func teleport(x: float, z: float) -> void:
	var y = Terrain.height_at(x, z) + 0.5
	var i = 0
	for u in party: u.place(Vector3(x + i * 1.2 - 1.8, Terrain.height_at(x + i * 1.2 - 1.8, z - 1) + 0.5, z - 1), u.yaw); i += 1
	cam_target = Vector3(x, y, z); audio.sfx("teleport"); vfx.pillar(Vector3(x, y - 0.5, z), Color(0.6, 0.95, 1), 10, 2, 0.8)
	for r in world.rifts: if r.active: cancel_rift(r)

func on_ultimate(u) -> void:
	audio.sfx("ult"); ui.ult_cutin(u); ult_cam = u.def.ult.move.dur; hitstop(0.1)
	vfx.pillar(u.global_position, CharDB.ELEMENTS[u.element].color, 10, 2.5, 0.8); vfx.flash(u.global_position + Vector3(0, 2, 0), CharDB.ELEMENTS[u.element].color, 12, 0.5)

func eclipse(d: float) -> void: eclipse_t = d
func combo_hit() -> void: combo += 1; combo_t = 2.2; ui.combo_count(combo)
func hitstop(t: float) -> void: hitstop_until = maxi(hitstop_until, Time.get_ticks_msec() + int(t * 1000))
func shake(a: float) -> void: shake_amt = minf(1.5, shake_amt + a * settings.shake)
func add_item(k: String, n: int) -> void: inventory[k] = inventory.get(k, 0) + n
func on_produced(_item: String) -> void: pass
func give_reward(st: Dictionary) -> void:
	credits += st.get("credits", 0)
	for k in st.get("items", {}): add_item(k, st.items[k])
	for u in party: u.add_xp(st.get("xp", 0))
	var lt: Dictionary = st.get("items", {}).duplicate(); lt["credits"] = st.get("credits", 0); ui.loot(lt); audio.sfx("loot")
func enemy_time_scale() -> float: return 0.15 if rift_t > 0 else (0.25 if eclipse_t > 0 else 1.0)
func world_time_scale() -> float: return 0.5 if rift_t > 0 else 1.0

# ---------------- world activities ----------------
func update_camps(dt: float) -> void:
	var p: Vector3 = player.global_position
	for c in camps:
		var cfg: Dictionary = c.cfg; var d = Vector2(p.x - cfg.x, p.z - cfg.z).length()
		c.units = c.units.filter(func(e): return is_instance_valid(e) and e.alive)
		if c.spawned and c.units.is_empty(): c.spawned = false; c.respawn = 150.0
		c.respawn -= dt
		if not c.spawned and c.respawn <= 0 and d < 140 and d > 30:
			c.spawned = true
			var kinds: Array = ["husk", "husk", "knight", "drone", "trilobite", "quad"] if cfg.kind == "mixed" else [cfg.kind]
			for i in cfg.n:
				var a = float(i) / cfg.n * TAU
				var k: String = kinds[randi() % mini(kinds.size(), 6 if cfg.lvl > 5 else 4)]
				c.units.append(spawn_enemy(k, cfg.lvl + randi() % 2, Vector3(cfg.x + cos(a) * 6, 0, cfg.z + sin(a) * 6), {"tag": cfg.id}))
		if c.spawned and d > 230:
			for e in c.units: e.alive = false; e.queue_free(); enemies.erase(e)
			c.units = []; c.spawned = false

func start_rift(r: Dictionary) -> void:
	r.active = true; r.wave = 0; ui.notify("Eter Yarığı açılıyor! Dalgalara dayan.", "boss"); audio.sfx("break"); _next_wave(r)

func _next_wave(r: Dictionary) -> void:
	r.wave += 1; var n: int = 3 + r.tier + r.wave; var lvl: int = r.tier * 4 + r.wave
	var kinds: Array = ["husk", "husk", "drone"] if r.tier == 1 else (["husk", "knight", "drone", "trilobite"] if r.tier == 2 else ["knight", "quad", "drone", "trilobite"])
	r.units = []
	for i in n:
		var a = float(i) / n * TAU
		var e = spawn_enemy(kinds[randi() % kinds.size()], lvl, r.pos + Vector3(cos(a) * 9, 0, sin(a) * 9), {"tag": r.id, "aggro": true})
		r.units.append(e); vfx.pillar(e.global_position, Color(0.65, 0.3, 1), 6, 1, 0.6)
	ui.notify("Dalga %d/3" % r.wave, "info")

func cancel_rift(r: Dictionary) -> void:
	r.active = false
	for e in r.units: if is_instance_valid(e): e.alive = false; e.queue_free(); enemies.erase(e)
	r.units = []

func update_rifts() -> void:
	for r in world.rifts:
		if not r.active: continue
		if player.global_position.distance_to(r.pos) > 70: cancel_rift(r); ui.notify("Yarık alanından ayrıldın", "warn"); continue
		var all_dead = true
		for e in r.units: if is_instance_valid(e) and e.alive: all_dead = false
		if all_dead:
			if r.wave >= 3:
				r.active = false; closed_rifts[r.id] = true; r.node.visible = false; vfx.sphere(r.pos + Vector3(0, 5, 0), Color.WHITE, 10, 0.8); shake(0.8)
				give_reward({"credits": 400 * r.tier, "items": {"aurite_ore": 6 * r.tier, "argentum_ore": 2 * r.tier, "component": r.tier}, "xp": 300 * r.tier})
				ui.notify("Yarık kapatıldı!", "victory"); story.on_rift_closed(r.id); save_game()
			else: _next_wave(r)

func interactables() -> Array:
	var list = []
	for n in npcs: list.append({"pos": n.pos, "r": 3.5, "label": "Konuş: " + n.data.name, "act": talk_to.bind(n)})
	for w in world.waypoints:
		list.append({"pos": w.pos, "r": 4.0, "label": ("Işınlanma: %s (Harita)" if active_waypoints.has(w.id) else "Etkinleştir: %s") % w.name, "act": _waypoint_act.bind(w)})
	for c in world.chests: if not opened_chests.has(c.id): list.append({"pos": c.pos, "r": 3.0, "label": "Sandığı aç", "act": open_chest.bind(c)})
	for r in world.rifts: if not closed_rifts.has(r.id) and not r.active: list.append({"pos": r.pos, "r": 7.0, "label": "Eter Yarığı'nı kapat (Seviye %d)" % (r.tier * 4 + 1), "act": start_rift.bind(r)})
	return list

func _waypoint_act(w: Dictionary) -> void:
	if not active_waypoints.has(w.id):
		active_waypoints[w.id] = true; ui.notify("Işınlanma noktası etkin: " + w.name, "info"); audio.sfx("teleport"); vfx.pillar(w.pos, Color(0.6, 0.95, 1), 12, 2, 1.0); save_game()
	else: ui.open_menu("map")

func open_chest(c: Dictionary) -> void:
	opened_chests[c.id] = true
	var items = {"aurite_ingot": randi_range(2, 4), "ferrium_ingot": 3}
	if randf() < 0.5: items["component"] = 2
	give_reward({"credits": randi_range(300, 700), "items": items})
	vfx.burst(c.pos + Vector3(0, 1, 0), Color(1, 0.85, 0.3), 40, 6, 0.8, 0.12); var n: Node3D = c.node
	get_tree().create_timer(2.5).timeout.connect(func(): n.visible = false)
	save_game()

func talk_to(n: Dictionary) -> void:
	if story.on_talk(n.id): return
	if n.data.get("shop", false): ui.open_menu("shop"); return
	ui.dialog([[n.data.name, n.data.get("idle", "...")]], func(): pass)

# ---------------- save / load ----------------
func save_game() -> void:
	if not story or party.is_empty(): return
	var d = {"v": 2, "credits": credits, "inventory": inventory, "chars": char_data(), "unlocked": unlocked, "team": team, "story": story.serialize(),
		"factory": factory.serialize(), "produced": factory.produced, "waypoints": active_waypoints.keys(), "rifts": closed_rifts.keys(), "chests": opened_chests.keys(),
		"pos": [player.global_position.x, player.global_position.z], "time": world.sky.time_of_day, "stats": stats}
	var f = FileAccess.open(SAVE_PATH, FileAccess.WRITE); f.store_string(JSON.stringify(d)); f.close()

static func has_save() -> bool: return FileAccess.file_exists(SAVE_PATH)
static func reset_save() -> void: DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))

func load_game() -> void:
	var d = null
	if FileAccess.file_exists(SAVE_PATH): d = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	var pos = Layout.SPAWN
	if d is Dictionary:
		credits = int(d.get("credits", 1000)); inventory = d.get("inventory", {}); char_save = d.get("chars", {}); unlocked = d.get("unlocked", ["kael"]); team = d.get("team", ["kael"])
		for k in inventory: inventory[k] = int(inventory[k])
		for w in d.get("waypoints", []): active_waypoints[w] = true
		for r in d.get("rifts", []): closed_rifts[r] = true
		for c in d.get("chests", []): opened_chests[c] = true
		stats = d.get("stats", stats)
		factory.load_data(d.get("factory", []), d.get("produced", {}))
		world.sky.set_time(d.get("time", 9.5))
		for r in world.rifts: if closed_rifts.has(r.id): r.node.visible = false
		for c in world.chests: if opened_chests.has(c.id): c.node.visible = false
		var pp = d.get("pos", null)
		if pp is Array: pos = Vector3(pp[0], 0, pp[1])
	build_party(pos, 0.0)
	cam_target = player.global_position
	story = StoryManager.new(); story.game = self; add_child(story); story.load_data(d.get("story", {}) if d is Dictionary else {})

# ---------------- main loop ----------------
func start() -> void:
	started = true; story.begin()
	if not inp.is_touch: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(rdt: float) -> void:
	if not started: return
	rdt = minf(rdt, 0.05)
	Engine.time_scale = 0.05 if Time.get_ticks_msec() < hitstop_until else 1.0
	inp.enabled = not ui.blocking()
	if inp.consume("menu"):
		if mode == "build": toggle_build(false)
		else: ui.toggle_menu("character")
	if not ui.blocking():
		if inp.consume("character"): ui.open_menu("character")
		if inp.consume("map"): ui.open_menu("map")
		if inp.consume("inventory"): ui.open_menu("inventory")
		if inp.consume("quests"): ui.open_menu("story")
		if inp.consume("chat"): ui.open_chat()
		if inp.consume("build"): toggle_build(mode != "build")
	if ui.blocking() and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var dt = get_process_delta_time()
	if rift_t > 0: rift_t -= rdt
	if eclipse_t > 0: eclipse_t -= rdt
	swap_cd -= rdt; stamina_delay -= rdt
	if stamina_delay <= 0: stamina = minf(100.0, stamina + 28.0 * rdt)
	if combo_t > 0:
		combo_t -= rdt
		if combo_t <= 0: combo = 0; ui.combo_count(0)
	var mv = inp.move_vector()
	var f = Vector3(-sin(cam_yaw), 0, -cos(cam_yaw)); var r = Vector3(cos(cam_yaw), 0, -sin(cam_yaw))
	move_dir = (f * mv.y + r * mv.x) if mode == "play" and not ui.blocking() else Vector3.ZERO
	if mode == "play" and not ui.blocking():
		for i in 4: if inp.consume("swap%d" % (i + 1)): swap_to(i)
		if inp.consume("lock"): lock_target = null if lock_target else nearest_enemy(player.global_position, 30.0, f)
		if inp.consume("interact") and current_interact: current_interact.act.call()
	else:
		for a in ["attack", "skill", "ult", "dodge", "jump", "interact"]: inp.consume(a)
	var aggro = 0; var attacking = 0
	for e in enemies:
		if e.alive and e.aggro and e.global_position.distance_to(player.global_position) < 35:
			aggro += 1
			if e.state == "windup" and not e.is_boss: attacking += 1
	in_combat = aggro > 0; attack_tokens = maxi(0, 2 - attacking)
	if lock_target and (not is_instance_valid(lock_target) or not lock_target.alive or lock_target.global_position.distance_to(player.global_position) > 40): lock_target = null
	for u in party: u.tick(dt, u == player and mode == "play")
	var keep = []
	for e in enemies: if is_instance_valid(e) and e.tick(dt): keep.append(e)
	enemies = keep
	update_camps(rdt); update_rifts(); story.tick(rdt); factory.tick(rdt)
	current_interact = null
	if mode == "play":
		var bd = INF
		for it in interactables():
			var d: float = Vector2(it.pos.x - player.global_position.x, it.pos.z - player.global_position.z).length()
			if d < it.r and d < bd: bd = d; current_interact = it
	ui.show_prompt(current_interact.label if current_interact and not ui.blocking() else "")
	var tg = story.target
	marker.visible = tg != null
	if tg: marker.global_position = Vector3(tg.x, Terrain.height_at(tg.x, tg.z) + 40, tg.z)
	_update_camera(rdt)
	world.update(rdt, player.global_position)
	region = Layout.region_at(player.global_position.x, player.global_position.z)
	if not boss_active: audio.music("battle" if in_combat else ({"city": "city", "palace": "palace", "outpost": "outpost"}.get(region, "field")))
	hurt_flash = maxf(0.0, hurt_flash - rdt * 2.0)
	net.tick(rdt)
	ui.tick(rdt)
	save_t += rdt
	if save_t > 20: save_t = 0; save_game()
	inp.end_frame()

func toggle_build(on: bool) -> void:
	var near = Vector2(player.global_position.x, player.global_position.z - 60).length() < 110
	if on and not near: ui.notify("İnşa modu sadece Meridyen Karakolu fabrika alanında kullanılabilir", "warn"); return
	mode = "build" if on else "play"; ui.build_bar(on)
	if on: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; build_cam = Vector3(clampf(player.global_position.x, -44, 44), Layout.OUTPOST.h, clampf(player.global_position.z, 40, 80))
	elif not inp.is_touch: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	factory.set_build_visible(on)

func _update_camera(dt: float) -> void:
	if mode == "build":
		var m = inp.move_vector()
		build_cam.x = clampf(build_cam.x + m.x * dt * 30, -50, 50); build_cam.z = clampf(build_cam.z - m.y * dt * 30, 30, 90)
		build_zoom = clampf(build_zoom + inp.wheel * 3, 14, 70)
		var want = build_cam + Vector3(0, build_zoom, build_zoom * 0.55)
		cam.global_position = cam.global_position.lerp(want, 1.0 - exp(-8.0 * dt)); cam.look_at(build_cam)
		var r = factory.update_build(cam, inp)
		if r and r.msg != "": ui.notify(r.msg, "info")
		ui.build_hover(r)
		return
	var look = inp.look_vector() if not ui.blocking() else Vector2.ZERO
	var sens = 0.0025 * settings.sensitivity
	cam_yaw -= look.x * sens; cam_pitch = clampf(cam_pitch + look.y * sens * (-1.0 if settings.invert_y else 1.0), -0.45, 1.2)
	if not ui.blocking(): cam_dist = clampf(cam_dist + inp.wheel * 0.6, 2.5, 16.0)
	var pl = player
	if lock_target:
		var dv: Vector3 = pl.global_position - lock_target.global_position; cam_yaw = lerp_angle(cam_yaw, atan2(dv.x, dv.z), 1.0 - exp(-4.0 * dt))
	var goal: Vector3 = pl.global_position + Vector3(0, 1.45, 0)
	cam_target = cam_target.lerp(goal, 1.0 - exp(-12.0 * dt))
	var dist = cam_dist + (2.5 if boss_active else 0.0) + (1.0 if in_combat else 0.0)
	var yaw = cam_yaw; var pitch = cam_pitch
	if ult_cam > 0: ult_cam -= dt; yaw = pl.yaw + PI * 0.75 + ult_cam * 0.6; pitch = 0.12; dist = 4.2
	var dir = Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	var space = get_world_3d().direct_space_state
	var q = PhysicsRayQueryParameters3D.create(cam_target, cam_target + dir * dist, 1)
	var hit = space.intersect_ray(q)
	var d = dist
	if hit: d = maxf(1.0, cam_target.distance_to(hit.position) - 0.4)
	cur_dist = lerpf(cur_dist, d, 1.0 - exp(-(20.0 if d < cur_dist else 4.0) * dt))
	var want = cam_target + dir * cur_dist
	if shake_amt > 0:
		shake_amt = maxf(0.0, shake_amt - dt * 3.0); var a = shake_amt * 0.22
		want += Vector3(randf_range(-a, a), randf_range(-a, a), randf_range(-a, a))
	cam.global_position = want; cam.look_at(cam_target)
	cam.fov = lerpf(cam.fov, (66.0 if rift_t > 0 else 60.0) + (4.0 if pl.speed_now > 9 else 0.0), 1.0 - exp(-6.0 * dt))
