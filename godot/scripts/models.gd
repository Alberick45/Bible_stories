extends RefCounted
## Loads the downloaded 3D model packs (Kenney, Quaternius) by short name, e.g. Models.spawn(parent, "tree_oak", pos, 7.0).
## assets/models/index.json maps a file's base name to its path; every call falls back gracefully (returns null) if a model is missing,
## so callers keep their hand-built version as a fallback.

const ROOT := "res://assets/models/"

static var _index: Dictionary = {}
static var _loaded := false
static var _cache: Dictionary = {}

static func _load_index() -> void:
	_loaded = true
	var f := FileAccess.open(ROOT + "index.json", FileAccess.READ)
	if f == null:
		return
	var d: Variant = JSON.parse_string(f.get_as_text())
	if d is Dictionary:
		_index = d

static func has(name: String) -> bool:
	if not _loaded:
		_load_index()
	return _index.has(name)

static func scene(name: String) -> PackedScene:
	if not _loaded:
		_load_index()
	if _cache.has(name):
		return _cache[name]
	var ps: PackedScene = null
	if _index.has(name):
		var res: Variant = load(ROOT + _index[name])
		if res is PackedScene:
			ps = res
		elif res is Mesh:                       # plain .obj models import as a bare mesh: wrap it in a scene
			var mi := MeshInstance3D.new()
			mi.mesh = res
			for si in (res as Mesh).get_surface_count():     # the .mtl says Kd 0 0 0 beside a texture, which would paint it black
				var sm: Variant = (res as Mesh).surface_get_material(si)
				if sm is StandardMaterial3D and (sm as StandardMaterial3D).albedo_texture != null:
					(sm as StandardMaterial3D).albedo_color = Color.WHITE
					(sm as StandardMaterial3D).roughness = 0.9
					(sm as StandardMaterial3D).metallic_specular = 0.2
			ps = PackedScene.new()
			ps.pack(mi)
			mi.free()
	_cache[name] = ps
	return ps

## Bounding box of every mesh under `n`, in n's own space.
static func bounds(n: Node3D) -> AABB:
	var out := AABB()
	var first := true
	var stack: Array = [[n, Transform3D.IDENTITY]]
	while stack.size() > 0:
		var e: Array = stack.pop_back()
		var node: Node = e[0]
		var t: Transform3D = e[1]
		if node != n and node is Node3D:
			t = t * (node as Node3D).transform
		if node is MeshInstance3D and (node as MeshInstance3D).mesh:
			var bb: AABB = t * (node as MeshInstance3D).mesh.get_aabb()
			if first:
				out = bb
				first = false
			else:
				out = out.merge(bb)
		for c in node.get_children():
			stack.append([c, t])
	return out

## Instance a model. `height` (metres) scales it so the model stands that tall; the base sits on `pos` and the model is centred
## on x/z. Returns the wrapper node (so you can rotate/scale it), or null when the model is missing.
static func spawn(parent: Node, name: String, pos: Vector3, height := 0.0, rot_y := 0.0, fix := Callable()) -> Node3D:
	var ps := scene(name)
	if ps == null:
		return null
	var inst := ps.instantiate() as Node3D
	if inst == null:
		return null
	var wrap := Node3D.new()
	wrap.name = name
	wrap.add_child(inst)
	var bb := bounds(inst)
	var s := 1.0
	if height > 0.0 and bb.size.y > 0.001:
		s = height / bb.size.y
	inst.scale = Vector3.ONE * s
	inst.position = Vector3(-(bb.position.x + bb.size.x * 0.5) * s, -bb.position.y * s, -(bb.position.z + bb.size.z * 0.5) * s)
	wrap.position = pos
	wrap.rotation.y = rot_y
	if fix.is_valid():
		recolor(inst, fix)
	parent.add_child(wrap)
	return wrap

## Give every material under `n` its own copy whose colour is `fn(colour)` (the kits' pastel palettes are re-toned this way).
static func recolor(n: Node, fn: Callable) -> void:
	if n is MeshInstance3D and (n as MeshInstance3D).mesh:
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var m: Material = mi.get_active_material(i)
			if m is StandardMaterial3D:
				var d := (m as StandardMaterial3D).duplicate() as StandardMaterial3D
				if d.albedo_texture != null:       # palette-atlas kits: re-tone the atlas itself (colour stays white)
					d.albedo_texture = _retex(d.albedo_texture, fn)
				else:
					d.albedo_color = fn.call(d.albedo_color)
				mi.set_surface_override_material(i, d)
	for ch in n.get_children():
		recolor(ch, fn)

static var _tex_cache: Dictionary = {}

## Pastel blue-white stone -> warm grey.
static func stone_fix(c: Color) -> Color:
	return Color.from_hsv(0.09, 0.09, c.v * 0.6)

static func _retex(tex: Texture2D, fn: Callable) -> Texture2D:
	var key := tex.resource_path + "|" + String(fn.get_method())
	var cacheable := String(fn.get_method()) != ""
	if cacheable and _tex_cache.has(key):
		return _tex_cache[key]
	var img := tex.get_image()
	if img == null:
		return tex
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	for y in img.get_height():
		for x in img.get_width():
			var c: Color = img.get_pixel(x, y)
			var r: Color = fn.call(c)
			img.set_pixel(x, y, Color(r.r, r.g, r.b, c.a))
	var out := ImageTexture.create_from_image(img)
	if cacheable:
		_tex_cache[key] = out
	return out

## Kenney trees: teal leaves -> natural greens, pink trunks -> brown bark.
static func leaf_fix(c: Color) -> Color:
	var h := c.h
	if h >= 0.3 and h <= 0.62:
		return Color.from_hsv(0.24 + (h - 0.45) * 0.5, 0.58, c.v * 0.62)
	if h < 0.12 or h > 0.92:
		return Color.from_hsv(0.07, 0.45, c.v * 0.42)
	return c

static func dark_leaf_fix(c: Color) -> Color:
	var r := leaf_fix(c)
	return Color(r.r * 0.45, r.g * 0.45, r.b * 0.5)

## Kenney town houses: blue plaster -> warm mud-brick, teal roofs -> thatch, pink trim -> timber.
static func house_fix(c: Color) -> Color:
	if c.s < 0.18:
		return Color(c.r * 0.95, c.g * 0.86, c.b * 0.7)
	var h := c.h
	if h >= 0.4 and h <= 0.52:
		return Color.from_hsv(0.09, 0.5, c.v * 0.55)
	if h > 0.52 and h <= 0.8:
		return Color.from_hsv(0.10, 0.3, c.v * 0.9)
	if h < 0.12 or h > 0.9:
		return Color.from_hsv(0.07, 0.5, c.v * 0.45)
	return c
## Size of a model as it comes (unscaled), or Vector3.ZERO.
static func natural_size(name: String) -> Vector3:
	var ps := scene(name)
	if ps == null:
		return Vector3.ZERO
	var inst := ps.instantiate() as Node3D
	var s := bounds(inst).size
	inst.free()
	return s
