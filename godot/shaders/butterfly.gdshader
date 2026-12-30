shader_type spatial;
render_mode cull_disabled, unshaded;
// Two flat wings that flap: the outer edges of a little subdivided plane rise and fall.

uniform vec3 tint : source_color = vec3(1.0, 0.6, 0.2);

varying float edge;

void vertex() {
	edge = abs(VERTEX.x) / 0.11;
	VERTEX.y += abs(VERTEX.x) * sin(TIME * 16.0 + float(INSTANCE_ID) * 2.3) * 1.2;
}

void fragment() {
	ALBEDO = mix(vec3(0.08), tint, smoothstep(0.05, 0.3, edge)) * (1.0 - 0.5 * smoothstep(0.8, 1.0, edge));
}
