class_name PartyMember
extends CharacterBody3D
## A squad member: player-controlled when active, AI companion otherwise (all four fight on the field).
var game
var id = ""
var def: Dictionary
var element = "physical"
var level = 1
var xp = 0
var skill_lv = 1
var gear = {}
var stats = {}
var max_hp = 1000
var hp = 1000.0
var defense = 50.0
var energy = 0.0
var alive = true
var is_party = true
var radius = 0.4
var height = 1.6
var mass = 1.0
var invuln = 0.0
var hurt_t = 0.0
var buff_t = 0.0
var shield = 0.0
var combat_t = 0.0
var skill_cd = 0.0
var yaw = 0.0
var move: Dictionary = {}
var move_t = 0.0
var move_kind = ""
var hit_idx = 0
var combo_idx = 0
var combo_timer = 0.0
var buffer = 0.0
var dodge_t = 9.0
var dodge_dir = Vector3.ZERO
var current_target = null
var ai_t = 0.0
var ai_target = null
var follow_slot = 0
var visual: CharVisual
var knock = Vector3.ZERO
var grounded = true
var speed_now = 0.0
var aura = null
var air_t = 0.0

func setup(g, char_id: String, save: Dictionary) -> void:
	game = g; id = char_id; def = CharDB.CHARS[id]; element = def.element
	level = save.get("level", 1); xp = save.get("xp", 0); skill_lv = save.get("skill_lv", 1); gear = save.get("gear", {}); energy = save.get("energy", 0.0)
	recalc(); hp = max_hp
	collision_layer = 2; collision_mask = 1
	var cs = CollisionShape3D.new(); var cap = CapsuleShape3D.new(); cap.radius = radius; cap.height = height; cs.shape = cap; cs.position.y = height * 0.5; add_child(cs)
	visual = CharVisual.new(); add_child(visual)
	visual.setup(def.model, def.weapon, CharDB.ELEMENTS[element].color)
	floor_snap_length = 0.6; floor_max_angle = deg_to_rad(50)

func recalc() -> void:
	stats = CharDB.stats_for(id, level, gear); max_hp = stats.hp; defense = stats.def

func xp_needed() -> int: return int(120 * pow(level, 1.45))
func add_xp(n: int) -> bool:
	xp += n; var up = false
	while xp >= xp_needed() and level < 80: xp -= xp_needed(); level += 1; up = true
	if up: var r = hp / max_hp; recalc(); hp = max_hp * r
	return up
func serialize() -> Dictionary: return {"level": level, "xp": xp, "skill_lv": skill_lv, "gear": gear, "energy": energy}

func place(p: Vector3, y := 0.0) -> void:
	global_position = p; yaw = y; velocity = Vector3.ZERO; rotation.y = yaw

# ---------------- moves ----------------
func start_move(m: Dictionary, kind: String) -> void:
	move = m; move_kind = kind; move_t = 0.0; hit_idx = 0
	visual.play(m.anim, m.get("speed", 1.0), 0.08, true)
	if m.get("invuln", false): invuln = maxf(invuln, m.dur * 0.8)
	if m.has("heal"): game.heal_party(m.heal)
	if m.has("shield"):
		for u in game.party: if u.alive: u.shield = u.max_hp * m.shield
	if m.has("energy_team"):
		for u in game.party: u.energy = minf(100.0, u.energy + m.energy_team)
	if m.has("air"): velocity.y = m.air

func can_cancel() -> bool: return move.is_empty() or move_t >= move.get("cancel", move.dur)

func attack() -> void:
	if hurt_t > 0: return
	if not move.is_empty() and move_kind == "combo" and not can_cancel(): buffer = 0.35; return
	if not move.is_empty() and move_kind != "combo" and not can_cancel(): return
	var combo = CharDB.combo(def.combo)
	if combo_timer <= 0: combo_idx = 0
	var m: Dictionary = combo[combo_idx % combo.size()]; combo_idx = (combo_idx + 1) % combo.size()
	auto_face(9.0); start_move(m, "combo"); combo_timer = m.dur + 0.55; buffer = 0.0
	game.audio.sfx("shot" if def.weapon in ["pistols", "staff"] else "swing")

func skill() -> bool:
	if skill_cd > 0 or hurt_t > 0 or (not move.is_empty() and not can_cancel() and move_kind != "combo"): return false
	auto_face(14.0); start_move(def.skill.move, "skill"); skill_cd = def.skill.cd * (1.0 - (skill_lv - 1) * 0.04)
	energy = minf(100.0, energy + 12.0); game.audio.sfx("skill")
	return true

func ult() -> bool:
	if energy < 100.0 or hurt_t > 0: return false
	energy = 0.0; auto_face(20.0); start_move(def.ult.move, "ult"); invuln = def.ult.move.dur + 0.3
	game.on_ultimate(self); return true

func dodge(dir: Vector3) -> bool:
	if move_kind == "ult" and not move.is_empty(): return false
	if not game.use_stamina(22.0): return false
	if dir.length_squared() < 0.01: dir = global_transform.basis.z # backstep
	else: yaw = atan2(-dir.x, -dir.z)
	dodge_dir = dir.normalized(); dodge_t = 0.0; invuln = 0.32
	start_move({"anim": "Roll", "speed": 2.4, "dur": 0.55, "cancel": 0.4}, "dodge")
	game.audio.sfx("dodge"); return true

func switch_in() -> void:
	var s: Dictionary = def.switch
	var h = s.duplicate(); h["t"] = 0.25
	auto_face(12.0); start_move({"anim": "NinjaJump_Land", "speed": 1.6, "dur": 0.6, "hits": [h]}, "switch"); invuln = 0.5
	if s.has("heal"): game.heal_party(s.heal)

func auto_face(r: float) -> void:
	var t = game.lock_target if game.lock_target and game.lock_target.alive else game.nearest_enemy(global_position, r, game.move_dir if game.is_active(self) else Vector3.ZERO)
	if t:
		var d: Vector3 = t.global_position - global_position; yaw = atan2(-d.x, -d.z); current_target = t
	elif game.is_active(self) and game.move_dir.length_squared() > 0.1:
		yaw = atan2(-game.move_dir.x, -game.move_dir.z); current_target = null

func take_hit(amount: float, from = null) -> bool:
	if not alive or invuln > 0: return false
	var dmg = int(amount * (200.0 / (200.0 + defense)))
	if shield > 0: var ab = minf(shield, dmg); shield -= ab; dmg -= int(ab)
	hp -= dmg; combat_t = 6.0
	game.vfx.number(global_position + Vector3(0, 2.0, 0), dmg, Color(1, 0.35, 0.4))
	if hp <= 0:
		hp = 0; alive = false; move = {}; visual.play("Death01", 1.0, 0.1, true); game.on_unit_down(self); return true
	if move_kind != "ult" and dmg > max_hp * 0.06:
		start_move({"anim": "Hit_Chest", "speed": 1.0, "dur": 0.4}, "hurt"); hurt_t = 0.35
	invuln = 0.45; return true

func revive(frac := 0.5) -> void:
	alive = true; hp = max_hp * frac; move = {}; visual.play("Idle", 1.0, 0.2, true)

func _fwd() -> Vector3: return Vector3(-sin(yaw), 0, -cos(yaw))

func update_move(dt: float) -> void:
	if move.is_empty(): return
	var prev = move_t; move_t += dt
	if move.has("lunge"):
		var L: Array = move.lunge
		if move_t >= L[0] and prev <= L[1]:
			var sp: float = L[2]
			if sp > 0 and current_target and current_target.alive:
				if global_position.distance_to(current_target.global_position) - current_target.radius - 1.2 < 0.3: sp = 0.0
			knock += _fwd() * sp * 0.0 # handled below as velocity add
			velocity.x += _fwd().x * sp * 0.6; velocity.z += _fwd().z * sp * 0.6
	if move_kind == "dodge":
		var k = 1.0 - move_t / move.dur; dodge_t += dt
		velocity.x = dodge_dir.x * (18.0 * k * k + 3.0); velocity.z = dodge_dir.z * (18.0 * k * k + 3.0)
	if move.has("hits"):
		var hits: Array = move.hits
		while hit_idx < hits.size() and move_t >= hits[hit_idx].t:
			resolve_hit(hits[hit_idx]); hit_idx += 1
	if move_t >= move.dur:
		var was_combo = move_kind == "combo"
		move = {}; move_kind = ""
		if buffer > 0 and was_combo: attack()

func resolve_hit(h: Dictionary) -> void:
	var vfx: VFX = game.vfx
	var col: Color = CharDB.ELEMENTS[h.get("el", element)].color
	var origin = global_position + Vector3(0, 1.0, 0)
	var fwd = _fwd()
	if h.has("proj"):
		var from = visual.tip_position() if h.proj == "bullet" else origin + fwd * 0.6 + Vector3(0, 0.3, 0)
		var dir = fwd
		var t = current_target if current_target and current_target.alive else game.nearest_enemy(global_position, 30.0, fwd)
		if t: dir = (t.global_position + Vector3(0, t.height * 0.55, 0) - from).normalized()
		game.combat.spawn_projectile(self, "ally", from, dir, h.proj, h, col if h.has("el") else CharDB.ELEMENTS[element].color)
		vfx.burst(from, col, 6, 4, 0.15, 0.08, 0)
		return
	if h.get("turret", false): game.combat.spawn_turret(self, global_position + fwd * 1.5, h.d); vfx.burst(origin, col, 30, 6); return
	if h.get("chain", false): game.combat.chain(self, h, global_position, 5); return
	var fx: String = h.get("fx", "")
	match fx:
		"slashH", "slashB", "slashV", "slashUp", "spin", "moonSlash", "thrust":
			vfx.slash(origin, yaw, Color(0.85, 0.75, 1.0) if fx == "moonSlash" else col, fx, h.r * (1.0 if fx == "moonSlash" else 0.95), 0.45 if fx == "moonSlash" else 0.22)
			if fx == "moonSlash": game.shake(1.0); vfx.shock(global_position, Color(0.7, 0.5, 1), 14, 0.6)
		"thrustBig": vfx.burst(origin + fwd * h.r * 0.8, col, 40, 8, 0.35, 0.14, 0); vfx.slash(origin, yaw, col, "thrust", h.r, 0.2)
		"nova": vfx.sphere(global_position + Vector3(0, 0.5, 0), col, h.r, 0.5); vfx.shock(global_position, col, h.r * 1.2, 0.6); vfx.burst(global_position + Vector3(0, 0.5, 0), col, 160, 18, 0.9, 0.2, -4); vfx.pillar(global_position, Color(1, 0.7, 0.4), 14, h.r * 0.5, 0.7); game.shake(1.4); vfx.flash(origin, col, 16, 0.4)
		"quake": vfx.shock(global_position, Color(0.95, 0.88, 0.75), h.r, 0.45); vfx.burst(global_position + Vector3(0, 0.2, 0), Color(0.85, 0.78, 0.65), 50, 10, 0.5, 0.15, -10); game.shake(0.8)
		"burst", "voidPull", "heal", "flux":
			vfx.sphere(origin, col, h.r * 0.7, 0.3); vfx.burst(origin, col, 50, 10, 0.5, 0.14, 0); vfx.shock(global_position, col, h.r, 0.35)
			if fx == "heal": vfx.pillar(global_position, Color(0.6, 1, 0.8), 6, 3, 0.8)
		"iceRain":
			var c: Vector3 = current_target.global_position if current_target and current_target.alive else global_position + fwd * 5.0
			for k in 3:
				var p = c + Vector3(randf_range(-4, 4), 0, randf_range(-4, 4)); p.y = Terrain.height_at(p.x, p.z)
				vfx.pillar(p, Color(0.75, 0.95, 1), 18, 0.6, 0.4); vfx.burst(p + Vector3(0, 0.3, 0), Color(0.75, 0.95, 1), 18, 8, 0.4)
			game.shake(0.3)
		"eclipse": vfx.sphere(origin, Color(0.25, 0.05, 0.4), h.r, 1.0); game.eclipse(1.6)
		"pillar": vfx.pillar(global_position, Color(1, 0.95, 0.7), 40, h.r * 0.5, 1.2); vfx.burst(global_position + Vector3(0, 1, 0), Color(1, 1, 0.9), 120, 14, 1.0, 0.2, 4); game.shake(0.8); vfx.flash(origin, Color(1, 0.95, 0.7), 16, 0.5)
	var center = global_position
	if fx == "iceRain" and current_target and current_target.alive: center = current_target.global_position
	var n: int = game.combat.sweep(self, h, center, yaw, game.enemies)
	if n > 0:
		game.audio.sfx("hit_heavy" if h.get("heavy", false) else "hit")
		if h.get("heavy", false): game.hitstop(0.08); game.shake(0.5)
		else: game.hitstop(0.03)
		vfx.flash(origin, col, 4.0, 0.1)

# ---------------- per frame ----------------
func tick(dt: float, controlled: bool) -> void:
	skill_cd = maxf(0.0, skill_cd - dt); combo_timer -= dt; buffer -= dt
	invuln -= dt; hurt_t -= dt; buff_t -= dt; combat_t -= dt
	if not alive:
		velocity.x = 0; velocity.z = 0; velocity.y -= 30 * dt; move_and_slide(); return
	if combat_t <= 0 and not game.in_combat: hp = minf(max_hp, hp + max_hp * 0.02 * dt)
	var spd = 0.0
	if controlled: spd = _controlled(dt)
	else: spd = _ai(dt)
	update_move(dt)
	# physics
	velocity.y -= 30.0 * dt
	velocity += knock; knock = Vector3.ZERO
	move_and_slide()
	var was = grounded; grounded = is_on_floor()
	if grounded and not was and air_t > 0.4: game.audio.sfx("land")
	air_t = 0.0 if grounded else air_t + dt
	if global_position.y < Terrain.height_at(global_position.x, global_position.z) - 2.0:
		global_position.y = Terrain.height_at(global_position.x, global_position.z) + 0.5
	# friction for non-input horizontal velocity
	if move.is_empty() or move_kind != "dodge":
		var target_h = Vector3.ZERO
		if spd > 0: target_h = _fwd() * spd
		velocity.x = lerpf(velocity.x, target_h.x, 1.0 - exp(-12.0 * dt)); velocity.z = lerpf(velocity.z, target_h.z, 1.0 - exp(-12.0 * dt))
	rotation.y = lerp_angle(rotation.y, yaw, 1.0 - exp(-18.0 * dt))
	speed_now = spd
	_animate()

func _animate() -> void:
	if not move.is_empty(): return
	if not grounded and air_t > 0.15: visual.play("Jump", 1.0, 0.2); return
	if speed_now > 8.0: visual.play("Sprint", 1.1, 0.2)
	elif speed_now > 0.5: visual.play("Jog_Fwd", speed_now / 6.0, 0.2)
	elif game.in_combat: visual.play("Pistol_Idle" if def.weapon == "pistols" else ("Spell_Simple_Idle" if def.weapon == "staff" else "Sword_Idle"), 1.0, 0.25)
	else: visual.play("Idle", 1.0, 0.3)

func _controlled(dt: float) -> float:
	var inp = game.inp; var md: Vector3 = game.move_dir
	if inp.consume("dodge"): dodge(md)
	if inp.consume("attack"): attack()
	if inp.consume("skill"): skill()
	if inp.consume("ult"): ult()
	if inp.consume("jump") and grounded and move.is_empty(): velocity.y = 9.5; visual.play("Jump_Start", 1.6, 0.05, true); game.audio.sfx("jump")
	var spd = 0.0
	var free = move.is_empty() or (move_kind == "combo" and move_t > move.get("cancel", 9.0) and md.length_squared() > 0.1 and buffer <= 0)
	if free:
		if move_kind == "combo": move = {}; move_kind = ""
		if md.length_squared() > 0.01:
			var sprint: bool = inp.held("sprint") and game.use_stamina(dt * 14.0, true)
			spd = (10.5 if sprint else 6.0) * minf(1.0, md.length())
			yaw = lerp_angle(yaw, atan2(-md.x, -md.z), 1.0 - exp(-14.0 * dt))
	return spd

func _ai(dt: float) -> float:
	var leader = game.player; var spd = 0.0; ai_t -= dt
	if ai_target == null or not ai_target.alive or ai_target.global_position.distance_to(leader.global_position) > 30.0:
		ai_target = game.nearest_enemy(leader.global_position, 26.0) if game.in_combat else null
	var dl = global_position.distance_to(leader.global_position)
	if dl > 45.0: place(leader.global_position + Vector3(randf_range(-2, 2), 0.5, randf_range(-2, 2)), leader.yaw); return 0.0
	if not move.is_empty(): return 0.0
	if ai_target:
		var t = ai_target; var d: float = global_position.distance_to(t.global_position)
		var ranged: bool = def.weapon in ["pistols", "staff"]
		var want: float = 9.0 if ranged else 1.6 + t.radius
		var dv: Vector3 = t.global_position - global_position
		yaw = lerp_angle(yaw, atan2(-dv.x, -dv.z), 1.0 - exp(-10.0 * dt))
		if d > want + 0.5: spd = 7.0
		elif ai_t <= 0:
			current_target = t
			if skill_cd <= 0 and randf() < 0.25: start_move(def.skill.move, "skill"); skill_cd = def.skill.cd * 1.6
			else:
				var combo = CharDB.combo(def.combo); var m: Dictionary = combo[combo_idx % combo.size()]; combo_idx += 1; start_move(m, "combo")
			ai_t = randf_range(0.15, 0.55)
	else:
		var slots = [Vector2(-1.8, 1.6), Vector2(1.8, 1.6), Vector2(0, 3.2)]; var s: Vector2 = slots[follow_slot % 3]
		var b = Basis(Vector3.UP, leader.yaw)
		var target: Vector3 = leader.global_position + b * Vector3(s.x, 0, s.y)
		var dv = target - global_position; dv.y = 0
		if dv.length() > 0.8: spd = minf(dv.length() * 2.2, 11.0); yaw = lerp_angle(yaw, atan2(-dv.x, -dv.z), 1.0 - exp(-8.0 * dt))
	return spd
