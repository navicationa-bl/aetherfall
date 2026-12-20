class_name CharVisual
extends Node3D
## Loads a VRoid VRM character, binds the shared retargeted UAL animation library, crossfades animations, attaches weapons.
static var _lib: AnimationLibrary
static var _models = {}
var model: Node3D
var skeleton: Skeleton3D
var anim: AnimationPlayer
var current = ""
var weapon_root: Node3D
var off_root: Node3D
var glow_mat: StandardMaterial3D
var tip: Node3D

static func shared_library() -> AnimationLibrary:
	if _lib: return _lib
	_lib = AnimationLibrary.new()
	for p in ["res://assets/animations/ual1.glb", "res://assets/animations/ual2.glb"]:
		var n: Node = load(p).instantiate()
		var ap: AnimationPlayer = n.find_child("AnimationPlayer", true, false)
		var src = ap.get_animation_library(&"")
		for a in src.get_animation_list():
			if not _lib.has_animation(a): _lib.add_animation(a, src.get_animation(a))
		n.free()
	return _lib

func setup(model_name: String, weapon: String, glow: Color, scale_ := 1.0) -> void:
	if not _models.has(model_name): _models[model_name] = load("res://assets/characters/%s.vrm" % model_name)
	model = _models[model_name].instantiate(); add_child(model)
	model.rotation.y = PI # VRM faces +Z; our forward is -Z
	model.scale = Vector3.ONE * scale_
	skeleton = model.find_child("GeneralSkeleton", true, false)
	anim = AnimationPlayer.new(); model.add_child(anim); anim.root_node = anim.get_path_to(model)
	anim.add_animation_library(&"", shared_library())
	anim.playback_default_blend_time = 0.15
	for mi in model.find_children("*", "MeshInstance3D", true, false): (mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	glow_mat = StandardMaterial3D.new(); glow_mat.albedo_color = glow; glow_mat.emission_enabled = true; glow_mat.emission = glow; glow_mat.emission_energy_multiplier = 4.0
	_attach_weapon(weapon)
	play("Idle")

func _bone_attach(bone: String) -> BoneAttachment3D:
	var ba = BoneAttachment3D.new(); ba.bone_name = bone; skeleton.add_child(ba); return ba

func _mat(c: Color, metal := 0.9, rough := 0.25) -> StandardMaterial3D:
	var m = StandardMaterial3D.new(); m.albedo_color = c; m.metallic = metal; m.roughness = rough; return m

func _attach_weapon(kind: String) -> void:
	if not skeleton: return
	var hand = _bone_attach("RightHand")
	weapon_root = Node3D.new(); hand.add_child(weapon_root)
	# weapon local axis: blade along +Y; rotate so blade points forward out of the fist
	weapon_root.rotation_degrees = Vector3(0, 0, -90); weapon_root.position = Vector3(0.0, 0.07, 0.02)
	tip = Node3D.new(); weapon_root.add_child(tip)
	match kind:
		"sword", "greatsword":
			var s = 1.0 if kind == "sword" else 1.75
			var w = Kit.spawn(weapon_root, "res://assets/kits/props/Sword_Bronze.gltf", Vector3(0, -0.05 * s, 0), 0.0, s)
			for mi in w.find_children("*", "MeshInstance3D", true, false): (mi as MeshInstance3D).material_override = _mat(Color(0.82, 0.84, 0.9) if kind == "sword" else Color(0.45, 0.47, 0.52))
			var edge = MeshInstance3D.new(); var bm = BoxMesh.new(); bm.size = Vector3(0.02, 0.72 * s, 0.03); edge.mesh = bm; edge.material_override = glow_mat; edge.position = Vector3(0.05 * s, 0.5 * s, 0); weapon_root.add_child(edge)
			tip.position.y = 0.9 * s
		"lance":
			var shaft = MeshInstance3D.new(); var cm = CylinderMesh.new(); cm.top_radius = 0.022; cm.bottom_radius = 0.022; cm.height = 2.0; shaft.mesh = cm; shaft.material_override = _mat(Color(0.15, 0.17, 0.22), 0.6, 0.4); shaft.position.y = 0.4; weapon_root.add_child(shaft)
			var head = MeshInstance3D.new(); var pm = CylinderMesh.new(); pm.top_radius = 0.0; pm.bottom_radius = 0.07; pm.height = 0.5; pm.radial_segments = 4; head.mesh = pm; head.material_override = _mat(Color(0.8, 0.9, 1.0)); head.position.y = 1.62; weapon_root.add_child(head)
			var ring = MeshInstance3D.new(); var tm = TorusMesh.new(); tm.inner_radius = 0.06; tm.outer_radius = 0.085; ring.mesh = tm; ring.material_override = glow_mat; ring.position.y = 1.32; weapon_root.add_child(ring)
			tip.position.y = 1.85
		"scythe":
			var shaft = MeshInstance3D.new(); var cm = CylinderMesh.new(); cm.top_radius = 0.022; cm.bottom_radius = 0.022; cm.height = 1.9; shaft.mesh = cm; shaft.material_override = _mat(Color(0.08, 0.06, 0.1), 0.5, 0.3); shaft.position.y = 0.45; weapon_root.add_child(shaft)
			var blade = MeshInstance3D.new(); var pr = PrismMesh.new(); pr.size = Vector3(1.0, 0.22, 0.02); pr.left_to_right = 0.0; blade.mesh = pr; blade.material_override = _mat(Color(0.9, 0.92, 1.0), 1.0, 0.12)
			blade.position = Vector3(0.48, 1.3, 0); blade.rotation.z = -0.25; weapon_root.add_child(blade)
			var edge = MeshInstance3D.new(); var bm = BoxMesh.new(); bm.size = Vector3(0.95, 0.02, 0.03); edge.mesh = bm; edge.material_override = glow_mat; edge.position = Vector3(0.48, 1.2, 0); edge.rotation.z = -0.25; weapon_root.add_child(edge)
			tip.position = Vector3(0.9, 1.15, 0)
		"staff":
			var shaft = MeshInstance3D.new(); var cm = CylinderMesh.new(); cm.top_radius = 0.025; cm.bottom_radius = 0.02; cm.height = 1.7; shaft.mesh = cm; shaft.material_override = _mat(Color(0.85, 0.75, 0.45), 0.9, 0.3); shaft.position.y = 0.35; weapon_root.add_child(shaft)
			var orb = MeshInstance3D.new(); var sm = SphereMesh.new(); sm.radius = 0.11; sm.height = 0.22; orb.mesh = sm; orb.material_override = glow_mat; orb.position.y = 1.28; weapon_root.add_child(orb)
			var l = OmniLight3D.new(); l.light_color = glow_mat.albedo_color; l.omni_range = 3.0; l.light_energy = 1.0; l.position.y = 1.28; weapon_root.add_child(l)
			tip.position.y = 1.28
		"pistols":
			weapon_root.rotation_degrees = Vector3(0, 90, 0)
			var g = Kit.spawn(weapon_root, "res://assets/kits/essentials/Gun_Pistol.gltf", Vector3(0, 0, 0), 0.0, 0.7)
			var left = _bone_attach("LeftHand"); off_root = Node3D.new(); left.add_child(off_root); off_root.rotation_degrees = Vector3(0, -90, 0)
			Kit.spawn(off_root, "res://assets/kits/essentials/Gun_Pistol.gltf", Vector3.ZERO, 0.0, 0.7)
			tip.position = Vector3(-0.3, 0.05, 0)

func play(name: String, speed := 1.0, blend := -1.0, restart := false) -> void:
	if not anim.has_animation(name): return
	if name == current and not restart and anim.is_playing(): anim.speed_scale = speed; return
	current = name; anim.speed_scale = speed
	anim.play(name, blend)
	if restart: anim.seek(0.0, true)

func set_time_scale(s: float) -> void:
	if anim: anim.speed_scale = s

func tip_position() -> Vector3:
	return tip.global_position if tip else global_position + Vector3(0, 1.3, 0)
