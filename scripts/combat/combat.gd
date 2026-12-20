class_name Combat
extends Node3D
## Damage formula, elemental reactions, area sweeps, projectiles and turrets.
const REACTIONS := {
	"ember+frost": {"name": "ERİME", "color": Color(1, 0.7, 0.42), "mult": 1.8},
	"ember+flux": {"name": "AŞIRI YÜK", "color": Color(1, 0.82, 0.3), "mult": 1.3, "aoe": 1.2},
	"flux+frost": {"name": "SÜPER İLETKEN", "color": Color(0.7, 0.95, 1), "mult": 1.2, "shred": true},
	"void": {"name": "ÇÖKÜŞ", "color": Color(0.78, 0.6, 1), "mult": 1.5, "pull": true},
}
var game
var projectiles = []
var turrets = []

func _key(a: String, b: String) -> String:
	if a == "void" or b == "void": return "void"
	var l = [a, b]; l.sort(); return "%s+%s" % [l[0], l[1]]

func damage(attacker, target, hit: Dictionary) -> int:
	if not target.alive or target.invuln > 0.0: return 0
	var st: Dictionary = attacker.stats
	var el: String = hit.get("el", "physical")
	var mult: float = hit.get("d", 1.0)
	if el != "physical":
		var aura = target.aura
		if aura and aura.el != el and aura.t > 0:
			var k = _key(aura.el, el)
			if REACTIONS.has(k):
				var r: Dictionary = REACTIONS[k]
				mult *= r.mult; target.aura = null
				if r.get("shred", false): target.shred_t = 8.0
				if r.get("pull", false): pull_around(target.global_position, 7.0, 9.0)
				if r.has("aoe"): aoe(attacker, target.global_position, 5.0, {"d": r.aoe, "st": 10, "kb": 4}, target)
				game.vfx.burst(target.global_position + Vector3(0, 1.2, 0), r.color, 40, 12, 0.6, 0.18)
				game.vfx.sphere(target.global_position + Vector3(0, 1.2, 0), r.color, 3.0, 0.35)
				game.vfx.text3d(target.global_position + Vector3(0, target.height + 0.3, 0), r.name, r.color)
				game.stats["reactions"] = game.stats.get("reactions", 0) + 1
		else:
			target.aura = {"el": el, "t": 7.0}
	var def: float = target.defense * (0.6 if target.shred_t > 0 else 1.0)
	var dmg: float = st.atk * mult * (1.0 + attacker.level * 0.02) * (200.0 / (200.0 + def))
	if attacker.get("buff_t") and attacker.buff_t > 0: dmg *= 1.25
	var crit = randf() < st.crit
	if crit: dmg *= 1.0 + st.crit_dmg
	if target.broken_t > 0: dmg *= 1.5
	dmg *= randf_range(0.9, 1.1)
	var d = maxi(1, int(dmg))
	target.take_damage(d, attacker, hit)
	var col: Color = CharDB.ELEMENTS.get(el, CharDB.ELEMENTS.physical).color
	game.vfx.number(target.global_position + Vector3(0, target.height * 0.85, 0), d, Color(1, 0.85, 0.3) if crit else col, crit)
	if attacker.get("is_party"):
		attacker.energy = minf(100.0, attacker.energy + (5.0 if hit.get("heavy", false) else 1.6))
		game.combo_hit()
	if hit.has("freeze") and target.alive: target.frozen_t = maxf(target.frozen_t, hit.freeze * (0.25 if target.is_boss else 1.0))
	if hit.has("slow") and target.alive: target.slow_t = hit.slow
	return d

func sweep(attacker, hit: Dictionary, origin: Vector3, yaw: float, targets: Array) -> int:
	var n = 0; var fwd = Vector3(-sin(yaw), 0, -cos(yaw)); var half = deg_to_rad(hit.get("arc", 360.0)) * 0.5
	for t in targets:
		if not t.alive: continue
		var d: Vector3 = t.global_position - origin; var dy = d.y; d.y = 0
		var dist = d.length()
		if dist > hit.get("r", 3.0) + t.radius or absf(dy) > 4.0 + t.height: continue
		if hit.get("arc", 360.0) < 360.0 and dist > 0.6 and fwd.angle_to(d) > half: continue
		damage(attacker, t, hit)
		var kb: float = hit.get("kb", 0.0)
		if kb != 0.0 and t.alive and not t.is_boss:
			var nrm: Vector3 = d.normalized() if dist > 0.05 else fwd
			t.knock += nrm * kb * 3.0 / maxf(t.mass, 0.5)
			if hit.has("up"): t.velocity.y += hit.up / maxf(t.mass, 0.5)
		n += 1
	return n

func aoe(attacker, center: Vector3, r: float, hit: Dictionary, exclude = null) -> void:
	for t in game.enemies:
		if t == exclude or not t.alive: continue
		if t.global_position.distance_to(center) < r + t.radius: damage(attacker, t, hit)

func pull_around(center: Vector3, r: float, strength: float) -> void:
	for t in game.enemies:
		if not t.alive or t.is_boss: continue
		var d: Vector3 = center - t.global_position; d.y = 0
		if d.length() < r and d.length() > 0.5: t.knock += d.normalized() * strength

func chain(attacker, hit: Dictionary, origin: Vector3, max_jumps := 5) -> void:
	var from = origin + Vector3(0, 1.2, 0); var used = {}
	for j in max_jumps:
		var best = null; var bd: float = hit.get("r", 12.0)
		for t in game.enemies:
			if not t.alive or used.has(t): continue
			var d: float = t.global_position.distance_to(from)
			if d < bd: bd = d; best = t
		if best == null: break
		used[best] = true
		var to: Vector3 = best.global_position + Vector3(0, best.height * 0.6, 0)
		game.vfx.bolt(from, to); game.vfx.burst(to, Color(1, 0.88, 0.3), 8, 6, 0.3)
		damage(attacker, best, hit); from = to

func spawn_projectile(owner, team: String, pos: Vector3, dir: Vector3, kind: String, hit: Dictionary, color: Color) -> void:
	var speed = 60.0; var life = 0.6; var radius = 0.5; var pierce = false; var homing = 0.0
	var mi = MeshInstance3D.new(); var m = StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = color * 4.0
	match kind:
		"bullet":
			var cm = CapsuleMesh.new(); cm.radius = 0.05; cm.height = 0.7; mi.mesh = cm
		"orb":
			var sm = SphereMesh.new(); sm.radius = 0.3; sm.height = 0.6; mi.mesh = sm; speed = 28.0; life = 1.4; radius = 0.8; homing = 6.0
		"wave":
			var tm = TorusMesh.new(); tm.inner_radius = 1.3; tm.outer_radius = 1.6; mi.mesh = tm; speed = 32.0; life = 0.75; radius = 2.2; pierce = true
		"enemy":
			var sm = SphereMesh.new(); sm.radius = 0.35; sm.height = 0.7; mi.mesh = sm; speed = 22.0; life = 2.2; radius = 0.6; homing = 0.6
	mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l = OmniLight3D.new(); l.light_color = color; l.omni_range = 3.0; l.light_energy = 2.0; mi.add_child(l)
	add_child(mi); mi.global_position = pos
	if kind == "wave": mi.look_at(pos + dir, Vector3.UP); mi.rotate_object_local(Vector3.RIGHT, PI * 0.5)
	elif kind == "bullet": mi.look_at(pos + dir, Vector3.UP); mi.rotate_object_local(Vector3.RIGHT, PI * 0.5)
	projectiles.append({"owner": owner, "team": team, "pos": pos, "vel": dir.normalized() * speed, "life": life, "radius": radius, "hit": hit, "node": mi, "pierce": pierce, "homing": homing, "hitset": {}, "color": color})

func spawn_turret(owner, pos: Vector3, dmg: float) -> void:
	var g = Kit.spawn(self, "res://assets/kits/scifi/Prop_AccessPoint.gltf", pos, 0.0, 1.5)
	var orb = MeshInstance3D.new(); var sm = SphereMesh.new(); sm.radius = 0.3; sm.height = 0.6; orb.mesh = sm
	var m = StandardMaterial3D.new(); m.emission_enabled = true; m.emission = Color(1, 0.88, 0.3); m.emission_energy_multiplier = 6.0; orb.material_override = m; orb.position.y = 2.2; g.add_child(orb)
	turrets.append({"owner": owner, "node": g, "orb": orb, "life": 8.0, "cd": 0.0, "dmg": dmg})

func _physics_process(dt: float) -> void:
	var sdt: float = dt * game.world_time_scale()
	for i in range(projectiles.size() - 1, -1, -1):
		var p: Dictionary = projectiles[i]; p.life -= sdt
		var targets: Array = game.enemies if p.team == "ally" else game.party
		if p.homing > 0:
			var best = null; var bd = 25.0
			for t in targets:
				if t.alive and t.global_position.distance_to(p.pos) < bd: bd = t.global_position.distance_to(p.pos); best = t
			if best: p.vel = p.vel.lerp((best.global_position + Vector3(0, best.height * 0.6, 0) - p.pos).normalized() * p.vel.length(), minf(1.0, p.homing * sdt))
		p.pos += p.vel * sdt; p.node.global_position = p.pos
		var dead: bool = p.life <= 0 or p.pos.y < Terrain.height_at(p.pos.x, p.pos.z) - 0.5
		if not dead:
			for t in targets:
				if not t.alive or p.hitset.has(t): continue
				var c: Vector3 = t.global_position + Vector3(0, t.height * 0.5, 0)
				if c.distance_to(p.pos) < p.radius + t.radius + t.height * 0.3:
					p.hitset[t] = true
					if p.team == "ally": damage(p.owner, t, p.hit)
					else: game.hit_player(p.owner, p.hit)
					game.vfx.burst(p.pos, p.color, 10, 6, 0.3)
					if not p.pierce: dead = true; break
		if dead:
			p.node.queue_free(); projectiles.remove_at(i)
	for i in range(turrets.size() - 1, -1, -1):
		var t: Dictionary = turrets[i]; t.life -= dt; t.cd -= dt; t.orb.rotate_y(dt * 4.0)
		if t.cd <= 0.0:
			t.cd = 0.35; var from: Vector3 = t.node.global_position + Vector3(0, 2.2, 0)
			var best = null; var bd = 14.0
			for e in game.enemies:
				if e.alive and e.global_position.distance_to(from) < bd: bd = e.global_position.distance_to(from); best = e
			if best:
				game.vfx.bolt(from, best.global_position + Vector3(0, best.height * 0.6, 0))
				damage(t.owner, best, {"d": t.dmg, "st": 3, "el": "flux"})
		if t.life <= 0.0: t.node.queue_free(); turrets.remove_at(i)

func clear() -> void:
	for p in projectiles: p.node.queue_free()
	projectiles.clear()
	for t in turrets: t.node.queue_free()
	turrets.clear()
