shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, specular_schlick_ggx;

uniform vec3 shallow : source_color = vec3(0.2, 0.55, 0.6);
uniform vec3 deep : source_color = vec3(0.03, 0.15, 0.25);
uniform float alpha = 0.72;
uniform float brightness = 1.0;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;

varying vec3 wpos;

float hash2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash2(i), hash2(i + vec2(1, 0)), f.x), mix(hash2(i + vec2(0, 1)), hash2(i + vec2(1, 1)), f.x), f.y);
}

// one Gerstner wave: adds its push to the point and its slope to the two tangents
vec3 wave(vec2 dir, float length_m, float steep, vec2 p, inout vec3 tangent, inout vec3 binormal) {
	float k = 6.28318 / length_m;
	vec2 d = normalize(dir);
	float f = k * dot(d, p) - sqrt(9.8 * k) * 0.6 * TIME;
	float a = steep / k;
	tangent += vec3(-d.x * d.x * steep * sin(f), d.x * steep * cos(f), -d.x * d.y * steep * sin(f));
	binormal += vec3(-d.x * d.y * steep * sin(f), d.y * steep * cos(f), -d.y * d.y * steep * sin(f));
	return vec3(d.x * a * cos(f), a * sin(f), d.y * a * cos(f));
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 tangent = vec3(1.0, 0.0, 0.0);
	vec3 binormal = vec3(0.0, 0.0, 1.0);
	vec3 push = wave(vec2(1.0, 0.3), 23.0, 0.03, wpos.xz, tangent, binormal);
	push += wave(vec2(-0.4, 1.0), 15.0, 0.025, wpos.xz, tangent, binormal);
	VERTEX += push;
	NORMAL = normalize(cross(binormal, tangent));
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
	// how much water lies between the surface and the ground below: clear and pale at the shore, dark and deep in the middle, with foam at the edge
	float dz = texture(depth_tex, SCREEN_UV).x;
	vec4 vp = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, dz, 1.0);
	vp.xyz /= vp.w;
	float thick = max(-vp.z + VERTEX.z, 0.0);
	float dd = clamp(thick / 7.0, 0.0, 1.0);
	vec3 c = mix(shallow, deep, dd);
	c = mix(c, shallow * 1.25, (0.25 + 0.4 * n1) * (1.0 - dd) + f * 0.25);
	float foam = (1.0 - smoothstep(0.0, 0.55, thick)) * (0.55 + 0.45 * n2);
	c = mix(c, vec3(0.92, 0.97, 1.0), foam * 0.8);
	ALBEDO = c * brightness;
	ALPHA = clamp(mix(0.3, alpha + 0.2 * dd, smoothstep(0.0, 1.6, thick)) + foam * 0.4 + f * 0.15, 0.0, 1.0);
	ROUGHNESS = 0.06;
	METALLIC = 0.0;
	SPECULAR = 0.9;
}
