extends RefCounted
## Shared terrain: same rolling-hills formula as the web version, flattened near the spawn point.

const SIZE := 520.0
const CELLS := 200
const WATER_LEVEL := -2.6

static var relief := 1.0

static func height(x: float, z: float) -> float:
	var h := sin(x * 0.015) * cos(z * 0.015) * 6.5 \
		+ sin(x * 0.05 + z * 0.03) * 1.8 \
		+ cos(x * 0.1) * sin(z * 0.08) * 0.5
	var flat := smoothstep(6.0, 34.0, Vector2(x, z).length())
	return h * relief * flat

static func normal_at(x: float, z: float) -> Vector3:
	var e := 0.8
	return Vector3(height(x - e, z) - height(x + e, z), 2.0 * e, height(x, z - e) - height(x, z + e)).normalized()

## Returns {mesh, shape, cell} for the ground.
static func build() -> Dictionary:
	var n := CELLS + 1
	var cell := SIZE / CELLS
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var heights := PackedFloat32Array()
	verts.resize(n * n)
	norms.resize(n * n)
	uvs.resize(n * n)
	heights.resize(n * n)
	for j in n:
		for i in n:
			var x := (i - CELLS / 2.0) * cell
			var z := (j - CELLS / 2.0) * cell
			var h := height(x, z)
			var idx := j * n + i
			verts[idx] = Vector3(x, h, z)
			norms[idx] = normal_at(x, z)
			uvs[idx] = Vector2(float(i) / CELLS, float(j) / CELLS)
			heights[idx] = h
	var indices := PackedInt32Array()
	for j in CELLS:
		for i in CELLS:
			var a := j * n + i
			var b := a + 1
			var c := a + n
			var d := c + 1
			indices.append_array([a, b, c, b, d, c])  # clockwise seen from above (Godot front face)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var shape := HeightMapShape3D.new()
	shape.map_width = n
	shape.map_depth = n
	shape.map_data = heights
	return {"mesh": mesh, "shape": shape, "cell": cell}
