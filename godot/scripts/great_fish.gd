extends Node3D
## The great fish the Lord prepared (Jonah 1:17): a living sea creature that swims, blows, and opens its mouth.
## The head points along +Z. The origin sits at the middle of the body, so place it at the water level.

const DARK := Color("2b4a66")
const PALE := Color("c3ced2")
const GROOVE := Color("93a6b0")
const MOUTH := Color("8e2f3c")
const GULLET := Color("2a0b12")          # the dark far down the throat
const TONGUE := Color("b8505c")
const SIDES := 24

var jaw := Node3D.new()          # the lower jaw: turn it about X to open the mouth
var _hull := Node3D.new()        # everything, so the swell can rock it without disturbing tweens on the fish
var _tail := Node3D.new()
var _fins: Array[Node3D] = []
var _t := 0.0

func _ready() -> void:
	add_child(_hull)
	var skin := StandardMaterial3D.new()
	skin.vertex_color_use_as_albedo = true
	skin.vertex_color_is_srgb = true
	skin.roughness = 0.55
	skin.cull_mode = BaseMaterial3D.CULL_DISABLED
	# body: [z, half width, half height, centre y]
	_loft(_hull, [[-5.2, 1.3, 1.2, 0.2], [-3.0, 2.3, 1.9, 0.1], [-0.5, 3.0, 2.4, 0.0], [1.5, 3.0, 2.4, 0.0], [3.0, 2.8, 2.25, 0.0]], 0.0, TAU, skin)
	# head above the mouth, with the red roof of the mouth underneath
	var top: Array = [[3.0, 2.8, 2.25, 0.0], [5.0, 2.5, 1.85, 0.0], [6.8, 1.8, 1.25, -0.05], [8.0, 0.8, 0.55, -0.15], [8.4, 0.05, 0.05, -0.2]]
	_loft(_hull, top, -0.08, PI + 0.08, skin)
	_cavity(_hull, top, 0.78, 0.0, PI)          # the arched roof of the mouth
	jaw.position = Vector3(0, -0.25, 3.0)
	_hull.add_child(jaw)
	var under: Array = [[0.0, 2.75, 2.0, 0.0], [2.0, 2.5, 1.75, 0.0], [3.8, 1.8, 1.15, 0.05], [5.0, 0.8, 0.5, 0.1], [5.4, 0.05, 0.05, 0.12]]
	_loft(jaw, under, PI, TAU, skin)
	_cavity(jaw, under, 0.7, PI, TAU)          # and its hollow floor
	_ball(jaw, Vector3(0, -0.95, 1.9), 1.0, TONGUE)
	(jaw.get_child(jaw.get_child_count() - 1) as Node3D).scale = Vector3(1.25, 0.4, 2.0)
	_throat()
	for s: float in [-1.0, 1.0]:
		_ball(_hull, Vector3(s * 2.55, 0.55, 4.1), 0.36, Color("f2f4f5"))
		_ball(_hull, Vector3(s * 2.84, 0.56, 4.2), 0.19, Color("0c0c10"))
		var fin := Node3D.new()
		fin.position = Vector3(s * 2.6, -0.9, 1.2)
		_hull.add_child(fin)
		_blade(fin, Vector3(0, 0, 0.6), Vector3(s * 3.4, -0.7, -1.8), Vector3(0, 0, -0.9), DARK, skin)
		_fins.append(fin)
	_blade(_hull, Vector3(0, 2.15, -1.6), Vector3(0, 3.6, -3.4), Vector3(0, 1.8, -3.6), DARK, skin)
	# tail: a narrowing stock and two broad flukes
	_tail.position = Vector3(0, 0.2, -5.0)
	_hull.add_child(_tail)
	_loft(_tail, [[-4.4, 0.25, 0.3, 0.5], [-2.4, 0.65, 0.65, 0.2], [0.0, 1.35, 1.25, 0.0]], 0.0, TAU, skin)
	for s: float in [-1.0, 1.0]:
		_blade(_tail, Vector3(0, 0.5, -3.8), Vector3(s * 3.9, 0.7, -6.0), Vector3(0, 0.5, -5.0), DARK, skin)

func _process(delta: float) -> void:
	_t += delta
	_hull.position.y = sin(_t * 1.3) * 0.25
	_tail.rotation.x = sin(_t * 2.4) * 0.22
	for i in _fins.size():
		_fins[i].rotation.z = sin(_t * 1.8) * 0.18 * (1.0 if i == 0 else -1.0)

## A burst of spray from the blowhole.
func spout() -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.6
	p.amount = 90
	p.lifetime = 1.5
	p.direction = Vector3.UP
	p.spread = 14.0
	p.initial_velocity_min = 6.0
	p.initial_velocity_max = 10.0
	var drop := SphereMesh.new()
	drop.radius = 0.13
	drop.height = 0.26
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.85, 0.94, 1.0)
	m.emission_enabled = true
	m.emission = Color(0.4, 0.5, 0.6)
	drop.material = m
	p.mesh = drop
	p.position = Vector3(0, 2.3, 2.2)
	_hull.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)

func _point(ring: Array, a: float) -> Vector3:
	return Vector3(cos(a) * float(ring[1]), float(ring[3]) + sin(a) * float(ring[2]), float(ring[0]))

func _shade(a: float) -> Color:
	var up := sin(a)
	if up > -0.25:
		return DARK.lerp(DARK.lightened(0.18), clampf(1.0 - up, 0.0, 1.0))
	return GROOVE if int(floor(a / TAU * SIDES * 2.0)) % 4 == 0 else PALE

## Skin stretched over a row of oval cross-sections, between two angles.
func _loft(parent: Node3D, rings: Array, from: float, to: float, m: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rings.size() - 1:
		var r0: Array = rings[i]
		var r1: Array = rings[i + 1]
		for k in SIDES:
			var a := lerpf(from, to, float(k) / SIDES)
			var b := lerpf(from, to, float(k + 1) / SIDES)
			for v: Array in [[r0, a], [r1, a], [r1, b], [r0, a], [r1, b], [r0, b]]:
				st.set_color(_shade(float(v[1])))
				st.add_vertex(_point(v[0], float(v[1])))
	_finish(parent, st, m)

## Where someone taken into the mouth rests on the tongue, in the world.
func tongue_point() -> Vector3:
	return jaw.to_global(Vector3(0, -0.6, 2.0))

## Far enough down the throat to be out of sight once the mouth shuts.
func throat_point() -> Vector3:
	return _hull.to_global(Vector3(0, -1.1, 1.2))

## The hollow inside of a jaw, darker towards the back, with the lip that joins it to the skin.
func _cavity(parent: Node3D, rings: Array, depth: float, from: float, to: float) -> void:
	var inner: Array = []
	for r: Array in rings:
		inner.append([r[0], float(r[1]) * 0.86, float(r[2]) * depth, r[3]])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var back := float((rings[0] as Array)[0])
	var front := float((rings[rings.size() - 1] as Array)[0])
	var tint := func(z: float) -> Color: return GULLET.lerp(MOUTH, clampf((z - back) / (front - back) * 1.6, 0.0, 1.0))
	for i in inner.size() - 1:
		var r0: Array = inner[i]
		var r1: Array = inner[i + 1]
		for k in SIDES:
			var a := lerpf(from, to, float(k) / SIDES)
			var b := lerpf(from, to, float(k + 1) / SIDES)
			for v: Array in [[r0, a], [r1, a], [r1, b], [r0, a], [r1, b], [r0, b]]:
				st.set_color(tint.call(float((v[0] as Array)[0])))
				st.add_vertex(_point(v[0], float(v[1])))
		for a: float in [from, to]:          # the lip, along both sides
			for v: Array in [[rings[i], a], [rings[i + 1], a], [inner[i + 1], a], [rings[i], a], [inner[i + 1], a], [inner[i], a]]:
				st.set_color(MOUTH.lightened(0.25))
				st.add_vertex(_point(v[0], float(v[1])))
	_finish(parent, st, _inside())

## The way down: a funnel running back into the body, ringed so the eye can judge how deep it goes.
func _throat() -> void:
	var rings: Array = [[3.0, 2.4, 1.7, -0.1], [2.2, 1.85, 1.45, -0.2], [1.4, 1.75, 1.35, -0.25], [0.6, 1.25, 1.05, -0.3],
		[-0.2, 1.15, 0.95, -0.3], [-1.0, 0.65, 0.6, -0.35], [-1.9, 0.05, 0.05, -0.35]]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rings.size() - 1:
		var shade := MOUTH.lerp(GULLET, float(i) / (rings.size() - 2)).darkened(0.25 if i % 2 == 1 else 0.0)
		for k in SIDES:
			var a := TAU * k / SIDES
			var b := TAU * (k + 1) / SIDES
			for v: Array in [[rings[i], a], [rings[i + 1], a], [rings[i + 1], b], [rings[i], a], [rings[i + 1], b], [rings[i], b]]:
				st.set_color(shade)
				st.add_vertex(_point(v[0], float(v[1])))
	_finish(_hull, st, _inside())

## Mouth linings are lit flat, so the depth shows by their colour and not by the sun.
func _inside() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

## A fin or fluke: a thin three-cornered blade.
func _blade(parent: Node3D, a: Vector3, b: Vector3, c: Vector3, col: Color, m: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v: Vector3 in [a, b, c]:
		st.set_color(col)
		st.add_vertex(v)
	_finish(parent, st, m)

func _finish(parent: Node3D, st: SurfaceTool, m: Material) -> void:
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	parent.add_child(mi)

func _ball(parent: Node3D, at: Vector3, r: float, col: Color) -> void:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.2
	var mi := MeshInstance3D.new()
	mi.mesh = s
	mi.material_override = m
	mi.position = at
	parent.add_child(mi)
