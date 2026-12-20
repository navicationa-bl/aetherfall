extends Node
## Automated playthrough for testing: drives the story from start to epilogue and logs progress.
var game
var t = 0.0
var last = ""
var f = 0
var prod_done = {}
func _ready() -> void:
	game.bot_mode = true; game.credits = 99999
	for k in ["ferrium_ingot", "ferrium_ore", "aurite_ingot"]: game.inventory[k] = 500
	print("[bot] started")
var real_last := 0
func _process(dt: float) -> void:
	f += 1; t += dt
	if Time.get_ticks_msec() - real_last > 10000:
		real_last = Time.get_ticks_msec()
		print("[bot] heartbeat t=%.0f fps=%d enemies=%d ts=%.2f proj=%d step=%d/%d" % [t, Engine.get_frames_per_second(), game.enemies.size(), Engine.time_scale, game.combat.projectiles.size(), game.story.c, game.story.s])
	var g = game; var st = g.story.step()
	for u in g.party:
		u.invuln = 1.0
		if not u.alive: u.revive(1.0)
	if g.ui.dlg_queue != null: g.ui.finish_dialog()
	if g.ui.menu_name != "": g.ui.close_menu()
	if g.ui.blockers.has("go"): g.ui.block("go", false); g.respawn()
	var key = "%d/%d" % [g.story.c, g.story.s]
	if key != last: last = key; print("[bot] t=%.0f step %s %s kills=%d lvl=%d" % [t, key, (st.type if st else "-"), g.stats.get("kills", 0), g.player.level])
	if g.story.c >= 4: print("[bot] REACHED EPILOGUE t=%.0f" % t); get_tree().quit(); return
	if t > 2400: print("[bot] TIMEOUT"); get_tree().quit(); return
	if st == null: return
	var pl = g.player
	var fighting = false
	for r in g.world.rifts: if r.active: fighting = true
	if st.type in ["kill", "boss"] or fighting:
		var tgt = null
		for e in g.enemies:
			if e.alive and (st.type == "boss" or e.tag == st.get("tag", "") or (fighting and e.tag.begins_with("rift"))): tgt = e; break
		if tgt:
			if pl.global_position.distance_to(tgt.global_position) > 4.0: pl.global_position = tgt.global_position + Vector3(2.5, 0.5, 0)
			var dv: Vector3 = tgt.global_position - pl.global_position; pl.yaw = atan2(-dv.x, -dv.z)
			g.inp.pressed["attack"] = true
			if f % 20 == 0: g.inp.pressed["skill"] = true
			if f % 50 == 0: g.inp.pressed["ult"] = true
			if f % 90 == 0: g.swap_cd = 0; g.swap_to((f / 90) % g.party.size())
		elif st.type == "boss" and pl.global_position.distance_to(Vector3(st.at[0], pl.global_position.y, st.at[1])) > 30: g.teleport(st.at[0] + 8, st.at[1] + 8)
	match st.type:
		"talk": for n in g.npcs: if n.id == st.npc: g.talk_to(n)
		"goto": g.teleport(st.target[0], st.target[1])
		"rift":
			for r in g.world.rifts:
				if r.id == st.id and not r.active:
					if pl.global_position.distance_to(r.pos) > 20: g.teleport(r.pos.x + 3, r.pos.z)
					g.start_rift(r)
		"build": _build(st.building)
		"produce": _produce(st.item)
func _build(b: String) -> void:
	var F = game.factory
	match b:
		"pylon": for p in [[24, 2], [16, 4], [8, 10], [6, 6], [6, 18], [16, 18], [36, 4], [44, 8], [42, 16], [30, 16]]: F.place("pylon", p[0], p[1], 0)
		"extractor": F.place("extractor", 5, 4, 1); F.place("extractor", 3, 19, 1)
		"smelter": for i in range(6, 10): F.place("conveyor", i, 4, 1)
		"depot": pass
		"assembler": pass
	if b == "smelter": F.place("smelter", 10, 4, 1); F.place("conveyor", 11, 4, 1)
	if b == "depot": F.place("depot", 12, 4, 0)
	if b == "assembler":
		for i in range(4, 7): F.place("conveyor", i, 19, 1)
		F.place("smelter", 7, 19, 1); F.place("conveyor", 8, 19, 1); F.place("assembler", 9, 19, 1); F.place("conveyor", 10, 19, 1); F.place("assembler", 11, 19, 1)
		var a = F.at(11, 19); if a: a.recipe = 1
		F.place("conveyor", 12, 19, 1); F.place("depot", 13, 19, 0)
func _produce(item: String) -> void:
	var F = game.factory
	if prod_done.has(item): 
		if item == "silver_core" and f % 30 == 0:
			var a = F.at(36, 22); if a and int(a.buf.get("aether_cell", 0)) < 2: a.buf["aether_cell"] = int(a.buf.get("aether_cell", 0)) + 1
		if item == "aether_cell" and f % 40 == 0:
			var a = F.at(11, 19); if a and int(a.buf.get("aurite_ingot", 0)) < 3: a.buf["aurite_ingot"] = int(a.buf.get("aurite_ingot", 0)) + 1
		return
	prod_done[item] = true
	if item == "silver_core":
		# argentum node at (40,80) -> tile (44,22)
		F.place("pylon", 40, 20, 0); F.place("extractor", 44, 22, 3); F.place("conveyor", 43, 22, 3); F.place("conveyor", 42, 22, 3); F.place("smelter", 41, 22, 3)
		F.place("conveyor", 40, 22, 3); F.place("conveyor", 39, 22, 3); F.place("conveyor", 38, 22, 3); F.place("conveyor", 37, 22, 3); F.place("assembler", 36, 22, 3); var a = F.at(36, 22); if a: a.recipe = 2
		F.place("conveyor", 35, 22, 3); F.place("depot", 34, 22, 0)
