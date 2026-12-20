class_name Enemy
extends CharacterBody3D
## Enemy AI: wander/aggro/chase, telegraphed attacks (with perfect-dodge glint), stagger break, freeze/slow, boss phases.
static var _scenes = {}
var game
var type = ""
var T: Dictionary
var level = 1
var is_boss = false
var max_hp = 100
var hp = 100.0
var defense = 30.0
var stats = {}
var atk = 30.0
var radius = 0.5
var height = 1.8
var mass = 1.0
var speed = 4.0
var max_stagger = 40.0
var stagger = 0.0
var broken_t = 0.0
var alive = true
var state = "idle"
var state_t = 0.0
var cds = {}
var aura = null
var frozen_t = 0.0
var slow_t = 0.0
var shred_t = 0.0
var invuln = 0.0
var hurt_t = 0.0
var aggro = false
var home = Vector3.ZERO
var wander_t = 0.0
var wander_target = Vector3.ZERO
var phase = 1
var death_t = 0.0
var tag = ""
var yaw = 0.0
var knock = Vector3.ZERO
var atk_def: Dictionary
var hits_done = 0
var glinted = false
var blinked = false
var ring: Node3D
var model: Node3D
var anim: AnimationPlayer
var cur_anim = ""
var glow_mats: Array[StandardMaterial3D] = []
var dash_v = Vector3.ZERO
var flying = false
var id = 0
static var NEXT = 1

func setup(g, t: String, lvl: int, pos: Vector3, opts := {}) -> void:
	game = g; type = t; T = EnemyDB.T[t]; level = lvl; is_boss = T.get("boss", false); id = NEXT; NEXT += 1
	var k = 1.0 + (lvl - 1) * 0.13
	max_hp = int(T.hp * k * opts.get("hp_mul", 1.0)); hp = max_hp; defense = T.def * (1.0 + (lvl - 1) * 0.05)
	atk = T.atk * k; stats = {"atk": atk, "crit": 0.05, "crit_dmg": 0.5}
	radius = T.radius; height = T.height; mass = T.mass; speed = T.speed; max_stagger = T.stagger * (1.0 + (lvl - 1) * 0.05)
	flying = T.get("flying", false); tag = opts.get("tag", ""); aggro = opts.get("aggro", false)
	collision_layer = 4; collision_mask = 1
	var cs = CollisionShape3D.new(); var cap = CapsuleShape3D.new(); cap.radius = radius; cap.height = maxf(height, radius * 2.0 + 0.1); cs.shape = cap; cs.position.y = cap.height * 0.5; add_child(cs)
	_build_model()
	home = pos; global_position = pos; yaw = randf() * TAU

func _mat(c: Color, metal: float, rough: float, emis := Color.BLACK, e := 0.0) -> StandardMaterial3D:
	var m = StandardMaterial3D.new(); m.albedo_color = c; m.metallic = metal; m.roughness = rough
	if e > 0: m.emission_enabled = true; m.emission = emis; m.emission_energy_multiplier = e
	return m

func _build_model() -> void:
	var body: String = T.body; var sc: float = T.get("scale", 1.0)
	var path = {"mannequin": "res://assets/animations/ual1.glb", "drone": "res://assets/kits/essentials/Enemy_EyeDrone.gltf", "quad": "res://assets/kits/essentials/Enemy_QuadShell.gltf", "trilobite": "res://assets/kits/essentials/Enemy_Trilobite.gltf"}[body]
	if not _scenes.has(path): _scenes[path] = load(path)
	model = _scenes[path].instantiate(); add_child(model); model.scale = Vector3.ONE * sc
	anim = model.find_child("AnimationPlayer", true, false)
	if body == "mannequin":
		model.rotation.y = PI
		if not anim.has_animation_library(&"x"):
			var lib = CharVisual.shared_library(); anim.remove_animation_library(&""); anim.add_animation_library(&"", lib)
		var skin: String = T.get("skin", "husk")
		var mat: StandardMaterial3D
		match skin:
			"husk": mat = _mat(Color(0.08, 0.06, 0.1), 0.3, 0.35, Color(1, 0.15, 0.3), 0.0)
			"knight": mat = _mat(Color(0.8, 0.82, 0.88), 0.95, 0.2)
			"regent": mat = _mat(Color(0.95, 0.95, 1.0), 1.0, 0.08)
		for mi in model.find_children("*", "MeshInstance3D", true, false): (mi as MeshInstance3D).material_override = mat
		var sk: Skeleton3D = model.find_child("GeneralSkeleton", true, false)
		# glowing core / eyes
		var head = BoneAttachment3D.new(); head.bone_name = "Head"; sk.add_child(head)
		var eye = MeshInstance3D.new(); var sm = SphereMesh.new(); sm.radius = 0.06; sm.height = 0.12; eye.mesh = sm
		var em = _mat(Color(1, 0.2, 0.35), 0, 1, Color(1, 0.2, 0.35) if skin != "regent" else Color(0.75, 0.5, 1.0), 6.0); glow_mats.append(em)
		eye.material_override = em; eye.position = Vector3(0, 0.1, 0.12); head.add_child(eye)
		var chest = BoneAttachment3D.new(); chest.bone_name = "Chest"; sk.add_child(chest)
		var core = MeshInstance3D.new(); var pm = PrismMesh.new(); pm.size = Vector3(0.18, 0.28, 0.12); core.mesh = pm; core.material_override = em; core.position = Vector3(0, 0.1, 0.16); chest.add_child(core)
		if skin == "regent":
			var halo = MeshInstance3D.new(); var tm = TorusMesh.new(); tm.inner_radius = 0.2; tm.outer_radius = 0.24; halo.mesh = tm; halo.material_override = em; halo.position = Vector3(0, 0.38, -0.05); halo.rotation.x = 0.4; head.add_child(halo)
		if T.get("weapon", false):
			var hand = BoneAttachment3D.new(); hand.bone_name = "RightHand"; sk.add_child(hand)
			var w = Node3D.new(); w.rotation_degrees = Vector3(0, 0, -90); w.position = Vector3(0, 0.07, 0.02); hand.add_child(w)
			var sw = Kit.spawn(w, "res://assets/kits/props/Sword_Bronze.gltf", Vector3.ZERO, 0.0, 1.4 if skin == "regent" else 1.0)
			for mi in sw.find_children("*", "MeshInstance3D", true, false): (mi as MeshInstance3D).material_override = _mat(Color(0.9, 0.9, 1.0), 1.0, 0.1)
	else:
		for mi in model.find_children("*", "MeshInstance3D", true, false):
			var m = mi as MeshInstance3D; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var l = OmniLight3D.new(); l.light_color = Color(1, 0.25, 0.35); l.omni_range = 3.0 * sc; l.light_energy = 1.5; l.position.y = height * 0.6; add_child(l)
	_play(T.idle)

func _play(a: String, spd := 1.0, restart := false) -> void:
	if not anim or not anim.has_animation(a): return
	if a == cur_anim and not restart: anim.speed_scale = spd * _tscale(); return
	cur_anim = a; anim.play(a, 0.15); anim.speed_scale = spd * _tscale()
	if restart: anim.seek(0.0, true)

func _tscale() -> float:
	var s: float = game.enemy_time_scale() if game else 1.0
	if frozen_t > 0: s *= 0.05
	if slow_t > 0: s *= 0.35
	return s

func take_damage(d: int, attacker, hit: Dictionary) -> void:
	hp -= d; aggro = true; hurt_t = 0.12
	var st: float = hit.get("st", 0.0) * (1.4 if state == "windup" else 1.0)
	if broken_t <= 0:
		stagger += st
		if stagger >= max_stagger:
			stagger = 0; broken_t = 7.0 if is_boss else 5.0; state = "broken"; state_t = 0.0; _cancel_ring(); game.on_break(self)
		elif not is_boss and st >= 8 and state != "windup":
			state = "hurt"; state_t = 0.0; _play(T.hurt, 1.0, true)
	if hp <= 0: die(attacker)
	elif is_boss: _check_phase()

func _check_phase() -> void:
	var r = hp / max_hp; var want = 3 if r < 0.33 else (2 if r < 0.66 else 1)
	if want > phase:
		phase = want; state = "phase"; state_t = 0.0; invuln = 2.0; _cancel_ring(); game.on_boss_phase(self, want)

func die(killer) -> void:
	if not alive: return
	alive = false; state = "dead"; death_t = 0.0; _cancel_ring(); _play(T.die, 1.0, true)
	collision_layer = 0
	game.on_enemy_killed(self, killer)

func _cancel_ring() -> void:
	if ring and is_instance_valid(ring): ring.queue_free()
	ring = null

func _face(p: Vector3, dt: float, rate := 8.0) -> void:
	var d = p - global_position; yaw = lerp_angle(yaw, atan2(-d.x, -d.z), 1.0 - exp(-rate * dt))

func _choose(d: float) -> Dictionary:
	var opts = []
	for a in T.attacks:
		if cds.get(a.name, 0.0) <= 0 and d <= a.range and d >= a.get("min", 0.0) and phase >= a.get("phase", 1): opts.append(a)
	return {} if opts.is_empty() else opts[randi() % opts.size()]

func tick(dt: float) -> bool:
	if not alive:
		death_t += dt
		if death_t < 0.05: game.vfx.burst(global_position + Vector3(0, height * 0.5, 0), Color(1, 1, 1) if is_boss else Color(1, 0.2, 0.35), 160 if is_boss else 40, 10, 0.9, 0.18, -2)
		if death_t > 1.4: model.scale *= 1.0 - dt * 3.0; global_position.y -= dt
		if death_t > 2.2: queue_free(); return false
		return true
	var tdt = dt * game.enemy_time_scale()
	if frozen_t > 0: frozen_t -= dt; tdt *= 0.05
	if slow_t > 0: slow_t -= dt; tdt *= 0.35
	if aura: aura.t -= dt; if aura.t <= 0: aura = null
	shred_t -= dt; invuln -= dt; hurt_t -= dt
	for k in cds: cds[k] -= tdt
	state_t += tdt
	var p = game.player; var target: Vector3 = p.global_position; var d = global_position.distance_to(target)
	var aggro_r = 60.0 if is_boss else 22.0
	if not aggro and d < aggro_r and p.alive: aggro = true
	if aggro and (d > 70 or not p.alive) and not is_boss: aggro = false; state = "idle"
	var mv = 0.0
	match state:
		"idle":
			if aggro: state = "chase"
			else:
				wander_t -= tdt
				if wander_t <= 0: wander_t = randf_range(3, 7); wander_target = home + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6))
				if Vector2(wander_target.x - global_position.x, wander_target.z - global_position.z).length() > 1.0:
					_face(wander_target, tdt, 3.0); mv = speed * 0.3
		"chase":
			_face(target, tdt)
			var a = _choose(d)
			if not a.is_empty() and (game.attack_tokens > 0 or is_boss): _start_attack(a)
			else:
				var keep: float = 10.0 if T.get("ranged", false) else 1.6 + radius
				if d > keep: mv = speed
				elif T.get("ranged", false) and d < keep - 3: mv = -speed * 0.6
		"windup": _update_attack(tdt, d)
		"hurt":
			if state_t > 0.4: state = "chase"
		"broken":
			broken_t -= tdt
			if state_t < 0.05: _play(T.hurt if T.body != "mannequin" else "LayToIdle", 0.3, true)
			if broken_t <= 0: state = "chase"
		"phase":
			if state_t < 0.05: _play(T.idle, 2.0, true)
			if state_t > 2.0: state = "chase"
	# movement
	var fwd = Vector3(-sin(yaw), 0, -cos(yaw))
	var hv = fwd * mv + dash_v
	velocity.x = hv.x + knock.x; velocity.z = hv.z + knock.z
	knock = knock.lerp(Vector3.ZERO, 1.0 - exp(-6.0 * dt))
	if flying:
		var gy = Terrain.height_at(global_position.x, global_position.z) + 2.8 + sin(state_t * 2.0 + id) * 0.3
		velocity.y = (gy - global_position.y) * 4.0
	else: velocity.y -= 30.0 * tdt
	var saved = velocity; velocity *= (tdt / maxf(dt, 0.0001)) if not flying else 1.0
	velocity.y = saved.y
	move_and_slide()
	# separation
	for o in game.enemies:
		if o == self or not o.alive: continue
		var dv: Vector3 = global_position - o.global_position; dv.y = 0; var dd = dv.length(); var m: float = radius + o.radius
		if dd < m and dd > 0.01: global_position += dv / dd * (m - dd) * 0.5
	rotation.y = yaw
	if state in ["idle", "chase"]:
		if mv > speed * 0.6: _play(T.run, 1.0)
		elif absf(mv) > 0.1: _play(T.walk, 1.0)
		else: _play(T.idle, 1.0)
	if anim: anim.speed_scale = (atk_def.get("speed", 1.0) if state == "windup" else 1.0) * _tscale()
	var gc = Color(1, 0.85, 0.3) if state == "windup" else (Color(1, 1, 1) if hurt_t > 0 else Color(1, 0.2, 0.35))
	for m in glow_mats: m.emission = gc
	if frozen_t > 0 and randf() < 0.3: game.vfx.burst(global_position + Vector3(0, randf() * height, 0), Color(0.75, 0.95, 1), 2, 1, 0.5, 0.08, 1)
	return true

func _start_attack(a: Dictionary) -> void:
	atk_def = a; state = "windup"; state_t = 0.0; hits_done = 0; glinted = false; blinked = false
	cds[a.name] = a.cd * (0.7 if is_boss and phase >= 3 else 1.0)
	if not is_boss: game.attack_tokens -= 1
	_play(a.anim, a.get("speed", 1.0), true)
	var r: float = a.get("hit_r", a.range)
	if a.get("aoe", false) or a.has("rings"): ring = game.vfx.telegraph(global_position, 4.0 if a.has("rings") else r, a.hit_t, 360.0)
	elif not a.get("proj", false) and not a.has("dash") and not a.get("blink", false): ring = game.vfx.telegraph(global_position, r, a.hit_t, a.arc, yaw)

func _update_attack(dt: float, d: float) -> void:
	var a = atk_def; var t = state_t
	if t < a.hit_t - 0.12: _face(game.player.global_position, dt, 10.0 if (a.has("dash") or a.get("blink", false)) else 5.0)
	if ring and is_instance_valid(ring): ring.global_position = global_position + Vector3(0, 0.15, 0); ring.rotation.y = yaw if not (a.get("aoe", false) or a.has("rings")) else 0.0
	if not glinted and t > a.hit_t - 0.28:
		glinted = true; game.vfx.burst(global_position + Vector3(0, height * 0.9, 0), Color(1, 0.85, 0.3), 16, 3, 0.3, 0.2, 0); game.audio.sfx("glint")
	if a.has("dash") and t > a.hit_t - 0.35 and t < a.hit_t + 0.25: dash_v = Vector3(-sin(yaw), 0, -cos(yaw)) * a.dash
	else: dash_v = Vector3.ZERO
	if a.get("blink", false) and t > a.hit_t - 0.2 and not blinked:
		blinked = true; var pp: Vector3 = game.player.global_position; var back = Vector3(-sin(game.player.yaw), 0, -cos(game.player.yaw))
		game.vfx.burst(global_position + Vector3(0, 1.5, 0), Color(1, 0.3, 0.45), 30, 6, 0.4)
		global_position = pp - back * 2.5; var dv = pp - global_position; yaw = atan2(-dv.x, -dv.z)
		game.vfx.burst(global_position + Vector3(0, 1.5, 0), Color(1, 0.3, 0.45), 30, 6, 0.4)
	var times: Array = a.get("multi", [a.hit_t])
	while hits_done < times.size() and t >= times[hits_done]:
		hits_done += 1; _resolve(a)
	if t >= a.dur: state = "chase"; dash_v = Vector3.ZERO; _cancel_ring()

func _resolve(a: Dictionary) -> void:
	var g = game; var pp: Vector3 = g.player.global_position; var hit = {"d": a.d}
	if a.get("proj", false):
		var n: int = a.get("shots", 1)
		for i in n:
			var from = global_position + Vector3(0, height * 0.7, 0)
			var dir = (pp + Vector3(0, 1, 0) - from).normalized()
			if a.get("fan", false): dir = dir.rotated(Vector3.UP, (i - (n - 1) * 0.5) * 0.22)
			else: dir = dir.rotated(Vector3.UP, randf_range(-0.08, 0.08) * i)
			g.combat.spawn_projectile(self, "enemy", from, dir, "enemy", hit, Color(1, 0.3, 0.45) if is_boss else Color(1, 0.2, 0.35))
		g.audio.sfx("shot_e"); return
	if a.has("rings"):
		for k in a.rings:
			var r = 4.0 + k * 4.0
			get_tree().create_timer(k * 0.38).timeout.connect(func():
				if not alive: return
				g.vfx.shock(global_position, Color(1, 0.3, 0.45), r, 0.4); g.shake(0.4)
				var dd = Vector2(pp.x - global_position.x, pp.z - global_position.z).length()
				var cur: Vector3 = g.player.global_position; dd = Vector2(cur.x - global_position.x, cur.z - global_position.z).length()
				if absf(dd - r) < 2.2 and cur.y - global_position.y < 2.0: g.hit_player(self, hit))
		return
	var r: float = a.get("hit_r", a.range) + 0.5
	var dv = pp - global_position; dv.y = 0; var dd = dv.length()
	if a.get("aoe", false): g.vfx.shock(global_position, Color(1, 0.5, 0.3), r, 0.5); g.vfx.burst(global_position + Vector3(0, 0.3, 0), Color(1, 0.65, 0.4), 40, 10, 0.5, 0.15); g.shake(0.6)
	else: g.vfx.slash(global_position + Vector3(0, height * 0.55, 0), yaw, Color(1, 0.3, 0.45) if is_boss else Color(1, 0.35, 0.25), "slashH", r * 0.9, 0.2)
	var inside = dd < r and absf(pp.y - global_position.y) < 3.0 + height * 0.4
	if inside and a.get("arc", 360.0) < 360.0 and dd > 0.8:
		if Vector3(-sin(yaw), 0, -cos(yaw)).angle_to(dv) > deg_to_rad(a.arc) * 0.5: inside = false
	if inside: g.hit_player(self, hit)
	for u in g.party:
		if u != g.player and u.alive and u.global_position.distance_to(global_position) < r: u.take_hit(atk * a.d * 0.6)
