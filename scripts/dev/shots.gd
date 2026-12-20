extends Node
## Screenshot tour for visual QA (saves to user://shots/).
var game
var i = 0
var f = 0
var list = [
	["outpost_day", Vector3(6, 0, -14), 10.0, 2.6, 0.25, ""],
	["combat", Vector3(4, 0, -60), 16.5, 0.6, 0.2, "fight"],
	["city_night", Vector3(292, 0, 0), 21.0, PI, 0.12, ""],
	["palace", Vector3(-280, 0, -200), 17.6, 0.0, 0.15, ""],
	["wilds", Vector3(-120, 0, 200), 8.5, 2.2, 0.18, ""],
	["factory", Vector3(0, 0, 50), 12.0, 0.0, 0.5, "build"],
]
func _ready() -> void: DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://shots"))
func _process(_dt: float) -> void:
	if i >= list.size(): print("[shots] done"); get_tree().quit(); return
	var s: Array = list[i]; var g = game
	if g.ui.dlg_queue != null: g.ui.finish_dialog()
	if f == 0:
		if g.mode == "build": g.toggle_build(false)
		g.teleport(s[1].x, s[1].z); g.world.sky.set_time(s[2]); g.cam_yaw = s[3]; g.cam_pitch = s[4]; g.cam_dist = 7.0
		if s[5] == "fight":
			for k in 3: g.spawn_enemy(["husk", "knight", "drone"][k], 3, s[1] + Vector3(k * 2 - 2, 0, -6), {"aggro": true})
			for u in g.party: u.invuln = 99
		if s[5] == "build":
			var F = g.factory
			for p in [[24, 2], [16, 4], [8, 10]]: F.place("pylon", p[0], p[1], 0, true)
			F.place("extractor", 5, 4, 1, true); for k in range(6, 10): F.place("conveyor", k, 4, 1, true)
			F.place("smelter", 10, 4, 1, true); F.place("conveyor", 11, 4, 1, true); F.place("depot", 12, 4, 0, true)
			g.toggle_build(true)
	if f % 6 == 0: print("[shots] frame ", f, " ", s[0])
	if s[5] == "fight" and f > 8 and f % 4 == 0:
		g.inp.pressed["attack"] = true
		if f == 24: g.inp.pressed["skill"] = true
	f += 1
	if f == 36:
		get_viewport().get_texture().get_image().save_png("user://shots/%s.png" % s[0]); print("[shots] ", s[0]); i += 1; f = 0
