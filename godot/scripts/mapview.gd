extends Control
## Top-down map of the chapter's terrain with pins. Two modes: "mini" (small, follows the player) and "full" (whole world).
## Orientation matches the game's opening camera: UP on the map is the direction you start out facing.

const Terrain := preload("res://scripts/terrain.gd")

var mode := "mini"
var tex: ImageTexture
var half := 260.0                 # world half-size covered by the texture
var player := Vector3.ZERO
var yaw := PI
var pins: Array = []              # {pos: Vector3, col: Color, label: String, kind: "goal"|"creature"|"person"|"place"}
var mini_radius := 55.0

## Paint the terrain once: water, shore, land (using the chapter's own ground colours) with simple hill shading.
static func make_texture(land_a: Color, land_b: Color, has_water: bool, res := 200, level := Terrain.WATER_LEVEL, peaks := []) -> ImageTexture:
	var img := Image.create(res, res, false, Image.FORMAT_RGB8)
	var size: float = Terrain.SIZE
	for iy in res:
		for ix in res:
			# image pixel -> world: right = -x, up = +z (see header)
			var x := (0.5 - (ix + 0.5) / res) * size
			var z := (0.5 - (iy + 0.5) / res) * size
			var h: float = Terrain.height(x, z)
			var c: Color
			if has_water and h < level:
				var depth: float = clampf((level - h) / 4.0, 0.0, 1.0)
				c = Color("6fc3d6").lerp(Color("1d5f86"), depth)
			elif has_water and h < level + 0.6:
				c = Color("d9c892")  # shore sand
			else:
				var t: float = clampf((h + 1.0) / 14.0, 0.0, 1.0)
				c = land_a.lerp(land_b, t * 0.8).lightened(0.05 + t * 0.12)
				var n: Vector3 = Terrain.normal_at(x, z)
				var shade: float = clampf(0.78 + n.dot(Vector3(0.5, 0.8, 0.3).normalized()) * 0.3, 0.6, 1.15)
				c = Color(c.r * shade, c.g * shade, c.b * shade)
			for pk in peaks:        # mountains that stand above even the flood
				var dd: float = Vector2(x - pk["x"], z - pk["z"]).length()
				if dd < pk["r"]:
					var u: float = dd / float(pk["r"])
					c = Color("f4f6ff").lerp(Color("7a6c58"), smoothstep(0.2, 0.95, u))
			img.set_pixel(ix, iy, c)
	return ImageTexture.create_from_image(img)

func set_data(p: Vector3, y: float, pn: Array) -> void:
	player = p
	yaw = y
	pins = pn
	queue_redraw()

func _w2m(x: float, z: float, center: Vector3, scale: float, origin: Vector2) -> Vector2:
	return origin + Vector2(-(x - center.x) * scale, -(z - center.z) * scale)

func _draw() -> void:
	if tex == null:
		return
	var r := Rect2(Vector2.ZERO, size)
	var center := Vector3.ZERO
	var scale := 1.0
	if mode == "mini":
		var cx: float = clampf(player.x, -half + mini_radius, half - mini_radius)
		var cz: float = clampf(player.z, -half + mini_radius, half - mini_radius)
		center = Vector3(cx, 0, cz)
		scale = size.x / (mini_radius * 2.0)
		var tw := float(tex.get_width())
		var span: float = tw * (mini_radius * 2.0) / (half * 2.0)
		var u0: float = (0.5 - cx / (half * 2.0)) * tw
		var v0: float = (0.5 - cz / (half * 2.0)) * tw
		draw_rect(r.grow(3), Color(0.08, 0.06, 0.03, 0.85))
		draw_texture_rect_region(tex, r, Rect2(u0 - span * 0.5, v0 - span * 0.5, span, span))
	else:
		scale = size.x / (half * 2.0)
		draw_rect(r.grow(4), Color(0.08, 0.06, 0.03, 0.9))
		draw_texture_rect(tex, r, false)
	var origin := size * 0.5
	if mode == "full":
		origin = size * 0.5   # world origin at the centre of the texture
	for pin in pins:
		var wp: Vector3 = pin["pos"]
		var q: Vector2
		if mode == "mini":
			q = _w2m(wp.x, wp.z, center, scale, origin)
			if not r.grow(-4).has_point(q):
				if pin["kind"] != "goal":
					continue
				q = q.clamp(Vector2(8, 8), size - Vector2(8, 8))  # goals stick to the edge as a direction hint
		else:
			q = _w2m(wp.x, wp.z, Vector3.ZERO, scale, origin)
		_draw_pin(q, pin)
	# the player: an arrow showing which way the camera faces
	var pp: Vector2 = _w2m(player.x, player.z, center, scale, origin)
	var dir := Vector2(sin(yaw), cos(yaw))
	var side := Vector2(-dir.y, dir.x)
	var s := 9.0 if mode == "mini" else 12.0
	draw_colored_polygon(PackedVector2Array([pp + dir * s * 1.2, pp - dir * s * 0.8 + side * s * 0.7, pp - dir * s * 0.3, pp - dir * s * 0.8 - side * s * 0.7]), Color(1, 1, 1))
	draw_polyline(PackedVector2Array([pp + dir * s * 1.2, pp - dir * s * 0.8 + side * s * 0.7, pp - dir * s * 0.3, pp - dir * s * 0.8 - side * s * 0.7, pp + dir * s * 1.2]), Color(0.1, 0.1, 0.1), 1.5)
	draw_rect(r, Color(0.7, 0.55, 0.25), false, 2.0)

func _draw_pin(q: Vector2, pin: Dictionary) -> void:
	var col: Color = pin["col"]
	var rad := 4.0 if mode == "mini" else 6.0
	match pin["kind"]:
		"goal":
			draw_circle(q, rad + 3.0, Color(0, 0, 0, 0.55))
			draw_colored_polygon(PackedVector2Array([q + Vector2(0, -rad - 4), q + Vector2(rad + 3, 0), q + Vector2(0, rad + 4), q + Vector2(-rad - 3, 0)]), col)
		"place":
			draw_rect(Rect2(q - Vector2(rad, rad), Vector2(rad * 2, rad * 2)), col)
			draw_rect(Rect2(q - Vector2(rad, rad), Vector2(rad * 2, rad * 2)), Color(0, 0, 0, 0.7), false, 1.5)
		_:
			draw_circle(q, rad, col)
			draw_arc(q, rad, 0, TAU, 12, Color(0, 0, 0, 0.7), 1.5)
	if mode == "full" and pin.get("label", "") != "":
		var f := ThemeDB.fallback_font
		draw_string_outline(f, q + Vector2(9, 4), pin["label"], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, 4, Color(0, 0, 0))
		draw_string(f, q + Vector2(9, 4), pin["label"], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 1, 1))
