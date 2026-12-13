shader_type spatial;
render_mode cull_back;

// A multitude of simple but properly proportioned people drawn in one go. Vertex alpha tells the parts apart (see multitude.gd).
// Each figure gets its own tunic colour, a second colour for mantle and sash, skin tone, hair or headcloth, a beard (some), a sway
// and a slow wander about its spot so the crowd mills about instead of standing like pins.
varying vec3 robe;
varying float part;
varying float rnd;

const vec3 SEC[6] = vec3[6](vec3(0.55, 0.20, 0.16), vec3(0.20, 0.30, 0.50), vec3(0.72, 0.55, 0.20), vec3(0.62, 0.58, 0.46), vec3(0.30, 0.22, 0.16), vec3(0.45, 0.20, 0.35));

void vertex() {
	robe = INSTANCE_CUSTOM.rgb;
	part = COLOR.a;
	rnd = INSTANCE_CUSTOM.a;
	float ph = rnd * 6.2831;
	float h = clamp(VERTEX.y, 0.0, 1.8);
	VERTEX.y += abs(sin(TIME * 3.0 + ph)) * 0.025;
	VERTEX.x += sin(TIME * 1.6 + ph) * 0.025 * h;
	VERTEX.xz += vec2(sin(TIME * 0.17 + ph * 3.0), cos(TIME * 0.13 + ph * 5.0)) * 1.1;
}

void fragment() {
	float r2 = fract(rnd * 13.0);
	bool woman = fract(rnd * 31.0) < 0.5;
	vec3 skin = mix(vec3(0.40, 0.26, 0.17), vec3(0.66, 0.48, 0.34), fract(rnd * 7.0));
	vec3 hair = mix(vec3(0.08, 0.06, 0.05), vec3(0.28, 0.22, 0.17), fract(rnd * 5.0) * 0.5);
	vec3 sec = SEC[int(fract(rnd * 17.0) * 6.0)];
	vec3 c = robe;      // already sRGB-like
	if (part > 0.93) {
		c = skin;
	} else if (part > 0.78) {
		c = vec3(0.06, 0.04, 0.03);
	} else if (part > 0.6) {
		c = vec3(0.28, 0.18, 0.1);
	} else if (part > 0.46) {
		c = vec3(0.92, 0.9, 0.85);
	} else if (part > 0.38) {
		if (!woman) discard;
		c = hair;
	} else if (part > 0.3) {
		if (woman || fract(rnd * 29.0) < 0.4) discard;
		c = hair * 1.1;
	} else if (part > 0.18) {
		c = mix(hair, robe * 0.8, step(woman ? 0.3 : 0.55, r2));
	} else if (part > 0.05) {
		c = sec;
	}
	ALBEDO = pow(c, vec3(2.2));       // the colours above are picked as they should look (sRGB)
	ROUGHNESS = 0.95;
}
