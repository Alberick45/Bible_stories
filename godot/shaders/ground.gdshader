shader_type spatial;
// Procedural ground: large-scale colour drift, fine grain, dirt on slopes and in patches. No textures needed.

uniform vec3 color_a : source_color = vec3(0.24, 0.45, 0.16);
uniform vec3 color_b : source_color = vec3(0.36, 0.55, 0.2);
uniform vec3 dirt : source_color = vec3(0.36, 0.28, 0.18);
uniform float dirt_amount = 0.5;
uniform float wet = 0.0;

varying vec3 wpos;
varying vec3 wnorm;

float hash2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash2(i), hash2(i + vec2(1, 0)), f.x), mix(hash2(i + vec2(0, 1)), hash2(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * noise(p);
		p *= 2.1;
		a *= 0.5;
	}
	return v;
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnorm = NORMAL;
}

void fragment() {
	float big = fbm(wpos.xz * 0.045);
	float mid = fbm(wpos.xz * 0.35 + 7.0);
	float fine = noise(wpos.xz * 4.0);
	vec3 c = mix(color_a, color_b, big);
	c *= 0.82 + 0.3 * mid;
	c *= 0.93 + 0.14 * fine;
	float slope = 1.0 - clamp(wnorm.y, 0.0, 1.0);
	float patch = smoothstep(0.62, 0.8, fbm(wpos.xz * 0.09 + 31.0)) * dirt_amount;
	float d = clamp(smoothstep(0.1, 0.32, slope) + patch, 0.0, 1.0);
	c = mix(c, dirt * (0.8 + 0.4 * mid), d);
	ALBEDO = c * (1.0 - wet * 0.35);
	ROUGHNESS = mix(0.96, 0.3, wet);
	SPECULAR = 0.1 + wet * 0.5;
}
