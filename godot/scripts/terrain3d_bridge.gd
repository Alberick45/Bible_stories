extends RefCounted
## Optional Terrain3D ground (addons/terrain_3d). Off by default: set `game/use_terrain3d=true` in project.godot under [game]
## (or Project Settings > General) to try it.
##
## Terrain3D only draws the ground. The height still comes from `Terrain.height()` (rivers, lakes, the Red Sea road and every
## placed tree/animal/building stay exactly where they are) and the physics still uses the existing collider, so gameplay does not change.
## Needs the addon's native library, so it is skipped (the normal terrain is used) wherever Terrain3D is not available.

const Terrain := preload("res://scripts/terrain.gd")
const TEX_SIZE := 256
const MARGIN := 8.0

static func wanted() -> bool:
	return bool(ProjectSettings.get_setting("game/use_terrain3d", false)) and ClassDB.class_exists("Terrain3D")

## Seamless albedo (rgb) + height (a) texture, tinted between two colours.
static func _albedo(c1: Color, c2: Color, seed_v: int) -> ImageTexture:
	var noise := FastNoiseLite.new()
	noise.seed = seed_v
	noise.frequency = 0.012
	noise.fractal_octaves = 4
	var src: Image = noise.get_seamless_image(TEX_SIZE, TEX_SIZE, false, false, 0.1, true)
	var img := Image.create(TEX_SIZE, TEX_SIZE, true, Image.FORMAT_RGBA8)
	for y in TEX_SIZE:
		for x in TEX_SIZE:
			var n: float = src.get_pixel(x, y).r
			var c := c1.lerp(c2, n)
			img.set_pixel(x, y, Color(c.r, c.g, c.b, n))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

## Flat normal map (rgb) + roughness (a).
static func _normal() -> ImageTexture:
	var img := Image.create(TEX_SIZE, TEX_SIZE, true, Image.FORMAT_RGBA8)
	img.fill(Color(0.5, 0.5, 1.0, 0.9))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

static func _texture_asset(label: String, albedo: ImageTexture, normal: ImageTexture, uv_scale: float) -> Object:
	var ta: Object = ClassDB.instantiate("Terrain3DTextureAsset")
	ta.set("name", label)
	ta.set("albedo_texture", albedo)
	ta.set("normal_texture", normal)
	ta.set("uv_scale", uv_scale)
	return ta

## Builds the ground under `parent`. Returns the Terrain3D node, or null when it is off / unavailable (caller keeps the normal ground).
static func build(parent: Node, grass_a: Color, grass_b: Color, dirt: Color) -> Node3D:
	if not wanted():
		return null
	var t: Node3D = ClassDB.instantiate("Terrain3D") as Node3D
	if t == null:
		return null
	t.name = "Terrain3D"
	t.set("free_editor_textures", false)
	parent.add_child(t)

	var mat: Object = t.get("material")
	var assets: Object = t.get("assets")
	var data: Object = t.get("data")
	if mat == null or assets == null or data == null:     # headless / no renderer: Terrain3D has nothing to draw with
		t.queue_free()
		return null
	mat.set("world_background", 0)          # Terrain3DMaterial.NONE: nothing beyond the edge
	mat.set("auto_shader_enabled", true)    # flat ground = texture 0, steep ground = texture 1
	mat.call("set_shader_param", "auto_slope", 10.0)
	mat.call("set_shader_param", "blend_sharpness", 0.9)
	var normal := _normal()
	assets.call("set_texture_asset", 0, _texture_asset("Grass", _albedo(grass_a, grass_b, 11), normal, 0.04))
	assets.call("set_texture_asset", 1, _texture_asset("Dirt", _albedo(dirt * 0.85, dirt * 1.15, 29), normal, 0.06))

	# The game collider already exists and matches the height function; keep Terrain3D visual only.
	var col: Object = t.get("collision")
	if col != null:
		col.set("mode", 0)                  # Terrain3DCollision.DISABLED

	# Bake the height function into a 1 m grid (one pixel per metre, vertex_spacing 1).
	var half := Terrain.SIZE * 0.5 + MARGIN
	var n := int(ceil(half * 2.0))
	var h := PackedFloat32Array()
	h.resize(n * n)
	for j in n:
		var z := -half + float(j)
		for i in n:
			h[j * n + i] = Terrain.height(-half + float(i), z)
	var img := Image.create_from_data(n, n, false, Image.FORMAT_RF, h.to_byte_array())
	data.call("import_images", [img, null, null], Vector3(-half, 0.0, -half), 0.0, 1.0)
	return t