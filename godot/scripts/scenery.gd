extends RefCounted
## Extra realism shared by every chapter: grain and relief on plain materials, scattered stones and shrubs (instanced),
## and life in the air (dust, fireflies, butterflies). Everything is generated in code; no texture files.

const Terrain := preload("res://scripts/terrain.gd")
const BUTTERFLY_SHADER := preload("res://shaders/butterfly.gdshader")

static var _grain: NoiseTexture2D
static var _relief: NoiseTexture2D

## Gives a flat-coloured material a surface: soft mottling and small bumps, sized in metres on any mesh.
static func detail(m: StandardMaterial3D) -> void:
	if _grain == null:
		var noise := FastNoiseLite.new()
		noise.frequency = 0.035
		noise.fractal_octaves = 4
		var ramp := Gradient.new()
		ramp.set_color(0, Color(0.72, 0.72, 0.72))
		ramp.set_color(1, Color(1.12, 1.12, 1.12))
		_grain = NoiseTexture2D.new()
		_grain.width = 256
		_grain.height = 256
		_grain.seamless = true
		_grain.color_ramp = ramp
		_grain.noise = noise
		_relief = NoiseTexture2D.new()
		_relief.width = 256
		_relief.height = 256
		_relief.seamless = true
		_relief.as_normal_map = true
		_relief.bump_strength = 4.0
		_relief.noise = noise
	m.albedo_texture = _grain
	m.normal_enabled = true
	m.normal_texture = _relief
	m.normal_scale = 0.6
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE * 0.45

## A lumpy, flat-faceted stone about one metre across.
static func _stone(rng: RandomNumberGenerator) -> ArrayMesh:
	var t := 1.618
	var pts: Array[Vector3] = [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0),
		Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t),
		Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	for i in pts.size():
		pts[i] = pts[i].normalized() * rng.randf_range(0.35, 0.6)
	var faces := [0, 11, 5, 0, 5, 1, 0, 1, 7, 0, 7, 10, 0, 10, 11, 1, 5, 9, 5, 11, 4, 11, 10, 2, 10, 7, 6, 7, 1, 8,
		3, 9, 4, 3, 4, 2, 3, 2, 6, 3, 6, 8, 3, 8, 9, 4, 9, 5, 2, 4, 11, 6, 2, 10, 8, 6, 7, 9, 8, 1]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for f in range(0, faces.size(), 3):
		for k in [0, 2, 1]:
			st.add_vertex(pts[faces[f + k]])
	st.generate_normals()
	return st.commit()

static func _scatter(parent: Node3D, mesh: Mesh, col: Color, count: int, small: float, big: float, lift: float, water: bool, rng: RandomNumberGenerator) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = count
	var placed := 0
	for i in count:
		var a := rng.randf() * TAU
		var r := sqrt(rng.randf()) * 90.0
		var p := Vector3(cos(a) * r, 0, sin(a) * r)
		p.y = Terrain.height(p.x, p.z)
		if (water and p.y < Terrain.WATER_LEVEL + 0.3) or Terrain.in_pit(p.x, p.z):
			continue
		var s := lerpf(small, big, pow(rng.randf(), 2.5))
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s * rng.randf_range(0.8, 1.4), s * rng.randf_range(0.6, 1.0), s))
		mm.set_instance_transform(placed, Transform3D(basis, p + Vector3(0, s * lift, 0)))
		mm.set_instance_color(placed, col.darkened(rng.randf() * 0.3))
		placed += 1
	mm.visible_instance_count = placed
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.95
	detail(mat)
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 140.0
	parent.add_child(mi)

## Pebbles everywhere and low shrubs, coloured to suit the land.
static func clutter(parent: Node3D, theme: Dictionary, seed_value: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var water: bool = theme["water"]
	var green: int = theme["grass"]
	var tip := Color(String(theme["gtip"]))
	var stone := Color("8d8476").lerp(Color(String(theme["gbase"])), 0.25)
	_scatter(parent, _stone(rng), stone, 700 if green < 25000 else 350, 0.12, 0.85, 0.12, water, rng)
	if green > 0:
		# a shrub is one mesh of several leafy lumps, drawn many times
		var lump := _stone(rng)
		var bush := SurfaceTool.new()
		for i in 7:
			var at := Vector3(rng.randf_range(-0.45, 0.45), rng.randf_range(0.1, 0.55), rng.randf_range(-0.45, 0.45))
			bush.append_from(lump, 0, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.5, 0.85)), at))
		_scatter(parent, bush.commit(), tip.darkened(0.45), 160, 0.45, 1.2, 0.0, water, rng)

static func _cloud(on: Node3D, amount: int, mesh: Mesh, box: Vector3, height: float, speed: float, life: float, turbulence: float) -> void:
	var p := GPUParticles3D.new()
	p.amount = amount
	p.lifetime = life
	p.preprocess = life
	p.local_coords = false
	p.visibility_aabb = AABB(-box * 2.0, box * 4.0)
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = box
	pm.direction = Vector3(1, 0, 0.3)
	pm.spread = 180.0
	pm.flatness = 0.8
	pm.initial_velocity_min = speed * 0.4
	pm.initial_velocity_max = speed
	pm.gravity = Vector3.ZERO
	pm.scale_min = 0.6
	pm.scale_max = 1.3
	pm.turbulence_enabled = turbulence > 0.0
	pm.turbulence_noise_strength = turbulence
	pm.turbulence_noise_scale = 4.0
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0))
	fade.add_point(0.2, Color(1, 1, 1, 1))
	fade.add_point(0.8, Color(1, 1, 1, 1))
	fade.set_color(fade.get_point_count() - 1, Color(1, 1, 1, 0))
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	pm.color_ramp = ramp
	p.process_material = pm
	p.draw_pass_1 = mesh
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.position.y = height
	p.add_to_group("air_life")          # so a story can keep the air empty until there is life in it
	on.add_child(p)

static func _speck(col: Color, size: float, glow: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = size
	s.height = size * 2.0
	s.radial_segments = 5
	s.rings = 2
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = col * (1.0 + glow)
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	s.material = m
	return s

## What drifts round the player: fireflies by night; by day dust, and butterflies where flowers grow.
static func air(player: Node3D, theme: Dictionary) -> void:
	var stars: float = theme["stars"]
	if stars > 0.5:
		_cloud(player, 70, _speck(Color(1.0, 0.85, 0.3), 0.035, 3.0), Vector3(14, 1.5, 14), 1.6, 0.5, 6.0, 0.8)
		return
	_cloud(player, 120, _speck(Color(1.0, 0.96, 0.82, 0.55), 0.012, 0.0), Vector3(12, 2.5, 12), 2.2, 0.35, 8.0, 0.3)
	var flowers: int = theme["flowers"]
	if flowers < 200:
		return
	var colours := [Color("ff9a3c"), Color("7ab8ff"), Color("ffe25a")]
	for i in colours.size():
		var wings := PlaneMesh.new()
		wings.size = Vector2(0.22, 0.14)
		wings.subdivide_width = 1
		var m := ShaderMaterial.new()
		m.shader = BUTTERFLY_SHADER
		m.set_shader_parameter("tint", colours[i])
		wings.material = m
		_cloud(player, 4, wings, Vector3(10, 0.5, 10), 1.1 + i * 0.3, 1.1, 12.0, 1.6)
