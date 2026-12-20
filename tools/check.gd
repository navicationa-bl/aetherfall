extends SceneTree
func _init():
	for p in ["res://scripts/ui/ui.gd", "res://scripts/game.gd", "res://scripts/actors/party_member.gd", "res://scripts/actors/enemy.gd", "res://scripts/factory/factory.gd", "res://scripts/combat/combat.gd", "res://scripts/combat/vfx.gd", "res://scripts/story/story_manager.gd", "res://scripts/net/net.gd", "res://scripts/world/world.gd", "res://scripts/world/regions.gd", "res://scripts/dev/bot.gd", "res://scripts/dev/shots.gd", "res://scripts/autoload/audio.gd", "res://scripts/autoload/inputs.gd", "res://scripts/actors/char_visual.gd"]:
		var s: GDScript = load(p)
		print(p, " -> ", "OK" if s and s.can_instantiate() else "FAIL")
	quit()
