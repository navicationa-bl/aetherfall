class_name Kit
## Helpers to use imported glTF kit pieces: instancing, mesh extraction for MultiMesh, AABB, collision.
static var _cache = {}
static var _mesh_cache = {}

static func scene(path: String) -> PackedScene:
	if not _cache.has(path): _cache[path] = load(path)
	return _cache[path]

static func spawn(parent: Node, path: String, pos: Vector3, rot_y := 0.0, scl := 1.0, collide := "") -> Node3D:
	var n: Node3D = scene(path).instantiate()
	n.position = pos; n.rotation.y = rot_y; n.scale = Vector3.ONE * scl
	parent.add_child(n)
	if collide == "box": add_box_collider(parent, n)
	elif collide == "mesh":
		for mi in n.find_children("*", "MeshInstance3D", true, false): (mi as MeshInstance3D).create_trimesh_collision()
	elif collide == "convex":
		for mi in n.find_children("*", "MeshInstance3D", true, false): (mi as MeshInstance3D).create_convex_collision(true, true)
	return n

static func meshes(path: String) -> Array:
	if _mesh_cache.has(path): return _mesh_cache[path]
	var n: Node3D = scene(path).instantiate(); var out = []
	_collect(n, Transform3D.IDENTITY, out)
	n.free(); _mesh_cache[path] = out; return out

static func _collect(node: Node, xf: Transform3D, out: Array) -> void:
	var t = xf
	if node is Node3D: t = xf * (node as Node3D).transform
	if node is MeshInstance3D and (node as MeshInstance3D).mesh: out.append([(node as MeshInstance3D).mesh, t])
	for c in node.get_children(): _collect(c, t, out)

static func aabb_of(path: String) -> AABB:
	var bb = AABB(); var first = true
	for m in meshes(path):
		var a: AABB = (m[1] as Transform3D) * (m[0] as Mesh).get_aabb()
		if first: bb = a; first = false
		else: bb = bb.merge(a)
	return bb

static func add_box_collider(parent: Node, n: Node3D) -> StaticBody3D:
	var bb = AABB(); var first = true
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m = mi as MeshInstance3D
		var a: AABB = (n.global_transform.affine_inverse() * m.global_transform) * m.get_aabb() if n.is_inside_tree() else m.get_aabb()
		if first: bb = a; first = false
		else: bb = bb.merge(a)
	var body = StaticBody3D.new(); var cs = CollisionShape3D.new(); var sh = BoxShape3D.new()
	sh.size = bb.size.max(Vector3(0.1, 0.1, 0.1)); cs.shape = sh; cs.position = bb.get_center()
	body.add_child(cs); n.add_child(body)
	return body

## Builds MultiMeshInstance3Ds for many transforms of a kit piece.
static func multimesh(parent: Node, path: String, xforms: Array, vis_end := 0.0, shadows := true) -> void:
	if xforms.is_empty(): return
	for m in meshes(path):
		var mm = MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = m[0]; mm.instance_count = xforms.size()
		for i in xforms.size(): mm.set_instance_transform(i, (xforms[i] as Transform3D) * (m[1] as Transform3D))
		var mmi = MultiMeshInstance3D.new(); mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if vis_end > 0: mmi.visibility_range_end = vis_end; mmi.visibility_range_end_margin = 10.0; mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		parent.add_child(mmi)
