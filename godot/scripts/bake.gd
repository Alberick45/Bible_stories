extends RefCounted
## Fuses the still meshes under a node into one mesh per material. A walled village drops from hundreds of draw calls to a
## handful and looks exactly the same. Collision shapes are kept where they were. Only for things that never move on their own.

static var _keys := {}          # material instance id -> what makes it look the way it does

static func _key(m: Material) -> String:
	var id := m.get_instance_id()
	if not _keys.has(id):
		var parts := PackedStringArray([m.get_class()])
		if m is ShaderMaterial:
			parts.append(str(id))
		else:
			for p: Dictionary in m.get_property_list():
				var name := String(p["name"])
				if int(p["usage"]) & PROPERTY_USAGE_STORAGE != 0 and not name.begins_with("resource_"):
					parts.append(str(m.get(name)))
		_keys[id] = "|".join(parts)
	return _keys[id]

static func _collect(n: Node, out: Array) -> void:
	for c in n.get_children():
		if c is MeshInstance3D and c.get_script() == null and (c as MeshInstance3D).visible and (c as MeshInstance3D).skin == null:
			out.append(c)
		if not c is GPUParticles3D and not c is Skeleton3D:
			_collect(c, out)

## Merge everything under `root` (in the tree). `far` > 0 also stops drawing it beyond that distance.
static func merge(root: Node3D, far := 0.0) -> void:
	var meshes: Array = []
	_collect(root, meshes)
	if meshes.size() < 2:
		return
	var back := root.global_transform.affine_inverse()
	var tools := {}          # material + vertex layout -> [SurfaceTool, Material]
	var done: Array = []
	for mi: MeshInstance3D in meshes:
		var mesh := mi.mesh
		if mesh == null:
			continue
		var usable := true
		for i in mesh.get_surface_count():
			var mat := mi.get_active_material(i)
			if mat == null or (mesh is ArrayMesh and (mesh as ArrayMesh).surface_get_primitive_type(i) != Mesh.PRIMITIVE_TRIANGLES):
				usable = false
		if not usable:
			continue
		var xf := back * mi.global_transform
		for i in mesh.get_surface_count():
			var mat := mi.get_active_material(i)
			var layout := (mesh as ArrayMesh).surface_get_format(i) if mesh is ArrayMesh else -1
			var key := _key(mat) + "#" + str(layout)
			if not tools.has(key):
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				tools[key] = [st, mat]
			(tools[key][0] as SurfaceTool).append_from(mesh, i, xf)
		done.append(mi)
	for entry: Array in tools.values():
		var fused := MeshInstance3D.new()
		fused.mesh = (entry[0] as SurfaceTool).commit()
		fused.material_override = entry[1]
		if far > 0.0:
			fused.visibility_range_end = far
		root.add_child(fused)
	# the originals go; anything solid (or otherwise living) on them stays put
	var held: Array = []          # the old materials must outlive the frame the renderer still has them in
	for mi: MeshInstance3D in done:
		for i in mi.mesh.get_surface_count():
			held.append(mi.get_active_material(i))
		var keep := mi.get_children()
		if keep.is_empty():
			mi.get_parent().remove_child(mi)
			mi.queue_free()
		else:
			mi.mesh = null
	root.set_meta("held_materials", held)
