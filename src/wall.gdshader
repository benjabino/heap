shader_type spatial;
// walls, cars and furniture: grimy to begin with, and painted with people as you go
global uniform vec4 spot; float stage(vec3 w, float lo) { return 1.0 - spot.w * lo * smoothstep(spot.z * 0.55, spot.z * 1.15, length(w.xz - spot.xy)); } // everything but the one death goes dark
float wh(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); } float wn2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(wh(i), wh(i + vec2(1.0, 0.0)), f.x), mix(wh(i + vec2(0.0, 1.0)), wh(i + vec2(1.0, 1.0)), f.x), f.y); }
uniform sampler2D fleshh : filter_linear_mipmap, repeat_enable; uniform float gore = 0.2; varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	bool top = abs(wn.y) > 0.6; float s = abs(wn.x) > abs(wn.z) ? wp.z : wp.x; vec2 u = top ? wp.xz * 0.30 : vec2(s * 0.42, wp.y * 0.11); vec3 a = texture(fleshh, u).rgb; vec3 b = texture(fleshh, u * vec2(3.1, 2.3) + 0.37).rgb;
	vec3 c = COLOR.rgb; float l = dot(c, vec3(0.35, 0.5, 0.15)); c = mix(vec3(l) * vec3(0.95, 0.92, 0.78), c, 0.62); c *= 0.40 + 0.45 * a.g; c = mix(c, vec3(0.040, 0.032, 0.024), smoothstep(0.34, 0.70, b.g * 0.6 + a.g * 0.4) * 0.70); float low = top ? 0.0 : smoothstep(0.9, 0.0, wp.y); c = mix(c, vec3(0.030, 0.018, 0.012), low * 0.55);
	if (wp.y < 2.3) { c = c * 1.25 + vec3(0.012); } vec2 pq = top ? wp.xz : vec2(s, wp.y * 0.35); pq += 0.25 * vec2(wn2(pq * 2.0), wn2(pq * 2.0 + 7.0)); float n = 0.12 + 0.80 * (wn2(pq * 1.15) * 0.62 + wn2(pq * 3.1 + 4.0) * 0.30 + b.r * 0.08); float t = 0.86 - gore * 0.44 + (top ? 0.03 : smoothstep(1.2, 4.5, wp.y) * 0.16) - low * 0.10; if (top && wp.y > 0.3 && wp.y < 2.3) { t -= 0.15; } if (!top && wp.y < 2.3) { t -= 0.17 * smoothstep(0.50, 0.68, texture(fleshh, vec2(s * 1.9, wp.y * 0.16)).r); } float m = smoothstep(t - 0.02, t + 0.07, n); float deep = smoothstep(t + 0.02, t + 0.16, n); if (!top) { float dr = smoothstep(0.62, 0.80, wn2(vec2(s * 7.0, wp.y * 0.6))) * smoothstep(t - 0.22, t, n); m = max(m, dr * 0.85); }
	ALBEDO = mix(c, mix(vec3(0.150, 0.003, 0.005), vec3(0.055, 0.001, 0.002), deep), m); ROUGHNESS = mix(0.52 + 0.4 * b.g, 0.07, m); SPECULAR = mix(0.35, 0.6, m); NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(b - 0.5, 0.0)).xyz * 0.5 * m);
	float sd_ = stage(wp, 0.40); ALBEDO *= sd_;
}
