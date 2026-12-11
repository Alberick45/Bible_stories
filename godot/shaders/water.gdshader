shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, specular_schlick_ggx;

uniform vec3 shallow : source_color = vec3(0.2, 0.55, 0.6);
uniform vec3 deep : source_color = vec3(0.03, 0.15, 0.25);
uniform float alpha = 0.72;
uniform float brightness = 1.0;

varying vec3 wpos;

float hash2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash2(i), hash2(i + vec2(1, 0)), f.x), mix(hash2(i + vec2(0, 1)), hash2(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = wpos.xz;
	float t = TIME * 0.35;
	float n1 = noise(p * 0.35 + vec2(t, t * 0.6));
	float n2 = noise(p * 0.9 - vec2(t * 0.8, t));
	vec2 g = vec2(n1 - 0.5, n2 - 0.5);
	NORMAL_MAP = vec3(0.5 + g.x * 0.6, 0.5 + g.y * 0.6, 1.0);
	NORMAL_MAP_DEPTH = 1.0;
	float f = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 3.0);
	vec3 c = mix(deep, shallow, 0.35 + 0.4 * n1 + f * 0.6);
	ALBEDO = c * brightness;
	ALPHA = clamp(mix(alpha, 1.0, f * 0.6), 0.0, 1.0);
	ROUGHNESS = 0.06;
	METALLIC = 0.0;
	SPECULAR = 0.9;
}
