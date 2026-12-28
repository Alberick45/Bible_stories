extends RefCounted
## Shared helpers for characters on a Mixamo skeleton (player Adam, NPC Eve...): fit to height and build an AnimationPlayer
## from the animation FBX files, retargeted onto the character's skeleton.

const LOOPING := ["idle", "walk", "run", "swim"]
const ANIM_DIR := "res://assets/animations/%s.fbx"
const REAL_PATH := "res://assets/characters_real/%s.glb"

## Code names a person "res://assets/characters/<name>.fbx"; this gives the model built for that name by tools/make_characters.py.
static func resolve(path: String) -> String:
	var real := REAL_PATH % path.get_file().get_basename()
	return real if ResourceLoader.exists(real) else path

## AABB of all meshes under `n`, in n's LOCAL space (independent of world position).
static func aabb_local(n: Node3D) -> AABB:
	var out := AABB()
	var first := true
	var to_local := n.global_transform.affine_inverse()
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var a := to_local * m.global_transform * m.get_aabb()
		if first:
			out = a
			first = false
		else:
			out = out.merge(a)
	return out

## Scale `model` to `height` metres and stand its feet on y = 0 of its parent. `model` must already be in the tree.
static func fit(model: Node3D, height := 1.8) -> void:
	var aabb := aabb_local(model)
	if aabb.size.y > 0.001:
		var s := height / aabb.size.y
		model.scale = Vector3.ONE * s
		model.position.y = -aabb.position.y * s

## Re-colour clothing so a modern model reads as a period one. `rules` maps a lowercase mesh-name fragment ("shirt", "shorts",
## "sneakers") to a Color (flat cloth) or null (hide that mesh).
static func dress(model: Node3D, rules: Dictionary) -> void:
	if model.find_child("cloth_robe", true, false) != null:
		dress_real(model, rules)
		return
	if rules.has("tint"):
		tint(model, rules["tint"])
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var n := String(mi.name).to_lower()
		for key in rules:
			if n.contains(String(key)):
				if rules[key] == null:
					(mi as MeshInstance3D).visible = false
				else:
					var m := StandardMaterial3D.new()
					m.albedo_color = rules[key]
					m.roughness = 1.0
					(mi as MeshInstance3D).material_override = m

## The same rules for the realistic people: "shirt" (or "tint" / "cloth") dyes the robe and "shorts" the outer coat, keeping the
## weave of the cloth; "shirt": null takes the outer coat off. Skin and hair are never touched.
static func dress_real(model: Node3D, rules: Dictionary) -> void:
	var main: Variant = rules.get("shirt", rules.get("tint", rules.get("cloth")))
	_dye(model, "cloth_robe", main)
	var mantle := model.find_child("cloth_mantle", true, false) as MeshInstance3D
	if mantle != null:
		mantle.visible = not (rules.has("shirt") and rules["shirt"] == null)
		_dye(model, "cloth_mantle", rules.get("shorts"))

static func _dye(model: Node3D, part: String, colour: Variant) -> void:
	var mi := model.find_child(part, true, false) as MeshInstance3D
	if mi == null or not colour is Color:
		return
	for sf in mi.mesh.get_surface_count():
		var base: Material = mi.get_active_material(sf)
		if base is StandardMaterial3D:
			var d := (base as StandardMaterial3D).duplicate() as StandardMaterial3D
			d.albedo_color = colour
			mi.set_surface_override_material(sf, d)

## Colour a one-piece character (a woman's dress, a robe) without losing its texture: the tint multiplies the painted colours,
## so the same model can be a queen in white and gold or a maid in blue.
static func tint(model: Node3D, c: Color) -> void:
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		for sf in m.mesh.get_surface_count():
			var base: Material = m.get_active_material(sf)
			if base is StandardMaterial3D:
				var d := (base as StandardMaterial3D).duplicate() as StandardMaterial3D
				d.albedo_color = c
				m.set_surface_override_material(sf, d)

static func animator(model: Node3D, names: Array) -> AnimationPlayer:
	var anim := AnimationPlayer.new()
	model.add_child(anim)
	anim.root_node = anim.get_path_to(model)
	var lib := AnimationLibrary.new()
	for key in names:
		var src: Variant = load(ANIM_DIR % key)
		if src == null:
			continue
		var inst: Node = src.instantiate()
		var ap := inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if ap:
			for n in ap.get_animation_list():
				if n == "RESET":
					continue
				var a: Animation = ap.get_animation(n).duplicate()
				a.loop_mode = Animation.LOOP_LINEAR if key in LOOPING else Animation.LOOP_NONE
				retarget(a, inst, model, key in ["idle", "walk", "run", "swim", "talk", "wave"])
				lib.add_animation(key, a)
				break
		inst.free()
	anim.add_animation_library("", lib)
	return anim

## Animation FBX files carry track paths relative to their own scene root; rewrite them so they resolve against the
## character's skeleton, fix unit scale, and (for locomotion/gestures) strip root motion from the hips.
static func retarget(a: Animation, src_root: Node, dst_root: Node, strip_root_motion: bool) -> void:
	var skel := dst_root.find_child("Skeleton3D", true, false) as Skeleton3D
	if skel == null:
		return
	var ratio := 1.0
	var src_skel := src_root.find_child("Skeleton3D", true, false) as Skeleton3D
	if src_skel:
		var dh := skel.find_bone("mixamorig_Hips")
		var sh := src_skel.find_bone("mixamorig_Hips")
		if dh >= 0 and sh >= 0 and src_skel.get_bone_rest(sh).origin.y > 0.001:
			ratio = skel.get_bone_rest(dh).origin.y / src_skel.get_bone_rest(sh).origin.y
	var skel_path := String(dst_root.get_path_to(skel))
	for i in a.get_track_count():
		var p := String(a.track_get_path(i))
		var colon := p.find(":")
		if colon >= 0:
			a.track_set_path(i, NodePath(skel_path + p.substr(colon)))
		if a.track_get_type(i) == Animation.TYPE_POSITION_3D:
			var is_hips := p.ends_with("Hips")
			var ref := (a.track_get_key_value(i, 0) as Vector3) if a.track_get_key_count(i) > 0 else Vector3.ZERO
			for k in a.track_get_key_count(i):
				var v := (a.track_get_key_value(i, k) as Vector3) * ratio
				if is_hips and strip_root_motion:
					# Mixamo clips translate the hips; looping then snaps back. Keep only the vertical bob.
					v.x = ref.x * ratio
					v.z = ref.z * ratio
				a.track_set_key_value(i, k, v)
