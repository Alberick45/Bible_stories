shader_type sky;
// Custom sky: gradient, stars, moon, sun disc, drifting clouds. All driven by uniforms so chapters can tween them.

uniform vec3 top_color : source_color = vec3(0.25, 0.45, 0.8);
uniform vec3 horizon_color : source_color = vec3(0.7, 0.8, 0.9);
uniform vec3 ground_color : source_color = vec3(0.1, 0.12, 0.1);
uniform float brightness = 1.0;
uniform float star_strength = 0.0;
uniform float cloud_amount = 0.0;
uniform vec3 moon_dir = vec3(-0.45, 0.55, -0.7);
uniform float moon_strength = 0.0;
uniform float sun_strength = 1.0;

float hash3(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}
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
	for (int i = 0; i < 5; i++) {
		v += a * noise(p);
		p *= 2.03;
		a *= 0.5;
	}
	return v;
}

void sky() {
	vec3 d = normalize(EYEDIR);
	float h = d.y;
	vec3 col;
	if (h > 0.0) {
		col = mix(horizon_color, top_color, pow(h, 0.55));
	} else {
		col = mix(horizon_color, ground_color, pow(-h, 0.35));
	}
	col *= brightness;

	if (h > 0.0) {
		// Stars with a little twinkle.
		if (star_strength > 0.0) {
			vec3 p = d * 110.0;
			vec3 c = floor(p);
			float r = hash3(c);
			float s = step(0.985, r) * smoothstep(0.5, 0.05, length(fract(p) - 0.5));
			float tw = 0.75 + 0.25 * sin(TIME * 2.0 + r * 60.0);
			col += vec3(0.9, 0.95, 1.0) * s * star_strength * tw * smoothstep(0.0, 0.15, h) * 2.0;
		}
		// Clouds on a projected plane.
		float cover = max(cloud_amount, 0.24);   // a few fair-weather clouds even on a clear day
		if (h > 0.015) {
			vec2 uv = d.xz / (h + 0.22) * 1.3 + vec2(TIME * 0.006, TIME * 0.002);
			float c = smoothstep(1.0 - cover, 1.0 - cover * 0.3 + 0.05, fbm(uv + fbm(uv * 2.7) * 0.25));
			vec3 cc = mix(vec3(0.62, 0.66, 0.74), vec3(1.0), smoothstep(0.0, 0.5, h + 0.3));
			col = mix(col, cc * brightness, c * smoothstep(0.015, 0.2, h) * 0.9);
		}
	}

	if (LIGHT0_ENABLED) {
		float sd = dot(d, LIGHT0_DIRECTION);
		float disc = smoothstep(0.9992, 0.9997, sd);
		float glow = pow(max(sd, 0.0), 48.0) * 0.45 + pow(max(sd, 0.0), 6.0) * 0.08;
		col += LIGHT0_COLOR * (disc * 6.0 + glow) * sun_strength;
	}
	if (moon_strength > 0.0) {
		float md = dot(d, normalize(moon_dir));
		col = mix(col, vec3(0.92, 0.94, 1.0), smoothstep(0.9990, 0.9993, md) * moon_strength);
		col += vec3(0.45, 0.55, 0.9) * pow(max(md, 0.0), 40.0) * 0.22 * moon_strength;
	}
	COLOR = col;
}
