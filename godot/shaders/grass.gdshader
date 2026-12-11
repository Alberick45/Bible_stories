shader_type spatial;
render_mode cull_disabled, diffuse_burley;
// Instanced grass blades: dark root -> bright tip, per-blade tint, layered wind sway, soft up-facing normals,
// and blades bend away from the player so legs never vanish into a wall of grass.

uniform vec3 base_color : source_color = vec3(0.08, 0.2, 0.05);
uniform vec3 tip_color : source_color = vec3(0.5, 0.75, 0.22);
uniform float wind_strength = 0.28;
uniform float wind_speed = 1.0;
uniform float grow = 1.0;
uniform float fade_start = 55.0;
uniform float fade_end = 95.0;
uniform vec3 player_pos = vec3(0.0, -1000.0, 0.0);
uniform float wet = 0.0;

varying float tipf;
varying float rnd;

void vertex() {
	vec3 origin = MODEL_MATRIX[3].xyz;
	tipf = UV.y;
	rnd = fract(sin(dot(origin.xz, vec2(12.9898, 78.233))) * 43758.5453);
	float t = TIME * wind_speed;
	float gust = sin(t * 1.4 + origin.x * 0.12 + origin.z * 0.09) * 0.7 + sin(t * 2.7 + origin.x * 0.5) * 0.3;
	float h2 = UV.y * UV.y;
	VERTEX.x += gust * wind_strength * h2;
	VERTEX.z += gust * wind_strength * 0.45 * h2;
	// Bend / flatten away from the player (radius ~1.3 m).
	vec2 away = origin.xz - player_pos.xz;
	float d = length(away);
	float push = (1.0 - smoothstep(0.2, 1.4, d)) * step(abs(origin.y - player_pos.y), 2.5);
	if (push > 0.0) {
		vec2 dir = away / max(d, 0.001);
		// to model space (instances have a yaw rotation, approximate with the inverse basis)
		vec3 w = vec3(dir.x, 0.0, dir.y) * push * 0.9 * h2;
		VERTEX += (inverse(mat3(MODEL_MATRIX)) * w);
		VERTEX.y *= 1.0 - push * 0.45;
	}
	// Shrink blades far from the camera so the field fades out instead of popping.
	float dist = length((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - CAMERA_POSITION_WORLD);
	float far_fade = 1.0 - smoothstep(fade_start, fade_end, dist);
	VERTEX.y *= grow * far_fade;
	NORMAL = normalize(mix(NORMAL, vec3(0.0, 1.0, 0.0), 0.7));
}

void fragment() {
	vec3 c = mix(base_color, tip_color, pow(tipf, 0.85));
	c *= 0.78 + 0.45 * rnd;
	c *= 1.0 - wet * 0.3;
	ALBEDO = c;
	ROUGHNESS = mix(0.55, 0.25, wet);
	SPECULAR = 0.25 + wet * 0.3;
	BACKLIGHT = c * 0.35;
}
