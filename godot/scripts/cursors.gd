extends RefCounted
## Custom mouse pointers drawn in code: a gold arrow, and a pointing hand over anything clickable.

const SIZE := 48

static var _done := false

static func apply(tree: SceneTree) -> void:
	if _done:
		return
	_done = true
	if DisplayServer.get_name() == "headless":
		return
	Input.set_custom_mouse_cursor(_arrow(), Input.CURSOR_ARROW, Vector2(3, 2))
	Input.set_custom_mouse_cursor(_hand(), Input.CURSOR_POINTING_HAND, Vector2(15, 4))
	# every button in the game shows the hand
	tree.node_added.connect(func(n: Node):
		if n is BaseButton:
			n.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND)

static func _arrow() -> ImageTexture:
	var pts := PackedVector2Array([Vector2(3, 2), Vector2(3, 36), Vector2(11, 29), Vector2(17, 42), Vector2(23, 39), Vector2(17, 27), Vector2(28, 27)])
	return _render(func(p: Vector2) -> bool: return Geometry2D.is_point_in_polygon(p, pts))

static func _hand() -> ImageTexture:
	return _render(func(p: Vector2) -> bool:
		return _d_capsule(p, Vector2(15, 9), Vector2(15, 24), 4.2) < 0.0 \
			or _d_box(p - Vector2(24, 34), Vector2(11, 10), 6.0) < 0.0 \
			or p.distance_to(Vector2(20.5, 25)) < 3.8 or p.distance_to(Vector2(26, 25)) < 3.8 or p.distance_to(Vector2(31, 27)) < 3.8 \
			or _d_capsule(p, Vector2(13, 31), Vector2(8, 25), 3.2) < 0.0)

static func _d_capsule(p: Vector2, a: Vector2, b: Vector2, r: float) -> float:
	var pa := p - a
	var ba := b - a
	var h: float = clamp(pa.dot(ba) / ba.dot(ba), 0.0, 1.0)
	return (pa - ba * h).length() - r

static func _d_box(p: Vector2, half: Vector2, r: float) -> float:
	var q := p.abs() - half + Vector2(r, r)
	return Vector2(max(q.x, 0.0), max(q.y, 0.0)).length() + min(max(q.x, q.y), 0.0) - r

## Rasterise a shape (3x3 supersampled) with a dark outline and a warm gold gradient fill.
static func _render(inside: Callable) -> ImageTexture:
	var fill := PackedFloat32Array()
	fill.resize(SIZE * SIZE)
	for y in SIZE:
		for x in SIZE:
			var c := 0.0
			for sy in 3:
				for sx in 3:
					if inside.call(Vector2(x + (sx + 0.5) / 3.0, y + (sy + 0.5) / 3.0)):
						c += 1.0
			fill[y * SIZE + x] = c / 9.0
	var img := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	for y in SIZE:
		for x in SIZE:
			var f: float = fill[y * SIZE + x]
			var o := 0.0                     # outline = the fill dilated by two pixels
			for dy in range(-2, 3):
				for dx in range(-2, 3):
					if dx * dx + dy * dy > 5:
						continue
					var nx := x + dx
					var ny := y + dy
					if nx >= 0 and ny >= 0 and nx < SIZE and ny < SIZE:
						o = max(o, fill[ny * SIZE + nx])
			var body := Color(1.0, 0.92, 0.6).lerp(Color(0.9, 0.62, 0.2), clamp(float(y) / SIZE, 0.0, 1.0))
			var edge := Color(0.12, 0.06, 0.02, o)
			var col := edge.lerp(Color(body.r, body.g, body.b, 1.0), f)
			col.a = max(o, f)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)
