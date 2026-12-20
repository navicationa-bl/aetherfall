class_name StoryManager
extends Node
## Drives chapter steps: dialogs, objectives, spawns, boss fights, rewards.
var game
var c = 0
var s = 0
var base = 0
var busy = false
var target = null
var boss_spawned = false
var loaded_base = false
var _tick_t = 0.0

func load_data(d: Dictionary) -> void:
	c = int(d.get("c", 0)); s = int(d.get("s", 0)); base = int(d.get("base", 0)); loaded_base = not d.is_empty()
func serialize() -> Dictionary: return {"c": c, "s": s, "base": base}
func chapter() -> Dictionary: return StoryDB.CHAPTERS[c]
func step():
	var st: Array = chapter().steps
	return st[s] if s < st.size() else null

func begin() -> void:
	if s == 0: game.ui.chapter_card(chapter().title)
	enter()

func _tut(key: String) -> void:
	game.ui.tutorial(StoryDB.TUTORIALS[key].touch if game.inp.is_touch else StoryDB.TUTORIALS[key].pc)

func produced_count(st: Dictionary) -> int:
	var p: Dictionary = game.factory.produced
	return int(p.get(st.item, 0)) + (int(p.get(st.alt, 0)) if st.has("alt") else 0)

func enter() -> void:
	var st = step(); target = null; busy = false
	if st == null: return
	match st.type:
		"dialog": busy = true; game.ui.dialog(st.lines, next)
		"tutorial": _tut(st.key); next(); return
		"kill":
			if st.has("tutorial"): _tut(st.tutorial)
			var live = 0
			for e in game.enemies: if e.alive and e.tag == st.tag: live += 1
			if live == 0:
				for sp in st.spawn:
					for i in sp.n:
						var a = float(i) / sp.n * TAU
						game.spawn_enemy(sp.type, sp.lvl, Vector3(sp.at[0] + cos(a) * 4, 0, sp.at[1] + sin(a) * 4), {"tag": st.tag, "aggro": true})
			target = Vector3(st.spawn[0].at[0], 0, st.spawn[0].at[1])
		"talk": var n: Dictionary = StoryDB.NPCS[st.npc]; target = Vector3(n.x, 0, n.z)
		"goto": target = Vector3(st.target[0], 0, st.target[1])
		"build":
			if st.has("tutorial"): _tut(st.tutorial)
			target = Vector3(0, 0, 56)
		"produce":
			if not loaded_base: base = produced_count(st)
			target = Vector3(0, 0, 56)
		"rift":
			for r in Layout.RIFTS: if r.id == st.id: target = Vector3(r.x, 0, r.z)
			if game.closed_rifts.has(st.id): next(); return
		"boss": target = Vector3(st.at[0], 0, st.at[1]); boss_spawned = false
		"join": game.unlock_char(st.char, true); next(); return
		"reward": game.give_reward(st); next(); return
	loaded_base = false
	game.ui.set_quest(chapter().title, quest_text(), progress_text())
	game.save_game()

func quest_text() -> String:
	var st = step(); if st == null: return ""
	return st.get("text", "...")

func progress_text() -> String:
	var st = step(); if st == null: return ""
	match st.type:
		"build": return "%d/%d" % [mini(game.factory.count(st.building), st.n), st.n]
		"produce": return "%d/%d" % [mini(produced_count(st) - base, st.n), st.n]
		"kill":
			var live = 0
			for e in game.enemies: if e.alive and e.tag == st.tag: live += 1
			return "Kalan: %d" % live
	return ""

func next() -> void:
	s += 1; base = 0
	if s >= chapter().steps.size():
		if c < StoryDB.CHAPTERS.size() - 1: c += 1; s = 0; game.audio.sfx("quest"); game.ui.chapter_card(chapter().title)
		else: s = chapter().steps.size() - 1
	elif step().type != "dialog": game.audio.sfx("quest")
	enter()

func on_talk(npc: String) -> bool:
	var st = step()
	if st and st.type == "talk" and st.npc == npc: next(); return true
	return false
func on_rift_closed(id: String) -> void:
	var st = step(); if st and st.type == "rift" and st.id == id: next()
func on_boss_killed(t: String) -> void:
	var st = step(); if st and st.type == "boss" and st.boss == t: next()

func tick(dt: float) -> void:
	if busy: return
	var st = step(); if st == null: return
	var p: Vector3 = game.player.global_position
	match st.type:
		"kill":
			var any = false
			for e in game.enemies: if e.alive and e.tag == st.tag: any = true
			if not any: next(); return
		"goto": if Vector2(p.x - st.target[0], p.z - st.target[1]).length() < st.r: next(); return
		"build": if game.factory.count(st.building) >= st.n: next(); return
		"produce": if produced_count(st) - base >= st.n: next(); return
		"boss":
			var near = Vector2(p.x - st.at[0], p.z - st.at[1]).length() < 55
			var alive = false
			for e in game.enemies: if e.alive and e.type == st.boss: alive = true
			if near and not boss_spawned and not alive: boss_spawned = true; game.spawn_boss(st.boss, st.lvl, Vector3(st.at[0], 0, st.at[1]))
			if boss_spawned and not alive and game.boss_active == null: boss_spawned = false
	_tick_t += dt
	if _tick_t > 0.5: _tick_t = 0.0; game.ui.set_quest(chapter().title, quest_text(), progress_text())
