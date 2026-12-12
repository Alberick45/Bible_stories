shader_type spatial;
render_mode cull_back;

// A multitude of simple figures drawn in one go: robe colour comes from the instance, the head is skin-coloured,
// and every figure sways and bobs a little out of step with the rest so the crowd looks alive.
varying vec3 robe;
varying float head;

void vertex() {
	robe = INSTANCE_CUSTOM.rgb;
	head = COLOR.a;
	float ph = INSTANCE_CUSTOM.a * 6.2831;
	float h = clamp(VERTEX.y, 0.0, 1.6);
	VERTEX.y += abs(sin(TIME * 4.0 + ph)) * 0.04;
	VERTEX.x += sin(TIME * 2.2 + ph) * 0.035 * h;
}

void fragment() {
	vec3 skin = vec3(0.52, 0.36, 0.25);
	ALBEDO = mix(robe, skin, step(0.5, head));
	ROUGHNESS = 0.95;
}
