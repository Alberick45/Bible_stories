shader_type spatial;
// Dressed stone laid in courses: each block its own shade, mortar between, speckle and weathering. Drawn in world space,
// so walls of any length line up without stretching.

uniform vec3 stone : source_color = vec3(0.70, 0.60, 0.43);
uniform float course = 0.5;
uniform float block = 1.05;

varying vec3 wpos;
varying vec3 wnormal;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnormal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 n = abs(normalize(wnormal));
	vec2 uv = n.y > 0.7 ? wpos.xz : vec2(n.x > n.z ? wpos.z : wpos.x, wpos.y);
	float row = floor(uv.y / course);
	float x = uv.x / block + mod(row, 2.0) * 0.5 + hash(vec2(row, 3.0)) * 0.2;
	vec2 id = vec2(floor(x), row);
	vec2 f = vec2(fract(x), fract(uv.y / course));
	vec2 edge = min(f, 1.0 - f) * vec2(block, course);
	float d = min(edge.x, edge.y);
	float blur = fwidth(uv.x) + fwidth(uv.y);
	float mortar = 1.0 - smoothstep(0.022, 0.022 + blur + 0.012, d);
	float shade = 0.82 + hash(id) * 0.32;
	float grain = 0.86 + noise(uv * 9.0) * 0.2 + noise(uv * 2.3) * 0.12;
	float bevel = mix(0.86, 1.0, smoothstep(0.0, 0.11, d));
	ALBEDO = mix(stone * shade * grain * bevel, stone * 0.42, mortar);
	ALBEDO *= mix(1.0, 0.82, smoothstep(0.55, 0.9, noise(uv * 0.35)));   // damp patches and age
	ROUGHNESS = 0.94;
}
