extends Node
## Entry point: loading screen → title → game. Command-line dev flags (after "--"):
##   --q=low|medium|high   --new   --autostart   --bot (auto-play story)   --shots (screenshot tour)
var game: Game
var ui: UI
var args = {}

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		var kv = a.trim_prefix("--").split("=", true, 1); args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	if args.has("new"): Game.reset_save()
	game = Game.new(); game.name = "Game"; add_child(game); game.load_settings()
	ui = UI.new(); ui.game = game; game.ui = ui; add_child(ui)
	ui.show_loading()
	await get_tree().process_frame
	await game.init_game(func(p, t): ui.set_loading(p, t))
	ui.make_portraits()
	await get_tree().process_frame
	if args.has("autostart") or args.has("bot") or args.has("shots"): _start(false)
	else: ui.show_title(Game.has_save(), _start)

func _start(fresh: bool) -> void:
	if fresh:
		Game.reset_save(); get_tree().reload_current_scene(); return
	ui.hide_title(); game.start()
	if args.has("bot"): var b = preload("res://scripts/dev/bot.gd").new(); b.game = game; add_child(b)
	if args.has("shots"): var s = preload("res://scripts/dev/shots.gd").new(); s.game = game; add_child(s)
