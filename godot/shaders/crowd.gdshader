shader_type spatial;
render_mode cull_back;

// A multitude of simple but properly proportioned people drawn in one go. Vertex alpha tells the parts apart:
// 0 tunic and sleeves, 0.25 sash, 0.5 hair or headcloth, 0.75 sandals, 1 skin. Each figure gets its own skin tone and sway.
varying vec3 robe;
varying float part;
varying float rnd;

void vertex() {
	robe = INSTANCE_CUSTOM.rgb;
	part = COLOR.a;
	rnd = INSTANCE_CUSTOM.a;
	float ph = rnd * 6.2831;
	float h = clamp(VERTEX.y, 0.0, 1.8);
	VERTEX.y += abs(sin(TIME * 4.0 + ph)) * 0.03;
	VERTEX.x += sin(TIME * 2.2 + ph) * 0.03 * h;
}

void fragment() {
	vec3 skin = mix(vec3(0.42, 0.28, 0.19), vec3(0.64, 0.46, 0.33), fract(rnd * 7.0));
	vec3 hair = vec3(0.10, 0.07, 0.05);
	vec3 c = robe;
	if (part > 0.9) {
		c = skin;
	} else if (part > 0.7) {
		c = vec3(0.30, 0.20, 0.12);
	} else if (part > 0.4) {
		c = mix(hair, robe * 1.12, step(0.55, fract(rnd * 13.0)));
	} else if (part > 0.15) {
		c = robe * 0.55;
	}
	ALBEDO = c;
	ROUGHNESS = 0.95;
}
