shader_type spatial;
// walls, cars and furniture: grimy to begin with, and painted with people as you go
uniform sampler2D fleshh : filter_linear_mipmap, repeat_enable; uniform float gore = 0.2; varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	bool top = abs(wn.y) > 0.6; float s = abs(wn.x) > abs(wn.z) ? wp.z : wp.x; vec2 u = top ? wp.xz * 0.30 : vec2(s * 0.42, wp.y * 0.11); vec3 a = texture(fleshh, u).rgb; vec3 b = texture(fleshh, u * vec2(3.1, 2.3) + 0.37).rgb;
	vec3 c = COLOR.rgb; float l = dot(c, vec3(0.35, 0.5, 0.15)); c = mix(vec3(l) * vec3(0.95, 0.92, 0.78), c, 0.62); c *= 0.40 + 0.45 * a.g; c = mix(c, vec3(0.040, 0.032, 0.024), smoothstep(0.34, 0.70, b.g * 0.6 + a.g * 0.4) * 0.70); float low = top ? 0.0 : smoothstep(0.9, 0.0, wp.y); c = mix(c, vec3(0.030, 0.018, 0.012), low * 0.55);
	if (wp.y < 2.3) { c = c * 1.25 + vec3(0.012); } float n = a.r * 0.62 + b.r * 0.38; float t = 0.86 - gore * 0.44 + (top ? 0.03 : smoothstep(1.2, 4.5, wp.y) * 0.16) - low * 0.10; if (top && wp.y > 0.3 && wp.y < 2.3) { t -= 0.15; } if (!top && wp.y < 2.3) { t -= 0.17 * smoothstep(0.50, 0.68, texture(fleshh, vec2(s * 1.9, wp.y * 0.16)).r); } float m = smoothstep(t, t + 0.035, n); float deep = smoothstep(t + 0.05, t + 0.20, n);
	ALBEDO = mix(c, mix(vec3(0.26, 0.004, 0.006), vec3(0.11, 0.0015, 0.003), deep), m); ROUGHNESS = mix(0.52 + 0.4 * b.g, 0.07, m); SPECULAR = mix(0.35, 0.6, m); NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(b - 0.5, 0.0)).xyz * 0.5 * m);
}
