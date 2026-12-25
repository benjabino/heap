shader_type spatial;
// walls, cars and furniture: grimy to begin with, and painted with people as you go
uniform sampler2D fleshh : filter_linear_mipmap, repeat_enable; uniform float gore = 0.2; varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	bool top = abs(wn.y) > 0.6; float s = abs(wn.x) > abs(wn.z) ? wp.z : wp.x; vec2 u = top ? wp.xz * 0.30 : vec2(s * 0.42, wp.y * 0.11); vec3 a = texture(fleshh, u).rgb; vec3 b = texture(fleshh, u * vec2(3.1, 2.3) + 0.37).rgb;
	vec3 c = COLOR.rgb; float l = dot(c, vec3(0.35, 0.5, 0.15)); c = mix(vec3(l) * vec3(0.95, 0.92, 0.78), c, 0.62); c *= 0.62 + 0.45 * a.g; float low = top ? 0.0 : smoothstep(0.9, 0.0, wp.y); c = mix(c, vec3(0.030, 0.018, 0.012), low * 0.55);
	float n = a.r * 0.62 + b.r * 0.38; float t = 0.86 - gore * 0.44 + (top ? 0.03 : smoothstep(1.2, 4.5, wp.y) * 0.16) - low * 0.10; float m = smoothstep(t, t + 0.035, n); float deep = smoothstep(t + 0.05, t + 0.20, n);
	ALBEDO = mix(c, mix(vec3(0.24, 0.004, 0.005), vec3(0.07, 0.001, 0.002), deep), m); ROUGHNESS = mix(0.36 + 0.3 * b.g, 0.07, m); SPECULAR = 0.6; NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(b - 0.5, 0.0)).xyz * 0.5 * m);
}
